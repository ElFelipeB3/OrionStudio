-- OrionStudio: ejecuta este archivo completo en Supabase > SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.project_tags (
 id uuid primary key default gen_random_uuid(),
 name text not null unique check (char_length(name) between 2 and 40),
 created_at timestamptz not null default now()
);
create table if not exists public.projects (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 2 and 90),
 url text not null,
 tag_id uuid references public.project_tags(id) on delete set null,
 thumbnail_url text,
 thumbnail_path text,
 is_visible boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists projects_visible_created_idx on public.projects(is_visible,created_at desc);
create index if not exists projects_tag_id_idx on public.projects(tag_id);
alter table public.project_tags enable row level security;
alter table public.projects enable row level security;
drop policy if exists "Public can read project tags" on public.project_tags;
create policy "Public can read project tags" on public.project_tags for select to anon,authenticated using(true);
drop policy if exists "Public can read visible projects" on public.projects;
create policy "Public can read visible projects" on public.projects for select to anon,authenticated using(is_visible=true);
-- No hay permisos públicos de escritura: las funciones serverless de Vercel
-- validan la sesión y el email administrador antes de usar la service-role key.
insert into public.project_tags(name) values ('Desarrollo Web & Gaming'),('Portafolio Profesional'),('Plataforma Web / Gaming') on conflict(name) do nothing;
insert into public.projects(name,url,tag_id,is_visible)
select s.name,s.url,t.id,true from (values
 ('Urban Builders','https://urbanbuilder.net','Desarrollo Web & Gaming'),
 ('Portafolio Profesional','https://elfelipeb3.orionstudio.fun','Portafolio Profesional'),
 ('Studio SK Project','https://www.studioskproject.art/','Plataforma Web / Gaming')
) as s(name,url,tag_name) left join public.project_tags t on t.name=s.tag_name
where not exists(select 1 from public.projects p where p.url=s.url);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('project-thumbnails','project-thumbnails',true,5242880,array['image/png','image/jpeg','image/webp'])
on conflict(id) do update set public=true,file_size_limit=5242880,allowed_mime_types=array['image/png','image/jpeg','image/webp'];
drop policy if exists "Public can view project thumbnails" on storage.objects;
create policy "Public can view project thumbnails" on storage.objects for select to anon,authenticated using(bucket_id='project-thumbnails');
