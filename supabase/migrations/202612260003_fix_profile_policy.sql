-- Fix infinite recursion in the approved-member profile directory policy.
-- Run this after 202612220002_harden_phase2.sql.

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

drop policy if exists "Approved members read approved directory profiles"
  on public.user_profiles;

create policy "Approved members read approved directory profiles"
  on public.user_profiles for select
  using (
    status = 'approved'
    and public.has_role('Approved Member')
  );
