REVOKE SELECT ON public.answer_options FROM authenticated, anon;
GRANT SELECT (id, question_id, label, position) ON public.answer_options TO authenticated;