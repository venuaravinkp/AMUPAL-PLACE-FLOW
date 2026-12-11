CREATE TABLE public.leetcode_companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  slug text NOT NULL UNIQUE,
  source_url text NOT NULL DEFAULT 'https://github.com/liquidslr/leetcode-company-wise-problems',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.leetcode_companies TO authenticated;
GRANT ALL ON public.leetcode_companies TO service_role;
ALTER TABLE public.leetcode_companies ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Signed-in users read LeetCode companies" ON public.leetcode_companies
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY "Admins add LeetCode companies" ON public.leetcode_companies
  FOR INSERT TO authenticated WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins update LeetCode companies" ON public.leetcode_companies
  FOR UPDATE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)))
  WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins remove LeetCode companies" ON public.leetcode_companies
  FOR DELETE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));

CREATE TABLE public.leetcode_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  canonical_url text NOT NULL UNIQUE,
  difficulty text NOT NULL CHECK (difficulty IN ('Easy', 'Medium', 'Hard')),
  topics text[] NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.leetcode_questions TO authenticated;
GRANT ALL ON public.leetcode_questions TO service_role;
ALTER TABLE public.leetcode_questions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Signed-in users read LeetCode questions" ON public.leetcode_questions
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY "Admins add LeetCode questions" ON public.leetcode_questions
  FOR INSERT TO authenticated WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins update LeetCode questions" ON public.leetcode_questions
  FOR UPDATE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)))
  WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins remove LeetCode questions" ON public.leetcode_questions
  FOR DELETE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));

CREATE TABLE public.leetcode_company_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES public.leetcode_companies(id) ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES public.leetcode_questions(id) ON DELETE CASCADE,
  time_period text NOT NULL CHECK (time_period IN ('30 Days', '3 Months', '6 Months', 'More Than 6 Months', 'All')),
  frequency numeric NOT NULL CHECK (frequency >= 0 AND frequency <= 100),
  acceptance_rate numeric NOT NULL CHECK (acceptance_rate >= 0 AND acceptance_rate <= 1),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (company_id, question_id, time_period)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.leetcode_company_entries TO authenticated;
GRANT ALL ON public.leetcode_company_entries TO service_role;
ALTER TABLE public.leetcode_company_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Signed-in users read LeetCode company entries" ON public.leetcode_company_entries
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY "Admins add LeetCode company entries" ON public.leetcode_company_entries
  FOR INSERT TO authenticated WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins update LeetCode company entries" ON public.leetcode_company_entries
  FOR UPDATE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)))
  WITH CHECK ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));
CREATE POLICY "Admins remove LeetCode company entries" ON public.leetcode_company_entries
  FOR DELETE TO authenticated USING ((select public.has_role((select auth.uid()), 'admin'::public.app_role)));

CREATE TABLE public.student_coding_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  question_id uuid NOT NULL REFERENCES public.leetcode_questions(id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'attempted' CHECK (status IN ('attempted', 'solved', 'review')),
  attempt_count integer NOT NULL DEFAULT 1 CHECK (attempt_count >= 0),
  notes text NOT NULL DEFAULT '',
  last_attempted_at timestamptz NOT NULL DEFAULT now(),
  solved_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, question_id)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.student_coding_progress TO authenticated;
GRANT ALL ON public.student_coding_progress TO service_role;
ALTER TABLE public.student_coding_progress ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Students manage their own LeetCode progress" ON public.student_coding_progress
  FOR ALL TO authenticated
  USING ((select auth.uid()) = user_id)
  WITH CHECK ((select auth.uid()) = user_id);

CREATE INDEX leetcode_questions_difficulty_idx ON public.leetcode_questions (difficulty);
CREATE INDEX leetcode_company_entries_company_period_frequency_idx ON public.leetcode_company_entries (company_id, time_period, frequency DESC);
CREATE INDEX leetcode_company_entries_question_idx ON public.leetcode_company_entries (question_id);
CREATE INDEX student_coding_progress_question_idx ON public.student_coding_progress (question_id);

COMMENT ON TABLE public.leetcode_companies IS 'Company catalog imported with permission from liquidslr/leetcode-company-wise-problems on GitHub.';
COMMENT ON TABLE public.leetcode_questions IS 'Shared LeetCode problem catalog; source data credited to liquidslr/leetcode-company-wise-problems on GitHub.';
COMMENT ON TABLE public.leetcode_company_entries IS 'Company/time-period frequency and acceptance-rate records sourced from liquidslr/leetcode-company-wise-problems on GitHub.';

DROP POLICY "read questions" ON public.questions;
CREATE POLICY "read questions" ON public.questions
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
DROP POLICY "read options" ON public.answer_options;
CREATE POLICY "read options" ON public.answer_options
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);