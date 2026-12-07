-- CreateEnum
CREATE TYPE "LessonMode" AS ENUM ('EASY', 'HARD');

-- CreateEnum
CREATE TYPE "LessonStatus" AS ENUM ('LOCKED', 'UNLOCKED', 'COMPLETED');

-- CreateTable
CREATE TABLE "languages" (
    "code" VARCHAR(10) NOT NULL,
    "name" VARCHAR(64) NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "languages_pkey" PRIMARY KEY ("code")
);

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "email" VARCHAR(255),
    "password_hash" VARCHAR(255),
    "telegram_id" BIGINT,
    "native_lang_code" VARCHAR(10) NOT NULL DEFAULT 'uk',
    "learning_lang_code" VARCHAR(10) NOT NULL DEFAULT 'en',
    "settings_json" JSONB NOT NULL DEFAULT '{"theme":"dark-royal","fontSize":"md","minimalism":false}',
    "is_demo" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "words" (
    "id" SERIAL NOT NULL,
    "language_code" VARCHAR(10) NOT NULL,
    "level" VARCHAR(4) NOT NULL,
    "word" VARCHAR(255) NOT NULL,
    "part_of_speech" VARCHAR(32) NOT NULL,
    "definition" TEXT NOT NULL,
    "synonyms" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "order_index" INTEGER NOT NULL DEFAULT 0,
    "owner_id" UUID,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "words_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "translations" (
    "id" SERIAL NOT NULL,
    "word_id" INTEGER NOT NULL,
    "target_lang_code" VARCHAR(10) NOT NULL,
    "translation" TEXT NOT NULL,

    CONSTRAINT "translations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lessons" (
    "id" SERIAL NOT NULL,
    "language_code" VARCHAR(10) NOT NULL,
    "level" VARCHAR(4) NOT NULL,
    "lesson_number" INTEGER NOT NULL,
    "mode" "LessonMode" NOT NULL,

    CONSTRAINT "lessons_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "lesson_words" (
    "lesson_id" INTEGER NOT NULL,
    "word_id" INTEGER NOT NULL,
    "order_index" INTEGER NOT NULL,

    CONSTRAINT "lesson_words_pkey" PRIMARY KEY ("lesson_id","word_id")
);

-- CreateTable
CREATE TABLE "lesson_progress" (
    "user_id" UUID NOT NULL,
    "lesson_id" INTEGER NOT NULL,
    "status" "LessonStatus" NOT NULL DEFAULT 'LOCKED',
    "best_hearts" INTEGER NOT NULL DEFAULT 0,
    "completed_at" TIMESTAMP(3),

    CONSTRAINT "lesson_progress_pkey" PRIMARY KEY ("user_id","lesson_id")
);

-- CreateTable
CREATE TABLE "user_progress" (
    "user_id" UUID NOT NULL,
    "word_id" INTEGER NOT NULL,
    "status" VARCHAR(24) NOT NULL DEFAULT 'NEW',
    "mistakes_count" INTEGER NOT NULL DEFAULT 0,
    "next_review_at" TIMESTAMP(3),

    CONSTRAINT "user_progress_pkey" PRIMARY KEY ("user_id","word_id")
);

-- CreateTable
CREATE TABLE "sentence_cache" (
    "id" SERIAL NOT NULL,
    "word_id" INTEGER NOT NULL,
    "level" VARCHAR(4) NOT NULL,
    "sentence" TEXT NOT NULL,
    "translation" TEXT NOT NULL,

    CONSTRAINT "sentence_cache_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_telegram_id_key" ON "users"("telegram_id");

-- CreateIndex
CREATE INDEX "words_language_code_level_idx" ON "words"("language_code", "level");

-- CreateIndex
CREATE INDEX "words_owner_id_idx" ON "words"("owner_id");

-- CreateIndex
CREATE UNIQUE INDEX "translations_word_id_target_lang_code_key" ON "translations"("word_id", "target_lang_code");

-- CreateIndex
CREATE INDEX "lessons_language_code_level_mode_idx" ON "lessons"("language_code", "level", "mode");

-- CreateIndex
CREATE UNIQUE INDEX "lessons_language_code_level_lesson_number_mode_key" ON "lessons"("language_code", "level", "lesson_number", "mode");

-- CreateIndex
CREATE INDEX "sentence_cache_word_id_level_idx" ON "sentence_cache"("word_id", "level");

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "users_native_lang_code_fkey" FOREIGN KEY ("native_lang_code") REFERENCES "languages"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "users_learning_lang_code_fkey" FOREIGN KEY ("learning_lang_code") REFERENCES "languages"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "words" ADD CONSTRAINT "words_language_code_fkey" FOREIGN KEY ("language_code") REFERENCES "languages"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "words" ADD CONSTRAINT "words_owner_id_fkey" FOREIGN KEY ("owner_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "translations" ADD CONSTRAINT "translations_word_id_fkey" FOREIGN KEY ("word_id") REFERENCES "words"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "translations" ADD CONSTRAINT "translations_target_lang_code_fkey" FOREIGN KEY ("target_lang_code") REFERENCES "languages"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lessons" ADD CONSTRAINT "lessons_language_code_fkey" FOREIGN KEY ("language_code") REFERENCES "languages"("code") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lesson_words" ADD CONSTRAINT "lesson_words_lesson_id_fkey" FOREIGN KEY ("lesson_id") REFERENCES "lessons"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lesson_words" ADD CONSTRAINT "lesson_words_word_id_fkey" FOREIGN KEY ("word_id") REFERENCES "words"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lesson_progress" ADD CONSTRAINT "lesson_progress_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "lesson_progress" ADD CONSTRAINT "lesson_progress_lesson_id_fkey" FOREIGN KEY ("lesson_id") REFERENCES "lessons"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_progress" ADD CONSTRAINT "user_progress_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_progress" ADD CONSTRAINT "user_progress_word_id_fkey" FOREIGN KEY ("word_id") REFERENCES "words"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sentence_cache" ADD CONSTRAINT "sentence_cache_word_id_fkey" FOREIGN KEY ("word_id") REFERENCES "words"("id") ON DELETE CASCADE ON UPDATE CASCADE;
