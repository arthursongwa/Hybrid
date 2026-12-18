create table if not exists public.user_app_state (
    user_id uuid primary key references auth.users (id) on delete cascade,
    payload jsonb not null check (jsonb_typeof(payload) = 'object')
);

alter table public.user_app_state enable row level security;

create policy user_app_state_owner_all on public.user_app_state
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

grant select, insert, update, delete on public.user_app_state to authenticated;
