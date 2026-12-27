-- Fix recursive family policies and create membership applications inside the
-- trusted auth trigger so email-confirmation signups do not need an app session.
-- Apply after the initial schema and phase 2 hardening migrations.

create or replace function public.is_family_member(target_family_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, auth
set row_security = off
as $$
  select exists (
    select 1
    from public.family_members fm
    where fm.family_id = target_family_id
      and fm.user_id = auth.uid()
  );
$$;

drop policy if exists "Own family members read family" on public.families;
create policy "Own family members read family"
  on public.families for select
  using (
    public.is_family_member(id)
    or public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

drop policy if exists "Own family members read members" on public.family_members;
create policy "Own family members read members"
  on public.family_members for select
  using (
    public.is_family_member(family_id)
    or public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  org_id uuid;
begin
  select id into org_id
  from public.organizations
  where slug = 'manikonda'
  limit 1;

  if org_id is null then
    raise exception 'Organization manikonda is not configured';
  end if;

  insert into public.user_profiles (id, organization_id, full_name, phone)
  values (
    new.id,
    org_id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.raw_user_meta_data ->> 'phone', '')
  );

  insert into public.privacy_preferences (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  insert into public.membership_applications (
    organization_id,
    applicant_id,
    status,
    submitted_at
  )
  values (org_id, new.id, 'submitted', now());

  return new;
end;
$$;
