-- Esquema usado por el workflow (Supabase / pgvector). Embeddings: nomic-embed-text (768 dim).
create extension if not exists vector with schema extensions;

create table if not exists public.documents (
  id bigint generated always as identity primary key,
  content text,
  metadata jsonb,
  embedding extensions.vector(768)
);
create index if not exists documents_embedding_idx on public.documents using hnsw (embedding extensions.vector_cosine_ops);
create index if not exists documents_metadata_idx on public.documents using gin (metadata jsonb_path_ops);
create index if not exists documents_archivo_idx on public.documents ((metadata ->> 'archivo'));

create or replace function public.match_documents(query_embedding extensions.vector, match_count integer default null, filter jsonb default '{}'::jsonb)
returns table(id bigint, content text, metadata jsonb, similarity double precision)
language plpgsql set search_path to 'public','extensions' as $$
#variable_conflict use_column
begin
  return query
  select id, content, metadata, 1 - (documents.embedding <=> query_embedding) as similarity
  from public.documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

create table if not exists public.consultas_log (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  empleado text, email text, pregunta text not null,
  accion text, area text, respuesta text,
  fuentes jsonb default '[]'::jsonb, confianza text, origen text default 'agente'
);
create table if not exists public.errores_log (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  workflow text, nodo text, mensaje text, ejecucion_id text
);
alter table public.documents enable row level security;
alter table public.consultas_log enable row level security;
alter table public.errores_log enable row level security;
