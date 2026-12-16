-- 販売管理：セキュリティ強化（Supabase の「SQL Editor」に貼って「Run」。1回だけ）
-- いまログインできる人（auth.users にいる人）だけを「社員」として登録し、
-- 社員のメールアドレスでログインした人しか、データを読み書きできないようにします。
-- あとから社員を増やすときは、Authentication で作ったあと、下の insert を1行実行してください：
--   insert into public.hanbai_staff(email) values ('new.person@example.com');

create table if not exists public.hanbai_staff (
  email     text primary key,
  added_at  timestamptz not null default now()
);
alter table public.hanbai_staff enable row level security;  -- 画面からは見えない・変えられない

insert into public.hanbai_staff(email)
  select lower(email) from auth.users where email is not null
  on conflict do nothing;

create or replace function public.hanbai_is_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.hanbai_staff where email = lower(auth.jwt() ->> 'email'));
$$;

drop policy if exists "staff_select" on public.hanbai_state;
drop policy if exists "staff_insert" on public.hanbai_state;
drop policy if exists "staff_update" on public.hanbai_state;
create policy "staff_select" on public.hanbai_state for select to authenticated using (public.hanbai_is_staff());
create policy "staff_insert" on public.hanbai_state for insert to authenticated with check (public.hanbai_is_staff() and id = 'main');
create policy "staff_update" on public.hanbai_state for update to authenticated using (public.hanbai_is_staff()) with check (public.hanbai_is_staff() and id = 'main');

-- 確認：ここに社員のメールアドレスが並べばOK
select email from public.hanbai_staff order by email;
