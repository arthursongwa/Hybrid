create table public.profiles (
    user_id uuid primary key references auth.users (id) on delete cascade,
    display_name text not null default '',
    start_weight_kg numeric(5, 2),
    vma_kmh numeric(4, 1),
    cooper_meters integer,
    target_half_marathon_pace text,
    simulated_date date,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    check (start_weight_kg is null or start_weight_kg > 0),
    check (vma_kmh is null or vma_kmh > 0),
    check (cooper_meters is null or cooper_meters between 600 and 2200)
);

create table public.training_weeks (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    week_number smallint not null check (week_number between 1 and 20),
    planned_km numeric(6, 2) not null default 0 check (planned_km >= 0),
    unique (user_id, week_number)
);

create table public.running_workouts (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    scheduled_date date not null,
    title text not null,
    planned_km numeric(6, 2) check (planned_km is null or planned_km >= 0),
    target_pace text,
    status text not null default 'planned'
        check (status in ('planned', 'done', 'skipped')),
    actual_km numeric(6, 2) check (actual_km is null or actual_km >= 0),
    duration_seconds integer check (duration_seconds is null or duration_seconds >= 0),
    average_heart_rate smallint check (average_heart_rate is null or average_heart_rate > 0),
    note text not null default '',
    created_at timestamptz not null default now()
);

create table public.nutrition_days (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    day_date date not null,
    day_type text not null default '',
    calorie_target integer check (calorie_target is null or calorie_target >= 0),
    calories integer check (calories is null or calories >= 0),
    protein_g numeric(7, 2) check (protein_g is null or protein_g >= 0),
    carbs_g numeric(7, 2) check (carbs_g is null or carbs_g >= 0),
    fat_g numeric(7, 2) check (fat_g is null or fat_g >= 0),
    weight_kg numeric(5, 2) check (weight_kg is null or weight_kg > 0),
    sleep text not null default '',
    note text not null default '',
    unique (user_id, day_date)
);

create table public.gym_templates (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    name text not null,
    day_of_week smallint check (day_of_week is null or day_of_week between 0 and 6),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    unique (id, user_id)
);

create table public.gym_template_exercises (
    id uuid primary key default gen_random_uuid(),
    template_id uuid not null references public.gym_templates (id) on delete cascade,
    position smallint not null check (position >= 0),
    exercise_name text not null,
    planned_sets smallint not null default 3 check (planned_sets between 1 and 20),
    reps_min smallint check (reps_min is null or reps_min > 0),
    reps_max smallint check (reps_max is null or reps_max > 0),
    target_load_kg numeric(7, 2) check (target_load_kg is null or target_load_kg >= 0),
    note text not null default '',
    through_week smallint check (through_week is null or through_week between 1 and 20),
    unique (template_id, position),
    check (reps_min is null or reps_max is null or reps_min <= reps_max)
);

create table public.gym_sessions (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    template_id uuid,
    session_date date not null,
    name text not null,
    note text not null default '',
    status text not null default 'in_progress'
        check (status in ('in_progress', 'completed', 'abandoned')),
    started_at timestamptz not null default now(),
    completed_at timestamptz,
    foreign key (template_id, user_id)
        references public.gym_templates (id, user_id)
        on delete set null (template_id)
);

create table public.gym_session_exercises (
    id uuid primary key default gen_random_uuid(),
    session_id uuid not null references public.gym_sessions (id) on delete cascade,
    position smallint not null check (position >= 0),
    exercise_name text not null,
    unique (session_id, position)
);

create table public.gym_sets (
    id uuid primary key default gen_random_uuid(),
    session_exercise_id uuid not null references public.gym_session_exercises (id) on delete cascade,
    set_number smallint not null check (set_number between 1 and 20),
    load_kg numeric(7, 2) not null default 0 check (load_kg >= 0),
    repetitions smallint not null check (repetitions > 0),
    created_at timestamptz not null default now(),
    unique (session_exercise_id, set_number)
);

create table public.milestones (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users (id) on delete cascade,
    milestone_date date,
    title text not null,
    description text not null default '',
    completed_at timestamptz
);

create index running_workouts_user_date_idx
    on public.running_workouts (user_id, scheduled_date);
create index gym_templates_user_idx
    on public.gym_templates (user_id);
create index gym_sessions_user_date_idx
    on public.gym_sessions (user_id, session_date desc);
create index gym_session_exercises_session_idx
    on public.gym_session_exercises (session_id, position);
create index gym_sets_exercise_idx
    on public.gym_sets (session_exercise_id, set_number);
create index milestones_user_date_idx
    on public.milestones (user_id, milestone_date);

alter table public.profiles enable row level security;
alter table public.training_weeks enable row level security;
alter table public.running_workouts enable row level security;
alter table public.nutrition_days enable row level security;
alter table public.gym_templates enable row level security;
alter table public.gym_template_exercises enable row level security;
alter table public.gym_sessions enable row level security;
alter table public.gym_session_exercises enable row level security;
alter table public.gym_sets enable row level security;
alter table public.milestones enable row level security;

create policy profiles_owner_all on public.profiles
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy training_weeks_owner_all on public.training_weeks
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy running_workouts_owner_all on public.running_workouts
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy nutrition_days_owner_all on public.nutrition_days
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy gym_templates_owner_all on public.gym_templates
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy gym_template_exercises_owner_all on public.gym_template_exercises
    for all to authenticated
    using (
        exists (
            select 1
            from public.gym_templates t
            where t.id = gym_template_exercises.template_id
              and t.user_id = auth.uid()
        )
    )
    with check (
        exists (
            select 1
            from public.gym_templates t
            where t.id = gym_template_exercises.template_id
              and t.user_id = auth.uid()
        )
    );

create policy gym_sessions_owner_all on public.gym_sessions
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy gym_session_exercises_owner_all on public.gym_session_exercises
    for all to authenticated
    using (
        exists (
            select 1
            from public.gym_sessions s
            where s.id = gym_session_exercises.session_id
              and s.user_id = auth.uid()
        )
    )
    with check (
        exists (
            select 1
            from public.gym_sessions s
            where s.id = gym_session_exercises.session_id
              and s.user_id = auth.uid()
        )
    );

create policy gym_sets_owner_all on public.gym_sets
    for all to authenticated
    using (
        exists (
            select 1
            from public.gym_session_exercises e
            join public.gym_sessions s on s.id = e.session_id
            where e.id = gym_sets.session_exercise_id
              and s.user_id = auth.uid()
        )
    )
    with check (
        exists (
            select 1
            from public.gym_session_exercises e
            join public.gym_sessions s on s.id = e.session_id
            where e.id = gym_sets.session_exercise_id
              and s.user_id = auth.uid()
        )
    );

create policy milestones_owner_all on public.milestones
    for all to authenticated
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = pg_catalog.now();
    return new;
end;
$$;

create trigger profiles_set_updated_at
    before update on public.profiles
    for each row execute function public.set_updated_at();

create trigger gym_templates_set_updated_at
    before update on public.gym_templates
    for each row execute function public.set_updated_at();

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.training_weeks to authenticated;
grant select, insert, update, delete on public.running_workouts to authenticated;
grant select, insert, update, delete on public.nutrition_days to authenticated;
grant select, insert, update, delete on public.gym_templates to authenticated;
grant select, insert, update, delete on public.gym_template_exercises to authenticated;
grant select, insert, update, delete on public.gym_sessions to authenticated;
grant select, insert, update, delete on public.gym_session_exercises to authenticated;
grant select, insert, update, delete on public.gym_sets to authenticated;
grant select, insert, update, delete on public.milestones to authenticated;
