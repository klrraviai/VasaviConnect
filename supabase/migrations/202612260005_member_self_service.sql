-- Member self-service profile, family, application, and account-support data.
-- Apply after 202612260003_fix_profile_policy.sql.

-- Applicants can update only unreviewed membership applications.
drop policy if exists "Applicants update their unreviewed application" on public.membership_applications;
create policy "Applicants update their unreviewed application"
  on public.membership_applications for update
  using (applicant_id = auth.uid() and status in ('draft', 'submitted'))
  with check (applicant_id = auth.uid() and status in ('draft', 'submitted'));

-- A member may create a family for their own membership.
drop policy if exists "Members create their family" on public.families;
create policy "Members create their family"
  on public.families for insert
  with check (
    exists (
      select 1 from public.user_profiles profile
      where profile.id = auth.uid()
        and profile.organization_id = public.families.organization_id
    )
  );

-- Family members may update their own family and family name.
drop policy if exists "Own family members update family" on public.families;
create policy "Own family members update family"
  on public.families for update
  using (public.is_family_member(id))
  with check (public.is_family_member(id));

drop policy if exists "Own family members update own member record" on public.family_members;
create policy "Own family members update own member record"
  on public.family_members for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Allow a family to add or remove? Family members may only add dependants.
drop policy if exists "Family owners insert dependant records" on public.family_members;
create policy "Family owners insert dependant records"
  on public.family_members for insert
  with check (
    public.is_family_member(family_id)
    and user_id is null
  );

-- Account support requests provide a simple audit trail instead of exposing admin actions.
create table if not exists public.account_support_requests (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  user_id uuid not null references auth.users(id) on delete cascade,
  request_type text not null,
  message text not null default '',
  status text not null default 'open' check (status in ('open','reviewing','resolved','closed')),
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

alter table public.account_support_requests enable row level security;

drop policy if exists "Users manage their support requests" on public.account_support_requests;
create policy "Users manage their support requests"
  on public.account_support_requests for all
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Atomically create a family and link the applicant when family registration is selected.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  org_id uuid;
  family_uuid uuid;
  membership_type text;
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
    organization_id, applicant_id, status, submitted_at
  )
  values (org_id, new.id, 'submitted', now());

  membership_type := coalesce(new.raw_user_meta_data ->> 'membership_type', 'individual');
  if membership_type = 'family' then
    insert into public.families (
      organization_id, family_id, family_name
    )
    values (
      org_id,
      'FM-' || upper(substr(replace(new.id::text, '-', ''), 1, 6)),
      coalesce(new.raw_user_meta_data ->> 'full_name', 'My Family') || ' Family'
    )
    returning id into family_uuid;

    insert into public.family_members (
      family_id, user_id, full_name, relationship, is_adult
    )
    values (
      family_uuid, new.id,
      coalesce(new.raw_user_meta_data ->> 'full_name', ''),
      'Self', true
    );
  end if;

  return new;
end;
$$;
