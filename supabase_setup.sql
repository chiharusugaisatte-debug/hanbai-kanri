-- 販売管理：データの置き場の準備（Supabase の「SQL Editor」に貼って「Run」）
-- 1回だけ実行します。

-- 1) 会社のデータ（1行に全部入れる）
create table if not exists public.hanbai_state (
  id          text primary key,
  data        jsonb not null,
  version     integer not null default 1,
  updated_by  text,
  updated_at  timestamptz not null default now()
);

-- 2) 保存のたびに前の内容を残す（まちがえて消したときに戻せるように）
create table if not exists public.hanbai_history (
  hid         bigserial primary key,
  id          text,
  data        jsonb,
  version     integer,
  updated_by  text,
  saved_at    timestamptz not null default now()
);
create or replace function public.hanbai_keep_history() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.hanbai_history(id, data, version, updated_by) values (old.id, old.data, old.version, old.updated_by);
  return new;
end $$;
drop trigger if exists hanbai_history_trg on public.hanbai_state;
create trigger hanbai_history_trg before update on public.hanbai_state
  for each row execute function public.hanbai_keep_history();

-- 3) ログインした人だけが読み書きできる（ログインしていない人は何も見えない）
alter table public.hanbai_state   enable row level security;
alter table public.hanbai_history enable row level security;
drop policy if exists "staff_select" on public.hanbai_state;
drop policy if exists "staff_insert" on public.hanbai_state;
drop policy if exists "staff_update" on public.hanbai_state;
create policy "staff_select" on public.hanbai_state for select to authenticated using (true);
create policy "staff_insert" on public.hanbai_state for insert to authenticated with check (id = 'main');
create policy "staff_update" on public.hanbai_state for update to authenticated using (true) with check (id = 'main');
-- 履歴は画面からは見せない（戻すときは Supabase の管理画面から）

-- 4) ほかの人が保存したら、開いている画面にすぐ知らせる
alter publication supabase_realtime add table public.hanbai_state;
