DROP POLICY "Signed-in users read LeetCode companies" ON public.leetcode_companies;
CREATE POLICY "App members read LeetCode companies" ON public.leetcode_companies
  FOR SELECT TO authenticated
  USING (
    (select public.has_role((select auth.uid()), 'student'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'trainer'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );

DROP POLICY "Signed-in users read LeetCode questions" ON public.leetcode_questions;
CREATE POLICY "App members read LeetCode questions" ON public.leetcode_questions
  FOR SELECT TO authenticated
  USING (
    (select public.has_role((select auth.uid()), 'student'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'trainer'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );

DROP POLICY "Signed-in users read LeetCode company entries" ON public.leetcode_company_entries;
CREATE POLICY "App members read LeetCode company entries" ON public.leetcode_company_entries
  FOR SELECT TO authenticated
  USING (
    (select public.has_role((select auth.uid()), 'student'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'trainer'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );

DROP POLICY "read questions" ON public.questions;
CREATE POLICY "read questions" ON public.questions
  FOR SELECT TO authenticated
  USING (
    (select public.has_role((select auth.uid()), 'student'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'trainer'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );

DROP POLICY "read options" ON public.answer_options;
CREATE POLICY "read options" ON public.answer_options
  FOR SELECT TO authenticated
  USING (
    (select public.has_role((select auth.uid()), 'student'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'trainer'::public.app_role))
    OR (select public.has_role((select auth.uid()), 'admin'::public.app_role))
  );