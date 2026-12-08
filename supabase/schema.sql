create extension if not exists pgcrypto;

create table if not exists public.site_admins (
	user_id uuid primary key references auth.users(id) on delete cascade,
	created_at timestamptz not null default now()
);

create table if not exists public.journal_posts (
	id uuid primary key default gen_random_uuid(),
	title text not null check (length(trim(title)) > 0),
	tag text not null check (length(trim(tag)) > 0),
	excerpt text not null,
	body text not null,
	published_at timestamptz not null default now(),
	created_by uuid not null default auth.uid() references auth.users(id)
);

create table if not exists public.daily_plans (
	plan_date date primary key,
	notes text not null default '',
	updated_at timestamptz not null default now(),
	created_by uuid not null default auth.uid() references auth.users(id)
);

create table if not exists public.daily_tasks (
	id uuid primary key default gen_random_uuid(),
	plan_date date not null,
	title text not null check (length(trim(title)) > 0),
	is_done boolean not null default false,
	position integer not null default 0,
	created_at timestamptz not null default now(),
	created_by uuid not null default auth.uid() references auth.users(id)
);

create index if not exists daily_tasks_plan_date_position_idx
	on public.daily_tasks (plan_date, position, created_at);

alter table public.site_admins enable row level security;
alter table public.journal_posts enable row level security;
alter table public.daily_plans enable row level security;
alter table public.daily_tasks enable row level security;

drop policy if exists "Admins can view their own access" on public.site_admins;
create policy "Admins can view their own access"
	on public.site_admins for select to authenticated
	using (user_id = auth.uid());

drop policy if exists "Journal is visible to everyone" on public.journal_posts;
create policy "Journal is visible to everyone"
	on public.journal_posts for select to anon, authenticated using (true);

drop policy if exists "Admins can publish journal notes" on public.journal_posts;
create policy "Admins can publish journal notes"
	on public.journal_posts for insert to authenticated
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Admins can edit journal notes" on public.journal_posts;
create policy "Admins can edit journal notes"
	on public.journal_posts for update to authenticated
	using (exists (select 1 from public.site_admins where user_id = auth.uid()))
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Admins can remove journal notes" on public.journal_posts;
create policy "Admins can remove journal notes"
	on public.journal_posts for delete to authenticated
	using (exists (select 1 from public.site_admins where user_id = auth.uid()));

drop policy if exists "Daily plans are visible to everyone" on public.daily_plans;
create policy "Daily plans are visible to everyone"
	on public.daily_plans for select to anon, authenticated using (true);

drop policy if exists "Admins can create daily plans" on public.daily_plans;
create policy "Admins can create daily plans"
	on public.daily_plans for insert to authenticated
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Admins can update daily plans" on public.daily_plans;
create policy "Admins can update daily plans"
	on public.daily_plans for update to authenticated
	using (exists (select 1 from public.site_admins where user_id = auth.uid()))
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Daily tasks are visible to everyone" on public.daily_tasks;
create policy "Daily tasks are visible to everyone"
	on public.daily_tasks for select to anon, authenticated using (true);

drop policy if exists "Admins can add daily tasks" on public.daily_tasks;
create policy "Admins can add daily tasks"
	on public.daily_tasks for insert to authenticated
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Admins can update daily tasks" on public.daily_tasks;
create policy "Admins can update daily tasks"
	on public.daily_tasks for update to authenticated
	using (exists (select 1 from public.site_admins where user_id = auth.uid()))
	with check (created_by = auth.uid() and exists (
		select 1 from public.site_admins where user_id = auth.uid()
	));

drop policy if exists "Admins can remove daily tasks" on public.daily_tasks;
create policy "Admins can remove daily tasks"
	on public.daily_tasks for delete to authenticated
	using (exists (select 1 from public.site_admins where user_id = auth.uid()));

grant select on public.journal_posts, public.daily_plans, public.daily_tasks to anon, authenticated;
grant select on public.site_admins to authenticated;
grant insert, update, delete on public.journal_posts, public.daily_plans, public.daily_tasks to authenticated;
