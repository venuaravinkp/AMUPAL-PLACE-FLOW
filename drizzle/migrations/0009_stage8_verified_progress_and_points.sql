CREATE OR REPLACE FUNCTION public.record_activity(_module text, _question uuid, _score numeric, _max numeric, _answer text, _feedback jsonb)
 RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare q record; first_try boolean; pts int;
begin
  if auth.uid() is null then raise exception 'not authenticated'; end if;
  if _module not in ('coding','communication','interview') then raise exception 'bad module'; end if;
  if _max is null or _max <= 0 or _max > 100 then raise exception 'bad max'; end if;
  _score := least(greatest(coalesce(_score,0),0), _max);
  select * into q from public.questions where id=_question;
  if q.id is null then raise exception 'unknown question'; end if;
  first_try := not exists(select 1 from public.scores where user_id=auth.uid() and ref_id=_question);
  insert into public.student_answers(user_id,question_id,answer_text,is_correct,score,feedback) values (auth.uid(),_question,left(_answer,20000),_score>=_max*0.6,_score,_feedback);
  insert into public.scores(user_id,module,topic,source,ref_id,score,max_score) values (auth.uid(),_module,q.topic,'practice',_question,_score,_max);
  perform public._bump_progress(auth.uid(), _module, q.topic, 1, case when _score>=_max*0.6 then 1 else 0 end);
  if first_try then
    pts := round(10 * _score / _max);
    perform public._award(auth.uid(), coalesce(pts,0));
  end if;
end $function$;

CREATE OR REPLACE FUNCTION public.protect_lesson_progress()
 RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare v record;
begin
  select score,total,completed into v from public.verified_lesson_results where user_id=new.user_id and lesson_slug=new.lesson_slug;
  new.completed := coalesce(v.completed,false);
  new.quiz_score := v.score;
  new.quiz_total := v.total;
  return new;
end $function$;

DROP TRIGGER IF EXISTS protect_lesson_progress ON public.lesson_progress;
CREATE TRIGGER protect_lesson_progress BEFORE INSERT OR UPDATE ON public.lesson_progress
FOR EACH ROW EXECUTE FUNCTION public.protect_lesson_progress();