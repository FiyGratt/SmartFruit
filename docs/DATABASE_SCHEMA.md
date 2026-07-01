# SmartFruit Database Schema

Run this SQL in the Supabase SQL editor after creating a new project.

```sql
create type public.user_role as enum (
  'consumer',
  'researcher',
  'lab_assistant',
  'inspector',
  'admin'
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role public.user_role not null default 'consumer',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.analysis_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  image_url text not null,
  image_path text not null,
  maturity_stage text not null,
  confidence numeric(5,2) not null,
  mean_red numeric(8,3) not null,
  mean_green numeric(8,3) not null,
  mean_blue numeric(8,3) not null,
  tomato_pixel_ratio numeric(6,4) not null,
  estimated_firmness numeric(8,3),
  estimated_lycopene numeric(8,3),
  estimated_carotenoids numeric(8,3),
  quality_warning text,
  location_note text,
  user_note text,
  processing_version text not null default 'rgb-rules-v1',
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.analysis_records enable row level security;

create policy "Users can read own profile"
on public.profiles for select
using (auth.uid() = id);

create policy "Users can insert own profile"
on public.profiles for insert
with check (auth.uid() = id);

create policy "Users can update own profile"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

create policy "Users can read own analysis"
on public.analysis_records for select
using (auth.uid() = user_id);

create policy "Users can insert own analysis"
on public.analysis_records for insert
with check (auth.uid() = user_id);

create policy "Users can delete own analysis"
on public.analysis_records for delete
using (auth.uid() = user_id);

create policy "Admins can read all analysis"
on public.analysis_records for select
using (
  exists (
    select 1 from public.profiles
    where profiles.id = auth.uid()
    and profiles.role = 'admin'
  )
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();
```

Create a private Supabase Storage bucket named:

```text
tomato-images
```

Recommended storage policies:

```sql
create policy "Authenticated users can upload tomato images"
on storage.objects for insert
to authenticated
with check (bucket_id = 'tomato-images');

create policy "Authenticated users can read tomato images"
on storage.objects for select
to authenticated
using (bucket_id = 'tomato-images');

create policy "Users can delete own tomato images"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'tomato-images'
  and owner = auth.uid()
);
```

