-- Phase 2: Vasavi Connect initial development schema
-- Review and test in Supabase development project before production.

create extension if not exists pgcrypto;

create type public.membership_status as enum (
  'draft', 'submitted', 'under_review', 'approved', 'rejected', 'suspended'
);

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  address text,
  phone text,
  email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  organization_id uuid not null references public.organizations(id),
  full_name text,
  phone text,
  status public.membership_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.families (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  family_id text not null,
  family_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, family_id)
);

create table public.family_members (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  user_id uuid references auth.users(id),
  full_name text not null,
  relationship text,
  is_adult boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.membership_applications (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  applicant_id uuid not null references auth.users(id),
  family_id uuid references public.families(id),
  status public.membership_status not null default 'submitted',
  rejection_reason text,
  submitted_at timestamptz,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.roles (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  name text not null,
  unique (organization_id, name)
);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  user_id uuid not null references auth.users(id) on delete cascade,
  role_id uuid not null references public.roles(id) on delete cascade,
  granted_by uuid references auth.users(id),
  granted_at timestamptz not null default now(),
  unique (organization_id, user_id, role_id)
);

create table public.privacy_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  show_phone boolean not null default false,
  show_email boolean not null default false,
  birthday_greetings boolean not null default false,
  anniversary_greetings boolean not null default false,
  email_notifications boolean not null default true,
  push_notifications boolean not null default true,
  whatsapp_notifications boolean not null default false,
  sms_notifications boolean not null default false,
  updated_at timestamptz not null default now()
);

create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id),
  actor_id uuid references auth.users(id),
  action text not null,
  entity_type text,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.has_role(role_name text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    where ur.user_id = auth.uid()
      and r.name = role_name
  );
$$;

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

  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.organizations enable row level security;
alter table public.user_profiles enable row level security;
alter table public.families enable row level security;
alter table public.family_members enable row level security;
alter table public.membership_applications enable row level security;
alter table public.roles enable row level security;
alter table public.user_roles enable row level security;
alter table public.privacy_preferences enable row level security;
alter table public.audit_logs enable row level security;

-- Development seed: remove or replace before production.
insert into public.organizations (name, slug, address)
values ('Sri Vasavi Mata Organization', 'manikonda', 'Manikonda, Hyderabad, Telangana')
on conflict (slug) do nothing;

insert into public.roles (organization_id, name)
select o.id, r.name
from public.organizations o
cross join (values
  ('Super Admin'),
  ('Organization Admin'),
  ('Membership Admin'),
  ('Finance Admin'),
  ('Event Coordinator'),
  ('Approved Member')
) as r(name)
where o.slug = 'manikonda'
on conflict (organization_id, name) do nothing;

-- Own profile and privacy settings.
create policy "Users read their own profile"
  on public.user_profiles for select
  using (id = auth.uid());

create policy "Users update their own profile"
  on public.user_profiles for update
  using (id = auth.uid())
  with check (id = auth.uid());

create policy "Users manage their privacy preferences"
  on public.privacy_preferences for all
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Administrators may read and manage membership records.
create policy "Membership admins read applications"
  on public.membership_applications for select
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
    or public.has_role('Membership Admin')
  );

create policy "Applicants read their own application"
  on public.membership_applications for select
  using (applicant_id = auth.uid());

create policy "Applicants create their own draft application"
  on public.membership_applications for insert
  with check (applicant_id = auth.uid());

-- Keep directory access restricted to approved members and admins.
create policy "Approved members read approved directory profiles"
  on public.user_profiles for select
  using (
    status = 'approved'
    and public.has_role('Approved Member')
  );

create policy "Authorized admins read profiles"
  on public.user_profiles for select
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
    or public.has_role('Membership Admin')
  );

create policy "Authorized admins read audit logs"
  on public.audit_logs for select
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );
