-- 013: public inquiry form for the Ultron AI website.
-- The website (anon key) can only call this one function. It cannot read or
-- change any table. The function checks every field, drops bots (honeypot),
-- limits repeat sends, then saves the inquiry under Ultron's assistant row.

create or replace function public.submit_inquiry(
  p_kind text,
  p_name text,
  p_email text,
  p_phone text default null,
  p_business text default null,
  p_details text default null,
  p_trap text default null
) returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_aid uuid;
  v_kind text := lower(btrim(coalesce(p_kind, '')));
  v_name text := btrim(coalesce(p_name, ''));
  v_email text := lower(btrim(coalesce(p_email, '')));
  v_phone text := nullif(btrim(coalesce(p_phone, '')), '');
  v_business text := nullif(btrim(coalesce(p_business, '')), '');
  v_details text := nullif(btrim(coalesce(p_details, '')), '');
  v_id uuid;
begin
  -- Bots fill the hidden field; pretend it worked and save nothing.
  if coalesce(btrim(p_trap), '') <> '' then
    return jsonb_build_object('ok', true);
  end if;

  if v_kind not in ('agent', 'website', 'other') then
    raise exception 'Please choose what you need.' using errcode = '22023';
  end if;
  if length(v_name) < 2 or length(v_name) > 120 then
    raise exception 'Please add your name.' using errcode = '22023';
  end if;
  if v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]{2,}$' or length(v_email) > 200 then
    raise exception 'That email address does not look right.' using errcode = '22023';
  end if;
  if length(coalesce(v_phone, '')) > 40 or length(coalesce(v_business, '')) > 160 then
    raise exception 'One of the fields is too long.' using errcode = '22023';
  end if;
  if length(coalesce(v_details, '')) > 4000 then
    raise exception 'Please keep the details under 4000 characters.' using errcode = '22023';
  end if;

  -- Flood guards: 3 per email per hour, 40 in total per hour.
  if (select count(*) from inquiries where lower(email) = v_email and created_at > now() - interval '1 hour') >= 3
     or (select count(*) from inquiries where source = 'website' and created_at > now() - interval '1 hour') >= 40 then
    raise exception 'We already have your request. We will be in touch soon.' using errcode = '22023';
  end if;

  select id into v_aid from assistants where name = 'Ultron' limit 1;
  if v_aid is null then
    raise exception 'The form is not available right now.' using errcode = 'P0001';
  end if;

  insert into inquiries (assistant_id, kind, name, email, phone, business, details, source, status)
  values (v_aid, v_kind, v_name, v_email, v_phone, v_business, v_details, 'website', 'new')
  returning id into v_id;

  insert into activity_log (assistant_id, action, summary, source)
  values (v_aid, 'inquiry_received',
          'New ' || case v_kind when 'agent' then 'AI agent' when 'website' then 'website' else 'general' end
            || ' inquiry from ' || v_name || coalesce(' (' || v_business || ')', ''),
          case v_kind when 'website' then 'websites' else 'agency' end);

  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.submit_inquiry(text, text, text, text, text, text, text) from public;
grant execute on function public.submit_inquiry(text, text, text, text, text, text, text) to anon, authenticated;
