export interface SplitLessonBucket<T> {
  lessonNumber: number;
  mode: 'EASY' | 'HARD';
  items: T[];
}

/**
 * Splits a level's word list into 20-word EASY lessons and paired 40-word HARD lessons.
 * Small remainders (< 20, e.g. 1001 % 20 = 1) are merged into the final EASY lesson
 * so no micro-lesson breaks quiz distractor generation.
 */
export class LessonSplitter {
  constructor(private readonly chunkSize: number = 20) {
    if (chunkSize < 4) {
      throw new Error('chunkSize must be at least 4 for 1+3 quiz generation');
    }
  }

  public split<T>(items: readonly T[]): {
    easyLessons: SplitLessonBucket<T>[];
    hardLessons: SplitLessonBucket<T>[];
  } {
    if (items.length === 0) {
      return { easyLessons: [], hardLessons: [] };
    }

    const easyBuckets: T[][] = [];
    for (let i = 0; i < items.length; i += this.chunkSize) {
      easyBuckets.push(items.slice(i, i + this.chunkSize));
    }

    // Merge a small remainder (< chunkSize) into the previous bucket when at least 2 buckets exist
    if (easyBuckets.length > 1) {
      const last = easyBuckets[easyBuckets.length - 1];
      if (last.length < this.chunkSize) {
        easyBuckets[easyBuckets.length - 2] = [
          ...easyBuckets[easyBuckets.length - 2],
          ...last,
        ];
        easyBuckets.pop();
      }
    }

    const easyLessons: SplitLessonBucket<T>[] = easyBuckets.map(
      (bucket, idx) => ({
        lessonNumber: idx + 1,
        mode: 'EASY',
        items: bucket,
      }),
    );

    const hardLessons: SplitLessonBucket<T>[] = [];
    for (let i = 0; i + 1 < easyLessons.length; i += 2) {
      hardLessons.push({
        lessonNumber: hardLessons.length + 1,
        mode: 'HARD',
        items: [...easyLessons[i].items, ...easyLessons[i + 1].items],
      });
    }

    return { easyLessons, hardLessons };
  }
}
