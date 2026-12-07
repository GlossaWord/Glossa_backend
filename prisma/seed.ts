import { PrismaClient, LessonMode } from '@prisma/client';
import * as fs from 'fs';
import * as path from 'path';
import { LessonSplitter } from '../src/lessons/domain/lesson-splitter';

interface SeedWordRecord {
  order_index: number;
  language_code: string;
  level: string;
  word: string;
  part_of_speech: string;
  definition: string;
  synonyms: string[];
  translations: Record<string, string>;
}

const prisma = new PrismaClient();

async function main(): Promise<void> {
  const dataPath = path.join(__dirname, 'data', 'vocabulary_uk.json');
  const raw = fs.readFileSync(dataPath, 'utf-8');
  const records: SeedWordRecord[] = JSON.parse(raw);

  // 1. Seed languages (idempotent)
  await prisma.language.upsert({
    where: { code: 'en' },
    update: { name: 'English', isActive: true },
    create: { code: 'en', name: 'English', isActive: true },
  });

  await prisma.language.upsert({
    where: { code: 'uk' },
    update: { name: 'Українська', isActive: true },
    create: { code: 'uk', name: 'Українська', isActive: true },
  });

  // 2. Skip re-seeding global C1 words if already populated
  const existingCount = await prisma.word.count({
    where: { languageCode: 'en', level: 'C1', ownerId: null },
  });

  if (existingCount >= records.length) {
    console.log(`Global EN C1 dictionary already seeded (${existingCount} words). Skipping.`);
    return;
  }

  console.log(`Seeding ${records.length} EN C1 words and splitting into Easy/Hard lessons...`);

  await prisma.$transaction(async (tx) => {
    // Clean any partial global seed for en/C1 before inserting
    await tx.lesson.deleteMany({ where: { languageCode: 'en', level: 'C1' } });
    await tx.word.deleteMany({
      where: { languageCode: 'en', level: 'C1', ownerId: null },
    });

    const createdWords: { id: number; orderIndex: number }[] = [];

    for (const rec of records) {
      const created = await tx.word.create({
        data: {
          languageCode: rec.language_code,
          level: rec.level,
          word: rec.word,
          partOfSpeech: rec.part_of_speech,
          definition: rec.definition,
          synonyms: rec.synonyms,
          orderIndex: rec.order_index,
          ownerId: null,
          translations: {
            create: Object.entries(rec.translations).map(
              ([targetLangCode, translation]) => ({
                targetLangCode,
                translation,
              }),
            ),
          },
        },
        select: { id: true, orderIndex: true },
      });
      createdWords.push(created);
    }

    // 3. Split into 50 EASY + 25 HARD lessons
    const splitter = new LessonSplitter(20);
    const { easyLessons, hardLessons } = splitter.split(createdWords);

    for (const bucket of [...easyLessons, ...hardLessons]) {
      await tx.lesson.create({
        data: {
          languageCode: 'en',
          level: 'C1',
          lessonNumber: bucket.lessonNumber,
          mode: bucket.mode as LessonMode,
          lessonWords: {
            create: bucket.items.map((w, idx) => ({
              wordId: w.id,
              orderIndex: idx + 1,
            })),
          },
        },
      });
    }

    console.log(
      `Seeded ${createdWords.length} words -> ${easyLessons.length} EASY + ${hardLessons.length} HARD lessons.`,
    );
  });
}

main()
  .catch((err) => {
    console.error('Seed failed:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
