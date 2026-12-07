import { LessonSplitter } from './lesson-splitter';

describe('LessonSplitter', () => {
  it('splits 1,001 items into 50 EASY lessons (49x20 + 21) and 25 HARD lessons (24x40 + 41)', () => {
    const items = Array.from({ length: 1001 }, (_, i) => i + 1);
    const splitter = new LessonSplitter(20);

    const { easyLessons, hardLessons } = splitter.split(items);

    expect(easyLessons).toHaveLength(50);
    expect(easyLessons[0].items).toHaveLength(20);
    expect(easyLessons[48].items).toHaveLength(20);
    expect(easyLessons[49].items).toHaveLength(21);
    expect(easyLessons[49].items[20]).toBe(1001);

    expect(hardLessons).toHaveLength(25);
    expect(hardLessons[0].items).toHaveLength(40);
    expect(hardLessons[23].items).toHaveLength(40);
    expect(hardLessons[24].items).toHaveLength(41);
  });

  it('handles empty input cleanly', () => {
    const splitter = new LessonSplitter(20);
    const { easyLessons, hardLessons } = splitter.split([]);

    expect(easyLessons).toEqual([]);
    expect(hardLessons).toEqual([]);
  });

  it('rejects chunkSize < 4', () => {
    expect(() => new LessonSplitter(3)).toThrow();
  });
});
