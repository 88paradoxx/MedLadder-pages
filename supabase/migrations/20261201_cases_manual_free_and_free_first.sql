-- Clinical cases: Free/Pro is now chosen by the admin per case (the "Free" box in the
-- case editor, or "Free: yes" when pasting). The old rule that made the first 8 published
-- cases of each system free and overwrote the admin's choice is switched off.
-- Already applied to the live database on 1 Dec 2026; this file records it.
drop trigger if exists cases_free_quota on public.clinical_cases;
drop trigger if exists cases_free_quota_regions on public.case_regions;
-- cases_apply_free_quota() and cases_free_quota_trg() are left in place but nothing calls them.

-- Students' case list: in the default ("recommended") order, free cases come first,
-- then Pro cases, each in the usual system / topic / level order. Other sorts are unchanged.
create or replace function public.cases_list(p_region text default null::text, p_topic text default null::text, p_level text default null::text, p_status text default 'all'::text, p_exam text default null::text, p_q text default null::text, p_sort text default 'recommended'::text, p_offset integer default 0, p_limit integer default 20)
 returns jsonb
 language sql
 stable security definer
 set search_path to 'public'
as $function$
  with adm as (select public.mock_is_admin() a), pro as (select public.battle_is_pro(auth.uid()) p),
  words as (
    select array(select w from regexp_split_to_table(lower(trim(regexp_replace(coalesce(p_q, ''), '[^[:alnum:][:space:]]', ' ', 'g'))), '\s+') w where length(w) >= 2) ws
  ),
  base as (
    select c.*, r.name as region_name, r.icon as region_icon, r.sort as region_sort,
      coalesce(array_position(r.topics, c.topic), 999) as topic_pos,
      a.best_score, a.attempts as tries, a.last_at,
      (select count(*) from case_steps s where s.case_id = c.id) as steps,
      pg.answers as prog, pg.updated_at as prog_at,
      bm.created_at as bm_at
    from clinical_cases c
    join case_regions r on r.id = c.region_id
    cross join adm cross join words
    left join case_attempts a on a.case_id = c.id and a.user_id = auth.uid()
    left join case_progress pg on pg.case_id = c.id and pg.user_id = auth.uid() and pg.answers <> '{}'::jsonb
    left join case_bookmarks bm on bm.case_id = c.id and bm.user_id = auth.uid()
    where (c.published or adm.a)
      and (p_region is null or p_region = '' or c.region_id = p_region)
      and (p_level is null or p_level = '' or c.level = p_level)
      and (p_exam is null or p_exam = '' or exists (select 1 from unnest(c.exam_tags) t where lower(t) = lower(p_exam)))
      and (coalesce(p_status, 'all') = 'all'
           or (p_status = 'new' and a.case_id is null and pg.case_id is null)
           or (p_status = 'progress' and pg.case_id is not null)
           or (p_status = 'done' and a.case_id is not null)
           or (p_status = 'bookmarked' and bm.case_id is not null))
      and not exists (
        select 1 from unnest(words.ws) w
        where c.search_text !~ ('\m' || w))
  ),
  filtered as (select * from base where p_topic is null or p_topic = '' or topic = p_topic or (p_topic = '-' and topic = ''))
  select jsonb_build_object(
    'is_pro', (select p from pro) or (select a from adm),
    'total', (select count(*) from filtered),
    'topics', coalesce((select jsonb_agg(jsonb_build_object('topic', topic, 'n', n) order by pos, topic)
      from (select topic, min(topic_pos) pos, count(*) n from base group by topic) t), '[]'),
    'items', coalesce((select jsonb_agg(jsonb_build_object(
        'id', f.id, 'region_id', f.region_id, 'region_name', f.region_name, 'region_icon', f.region_icon,
        'topic', f.topic, 'level', f.level, 'title', f.title, 'summary', f.summary, 'exam_tags', f.exam_tags,
        'est_minutes', f.est_minutes, 'is_free', f.is_free, 'steps', f.steps, 'draft', not f.published,
        'locked', not (f.is_free or (select p from pro) or (select a from adm)),
        'best', f.best_score, 'tries', f.tries, 'created_at', f.created_at,
        'progress', case when f.prog is null then null else (select count(*) from jsonb_object_keys(f.prog)) end,
        'bookmarked', f.bm_at is not null) order by f.rn)
      from (
        select x.*, row_number() over (order by
          case when p_sort = 'recent' then extract(epoch from greatest(x.prog_at, x.last_at, x.bm_at)) end desc nulls last,
          case when p_sort = 'newest' then extract(epoch from x.created_at) end desc nulls last,
          case when p_sort = 'lowest' then (x.best_score is null) end asc,
          case when p_sort = 'lowest' then x.best_score::numeric / greatest(x.steps, 1) end asc nulls last,
          case when p_sort = 'az' then lower(x.title) end asc,
          case when coalesce(p_sort, 'recommended') not in ('recent','newest','lowest','az') then (not x.is_free) end asc,
          x.region_sort, x.topic_pos, x.topic, case x.level when 'core' then 0 else 1 end, x.sort, x.created_at, x.id) rn
        from filtered x
      ) f
      where f.rn > greatest(coalesce(p_offset, 0), 0)
        and f.rn <= greatest(coalesce(p_offset, 0), 0) + least(greatest(coalesce(p_limit, 20), 1), 50)), '[]')
  );
$function$;
