import { describe, expect, it } from "vitest";
import { courseEligible, csvCell, assignmentSchema, mergeVerifiedLessonResult } from "./training";
describe("certificate and trainer rules", () => {
  it("requires every verified lesson", () => expect(courseEligible(["percentages", "profit-loss"], ["percentages"], 100, 70)).toBe(false));
  it("requires a passing final assessment", () => { expect(courseEligible(["percentages"], ["percentages"], 69, 70)).toBe(false); expect(courseEligible(["percentages"], ["percentages"], 70, 70)).toBe(true); });
  it("rejects a missing assessment", () => expect(courseEligible(["percentages"], ["percentages"], null, 70)).toBe(false));
  it("updates a repeated quiz without lowering the saved best score or clearing completion", () => {
    expect(mergeVerifiedLessonResult({ score: 5, completed: true }, 3, 5, false)).toEqual({ score: 5, total: 5, completed: true });
  });
  it("rejects invalid assignment dates", () => expect(assignmentSchema.safeParse({ student_id: "00000000-0000-0000-0000-000000000001", title: "Practice", notes: "", due_date: "2026-02-30" }).success).toBe(false));
  it("neutralizes spreadsheet formulas", () => expect(csvCell("=1+1")).toBe('"\'=1+1"'));
});