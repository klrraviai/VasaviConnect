-- Phase 2 follow-up: complete least-privilege access for community records.
-- Apply after 202612210001_initial_schema.sql.

-- Prevent duplicate/unauthorized organization access.
drop policy if exists "Users read their own profile" on public.user_profiles;
create policy "Users read their own profile"
  on public.user_profiles for select
  using (id = auth.uid());

drop policy if exists "Users update their own profile" on public.user_profiles;
create policy "Users update their own profile"
  on public.user_profiles for update
  using (id = auth.uid())
  with check (id = auth.uid());

-- Families are visible only to their own members and administrators.
drop policy if exists "Own family members read family" on public.families;
create policy "Own family members read family"
  on public.families for select
  using (
    exists (
      select 1
      from public.family_members fm
      where fm.family_id = public.families.id
        and fm.user_id = auth.uid()
    )
    or public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Own family members read members"
  on public.family_members for select
  using (
    exists (
      select 1
      from public.family_members viewer
      where viewer.family_id = public.family_members.family_id
        and viewer.user_id = auth.uid()
    )
    or public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Family members insert family records"
  on public.family_members for insert
  with check (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Family administrators update family records"
  on public.family_members for update
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  )
  with check (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

-- Membership applications: submit, review, and audit state changes.
create policy "Applicants update their unreviewed application"
  on public.membership_applications for update
  using (
    applicant_id = auth.uid()
    and status in ('draft', 'submitted')
  )
  with check (
    applicant_id = auth.uid()
    and status in ('draft', 'submitted')
  );

create policy "Membership administrators update applications"
  on public.membership_applications for update
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
    or public.has_role('Membership Admin')
  )
  with check (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
    or public.has_role('Membership Admin')
  );

-- Role assignment is restricted to organization-level administrators.
create policy "Authorized admins read role assignments"
  on public.user_roles for select
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Organization admins manage role assignments"
  on public.user_roles for insert
  with check (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Organization admins update role assignments"
  on public.user_roles for update
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  )
  with check (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

create policy "Organization admins delete role assignments"
  on public.user_roles for delete
  using (
    public.has_role('Super Admin')
    or public.has_role('Organization Admin')
  );

-- Keep organization membership records scoped and non-public.
create policy "Authenticated users read organization metadata"
  on public.organizations for select
  to authenticated
  using (slug = 'manikonda');

-- Ensure updated_at cannot retain stale values.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_updated_at on public.organizations;
create trigger set_updated_at before update on public.organizations
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at on public.user_profiles;
create trigger set_updated_at before update on public.user_profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at on public.families;
create trigger set_updated_at before update on public.families
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at on public.family_members;
create trigger set_updated_at before update on public.family_members
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at on public.membership_applications;
create trigger set_updated_at before update on public.membership_applications
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at on public.privacy_preferences;
create trigger set_updated_at before update on public.privacy_preferences
for each row execute function public.set_updated_at();
