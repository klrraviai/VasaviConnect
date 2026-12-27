-- Production feature tables and authorization helpers.
-- Apply after the three preceding migrations. Review policies in a staging project.

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  description text not null default '',
  location text not null default '',
  starts_at timestamptz not null,
  ends_at timestamptz,
  published boolean not null default false,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint events_end_after_start check (ends_at is null or ends_at >= starts_at)
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  body text not null,
  published boolean not null default false,
  published_at timestamptz,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.events enable row level security;
alter table public.announcements enable row level security;

create or replace function public.is_org_admin()
returns boolean
language sql
stable
security definer
set search_path = public, auth
set row_security = off
as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    where ur.user_id = auth.uid()
      and r.name in ('Super Admin', 'Organization Admin')
  );
$$;

create or replace function public.can_manage_community_content()
returns boolean
language sql
stable
security definer
set search_path = public, auth
set row_security = off
as $$
  select public.is_org_admin()
    or exists (
      select 1
      from public.user_roles ur
      join public.roles r on r.id = ur.role_id
      where ur.user_id = auth.uid()
        and r.name in ('Event Coordinator', 'Membership Admin')
    );
$$;

create policy "Authenticated users read published events"
  on public.events for select to authenticated
  using (published or public.can_manage_community_content());
create policy "Authorized users create events"
  on public.events for insert to authenticated
  with check (public.can_manage_community_content() and created_by = auth.uid());
create policy "Authorized users update events"
  on public.events for update to authenticated
  using (public.can_manage_community_content())
  with check (public.can_manage_community_content());
create policy "Authorized users delete events"
  on public.events for delete to authenticated
  using (public.can_manage_community_content());

create policy "Authenticated users read published announcements"
  on public.announcements for select to authenticated
  using (published or public.can_manage_community_content());
create policy "Authorized users create announcements"
  on public.announcements for insert to authenticated
  with check (public.can_manage_community_content() and created_by = auth.uid());
create policy "Authorized users update announcements"
  on public.announcements for update to authenticated
  using (public.can_manage_community_content())
  with check (public.can_manage_community_content());
create policy "Authorized users delete announcements"
  on public.announcements for delete to authenticated
  using (public.can_manage_community_content());

create or replace function public.approve_membership_application(
  application_id uuid,
  approved boolean,
  rejection_note text default null
)
returns void
language plpgsql
security definer
set search_path = public, auth
set row_security = off
as $$
declare
  application_row public.membership_applications%rowtype;
  next_status public.membership_status;
begin
  if not public.has_role('Super Admin')
     and not public.has_role('Organization Admin')
     and not public.has_role('Membership Admin') then
    raise exception 'Not authorized to review membership applications'
      using errcode = '42501';
  end if;

  select * into application_row
  from public.membership_applications
  where id = application_id
  for update;

  if not found then
    raise exception 'Membership application not found';
  end if;

  next_status := case when approved then 'approved'::public.membership_status
                      else 'rejected'::public.membership_status end;

  update public.membership_applications
  set status = next_status,
      rejection_reason = case when approved then null else rejection_note end,
      reviewed_by = auth.uid(),
      reviewed_at = now(),
      updated_at = now()
  where id = application_row.id;

  update public.user_profiles
  set status = next_status,
      updated_at = now()
  where id = application_row.applicant_id;

  insert into public.audit_logs (organization_id, actor_id, action, entity_type, entity_id)
  values (application_row.organization_id, auth.uid(),
          case when approved then 'membership_approved' else 'membership_rejected' end,
          'membership_application', application_row.id);
end;
$$;

grant execute on function public.approve_membership_application(uuid, boolean, text)
to authenticated;

-- Keep client profile edits from changing organization membership or approval status.
create or replace function public.guard_profile_privilege_fields()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is not null and auth.uid() = old.id and not public.is_org_admin() then
    new.status := old.status;
    new.organization_id := old.organization_id;
  end if;
  return new;
end;
$$;

drop trigger if exists guard_profile_privilege_fields on public.user_profiles;
create trigger guard_profile_privilege_fields
before update on public.user_profiles
for each row execute function public.guard_profile_privilege_fields();

-- Existing signup trigger creates each membership application atomically.
-- Remove unrestricted client-side applicant inserts; the trigger runs as owner.
drop policy if exists "Applicants create their own draft application"
  on public.membership_applications;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists events_set_updated_at on public.events;
create trigger events_set_updated_at before update on public.events
for each row execute function public.set_updated_at();
drop trigger if exists announcements_set_updated_at on public.announcements;
create trigger announcements_set_updated_at before update on public.announcements
for each row execute function public.set_updated_at();
