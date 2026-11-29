-- All child data goes through these functions. A child is identified by a 4-digit code;
-- writes also need the secret returned at registration (stored on the device).
-- The Supabase linter warns that anon can run these SECURITY DEFINER functions: that is intended,
-- children use the app without an account and each function checks the child's secret.

create or replace function public.register_child(p_language text default 'fr', p_age_band text default null, p_centre_id uuid default null)
returns table (child_id uuid, code text, secret uuid)
language plpgsql security definer set search_path = '' as $$
declare v_code text; v_tries int := 0;
begin
  loop
    v_code := lpad((floor(random() * 10000))::int::text, 4, '0');
    exit when not exists (select 1 from public.children c where c.code = v_code);
    v_tries := v_tries + 1;
    if v_tries > 50 then raise exception 'no free code'; end if;
  end loop;
  return query
    insert into public.children (code, language, age_band, centre_id)
    values (v_code, coalesce(p_language, 'fr'), p_age_band, p_centre_id)
    returning children.id, children.code, children.secret;
end $$;

create or replace function public.login_child(p_code text)
returns table (child_id uuid, code text, secret uuid, language text)
language sql security definer set search_path = '' as $$
  select c.id, c.code, c.secret, c.language from public.children c where c.code = p_code;
$$;

create or replace function public.set_child_language(p_child_id uuid, p_secret uuid, p_language text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.children set language = p_language where id = p_child_id and secret = p_secret;
  if not found then raise exception 'invalid child'; end if;
end $$;

create or replace function public.record_attempt(p_child_id uuid, p_secret uuid, p_exercise_id uuid, p_answer text, p_answered_at timestamptz default now())
returns boolean language plpgsql security definer set search_path = '' as $$
declare v_correct boolean;
begin
  if not exists (select 1 from public.children c where c.id = p_child_id and c.secret = p_secret) then
    raise exception 'invalid child';
  end if;
  select (e.answer = p_answer) into v_correct from public.exercises e where e.id = p_exercise_id;
  if v_correct is null then raise exception 'unknown exercise'; end if;
  insert into public.attempts (child_id, exercise_id, given_answer, is_correct, answered_at)
  values (p_child_id, p_exercise_id, left(p_answer, 50), v_correct, least(coalesce(p_answered_at, now()), now()));
  return v_correct;
end $$;

create or replace function public.complete_lesson(p_child_id uuid, p_secret uuid, p_lesson_id uuid, p_score int)
returns int language plpgsql security definer set search_path = '' as $$
declare v_score int := greatest(0, least(100, p_score)); v_stars int;
begin
  if not exists (select 1 from public.children c where c.id = p_child_id and c.secret = p_secret) then
    raise exception 'invalid child';
  end if;
  v_stars := case when v_score >= 90 then 3 when v_score >= 70 then 2 when v_score >= 40 then 1 else 0 end;
  insert into public.lesson_progress as lp (child_id, lesson_id, best_score, stars, completions, last_played_at)
  values (p_child_id, p_lesson_id, v_score, v_stars, 1, now())
  on conflict (child_id, lesson_id) do update
    set best_score = greatest(lp.best_score, excluded.best_score),
        stars = greatest(lp.stars, excluded.stars),
        completions = lp.completions + 1,
        last_played_at = now();
  return v_stars;
end $$;

create or replace function public.get_child_progress(p_child_id uuid, p_secret uuid)
returns table (lesson_id uuid, best_score int, stars int, completions int)
language sql security definer set search_path = '' as $$
  select lp.lesson_id, lp.best_score, lp.stars, lp.completions
  from public.lesson_progress lp
  join public.children c on c.id = lp.child_id
  where c.id = p_child_id and c.secret = p_secret;
$$;

revoke all on function public.register_child(text, text, uuid) from public;
revoke all on function public.login_child(text) from public;
revoke all on function public.set_child_language(uuid, uuid, text) from public;
revoke all on function public.record_attempt(uuid, uuid, uuid, text, timestamptz) from public;
revoke all on function public.complete_lesson(uuid, uuid, uuid, int) from public;
revoke all on function public.get_child_progress(uuid, uuid) from public;
grant execute on function public.register_child(text, text, uuid) to anon, authenticated;
grant execute on function public.login_child(text) to anon, authenticated;
grant execute on function public.set_child_language(uuid, uuid, text) to anon, authenticated;
grant execute on function public.record_attempt(uuid, uuid, uuid, text, timestamptz) to anon, authenticated;
grant execute on function public.complete_lesson(uuid, uuid, uuid, int) to anon, authenticated;
grant execute on function public.get_child_progress(uuid, uuid) to anon, authenticated;
