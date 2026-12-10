-- AlertaLocal 1.0 | Run once on a NEW Supabase project in SQL Editor.
-- Atomic schema; no service-role credentials in the frontend.
begin;
create type public.occurrence_status as enum ('pending','published','tracking','resolved','unconfirmed','archived','needs_changes','rejected','hidden');
create type public.entry_status as enum ('pending','approved','rejected','hidden');
create table public.profiles(id uuid primary key references auth.users(id) on delete cascade, display_name text not null default 'Cidadão' check(char_length(display_name) between 2 and 60), created_at timestamptz not null default now());
create table public.admin_users(user_id uuid primary key references auth.users(id) on delete cascade);
create table public.categories(id text primary key check(id ~ '^[a-z0-9-]{1,60}$'),name text unique not null check(char_length(name) between 2 and 70),description text not null default '' check(char_length(description)<=250),color text not null default '#64748b' check(color ~ '^#[0-9a-fA-F]{6}$'),icon text not null default 'dots',active boolean not null default true);
insert into public.categories(id,name,description,color,icon) values
('flood','Alagamento','Ruas alagadas e acúmulo de água','#2377c8','waves'),('infra','Infraestrutura','Buracos, calçadas e pavimentação','#c47b20','road'),('light','Iluminação','Postes e iluminação defeituosa','#9b6c13','bulb'),('environment','Meio ambiente','Lixo irregular e árvores caídas','#218354','leaf'),('traffic','Trânsito','Vias e sinalização','#b84b53','traffic'),('public','Espaços públicos','Praças e equipamentos','#7255af','park'),('other','Outros','Demais ocorrências urbanas','#64748b','dots');
create table public.occurrences(id uuid primary key, user_id uuid not null references public.profiles(id) on delete restrict,category_id text not null references public.categories(id),title text not null check(char_length(trim(title)) between 5 and 100),description text not null check(char_length(trim(description)) between 10 and 2000),address text not null check(char_length(trim(address)) between 1 and 250),latitude double precision not null check(latitude between -90 and 90),longitude double precision not null check(longitude between -180 and 180),status public.occurrence_status not null default 'pending',created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table public.entries(id uuid primary key,user_id uuid not null references public.profiles(id) on delete restrict,occurrence_id uuid not null references public.occurrences(id) on delete cascade,kind text not null check(kind in ('comment','update')),content text not null check(char_length(trim(content)) between 3 and 1500),status public.entry_status not null default 'pending',created_at timestamptz not null default now());
create table public.occurrence_media(id uuid primary key default gen_random_uuid(),occurrence_id uuid not null references public.occurrences(id) on delete cascade,entry_id uuid references public.entries(id) on delete cascade,user_id uuid not null references public.profiles(id) on delete restrict,path text not null unique,mime text not null,media_type text not null check(media_type in ('image','video','audio')),description text not null default '' check(char_length(description)<=250),size_bytes bigint not null check(size_bytes>0),created_at timestamptz not null default now());
create table public.confirmations(occurrence_id uuid references public.occurrences(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,created_at timestamptz not null default now(),primary key(occurrence_id,user_id));
create table public.follows(occurrence_id uuid references public.occurrences(id) on delete cascade,user_id uuid references public.profiles(id) on delete cascade,created_at timestamptz not null default now(),primary key(occurrence_id,user_id));
create table public.status_history(id uuid primary key default gen_random_uuid(),occurrence_id uuid not null references public.occurrences(id) on delete cascade,changed_by uuid references public.profiles(id) on delete set null,previous_status public.occurrence_status,new_status public.occurrence_status not null,description text not null default '',created_at timestamptz not null default now());
create table public.notifications(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,occurrence_id uuid not null references public.occurrences(id) on delete cascade,message text not null,read_at timestamptz,created_at timestamptz not null default now());
create table public.reports(id uuid primary key default gen_random_uuid(),occurrence_id uuid not null references public.occurrences(id) on delete cascade,entry_id uuid references public.entries(id) on delete cascade,user_id uuid not null references public.profiles(id) on delete cascade,reason text not null check(char_length(trim(reason)) between 5 and 500),resolved_at timestamptz,created_at timestamptz not null default now());
create unique index reports_unique on public.reports(user_id,occurrence_id,coalesce(entry_id,'00000000-0000-0000-0000-000000000000'::uuid)) where resolved_at is null;
create index occurrences_status_date on public.occurrences(status,created_at desc);
create index occurrences_user_date on public.occurrences(user_id,created_at desc);
create index occurrences_category on public.occurrences(category_id);
create index entries_occ_date on public.entries(occurrence_id,created_at);
create index entries_status on public.entries(status,created_at);
create index media_occ on public.occurrence_media(occurrence_id);
create index media_entry on public.occurrence_media(entry_id);
create index history_occ on public.status_history(occurrence_id,created_at);
create index notifications_user on public.notifications(user_id,created_at desc);
create index reports_open on public.reports(created_at) where resolved_at is null;

-- Roles are managed exclusively by a database operator, never by user metadata.
create function public.is_admin() returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.admin_users where user_id=auth.uid())$$;
create function public.is_public_status(s public.occurrence_status) returns boolean language sql immutable set search_path='' as $$select s in ('published','tracking','resolved','unconfirmed','archived')$$;
create function public.can_read_occurrence(p_id uuid) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.occurrences o where o.id=p_id and (public.is_public_status(o.status) or o.user_id=auth.uid() or public.is_admin()))$$;
create function public.can_interact(p_id uuid) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.occurrences o where o.id=p_id and o.status in ('published','tracking','unconfirmed'))$$;
create function public.can_read_entry(p_id uuid) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.entries e where e.id=p_id and public.can_read_occurrence(e.occurrence_id) and (e.status='approved' or e.user_id=auth.uid() or public.is_admin()))$$;
create function public.can_read_profile(p_id uuid) returns boolean language sql stable security definer set search_path='' as $$select p_id=auth.uid() or public.is_admin() or exists(select 1 from public.occurrences o where o.user_id=p_id and public.can_read_occurrence(o.id)) or exists(select 1 from public.entries e where e.user_id=p_id and public.can_read_entry(e.id)) or exists(select 1 from public.status_history h where h.changed_by=p_id and public.can_read_occurrence(h.occurrence_id))$$;
create function public.can_read_media(p_path text) returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.occurrence_media m where m.path=p_path and public.can_read_occurrence(m.occurrence_id) and (m.entry_id is null or public.can_read_entry(m.entry_id)))$$;
create function public.is_unlinked_media(p_path text) returns boolean language sql stable security definer set search_path='' as $$select not exists(select 1 from public.occurrence_media m where m.path=p_path)$$;
create function public.can_upload_path(p_path text) returns boolean language sql stable security definer set search_path='' as $$select auth.uid() is not null and p_path ~ ('^'||auth.uid()::text||'/[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp|mp4|webm|mp3|m4a|ogg|wav|aac)$') and (select count(*) from storage.objects where bucket_id='evidence' and name like auth.uid()::text||'/%') < 200$$;
create function public.new_profile() returns trigger language plpgsql security definer set search_path='' as $$begin insert into public.profiles(id,display_name) values(new.id,case when char_length(trim(coalesce(new.raw_user_meta_data->>'display_name',''))) between 2 and 60 then trim(new.raw_user_meta_data->>'display_name') else 'Cidadão' end) on conflict do nothing; return new; end$$;
create trigger on_alertalocal_user_created after insert on auth.users for each row execute function public.new_profile();
insert into public.profiles(id,display_name) select id,'Cidadão' from auth.users on conflict do nothing;

-- Explicit privileges: read only through RLS; writes go through validated RPCs.
do $$declare t text; begin foreach t in array array['profiles','admin_users','categories','occurrences','entries','occurrence_media','confirmations','follows','status_history','notifications','reports'] loop execute format('alter table public.%I enable row level security',t); execute format('revoke all on public.%I from anon, authenticated, public',t); end loop; end$$;
grant select on public.categories,public.occurrences,public.entries,public.occurrence_media,public.confirmations,public.status_history to anon,authenticated;
grant select on public.follows,public.notifications,public.reports to authenticated;
grant select(id,display_name) on public.profiles to anon,authenticated;
-- Public profile aliases only, never email or authentication metadata.
create policy profile_read on public.profiles for select to anon,authenticated using (public.can_read_profile(id));
create policy category_read on public.categories for select to anon,authenticated using(true);
create policy occurrence_read on public.occurrences for select to anon,authenticated using(public.is_public_status(status) or user_id=auth.uid() or public.is_admin());
create policy entry_read on public.entries for select to anon,authenticated using(public.can_read_occurrence(occurrence_id) and (status='approved' or user_id=auth.uid() or public.is_admin()));
create policy media_read on public.occurrence_media for select to anon,authenticated using(public.can_read_occurrence(occurrence_id) and (entry_id is null or public.can_read_entry(entry_id)));
create policy confirmation_read on public.confirmations for select to anon,authenticated using(public.can_read_occurrence(occurrence_id));
create policy follow_read on public.follows for select to authenticated using(user_id=auth.uid());
create policy history_read on public.status_history for select to anon,authenticated using(public.can_read_occurrence(occurrence_id));
create policy notification_read on public.notifications for select to authenticated using(user_id=auth.uid());
create policy report_read on public.reports for select to authenticated using(user_id=auth.uid() or public.is_admin());

-- Private bucket: nonpublished files cannot be signed by guests.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('evidence','evidence',false,26214400,array['image/jpeg','image/png','image/webp','video/mp4','video/webm','audio/mpeg','audio/mp4','audio/ogg','audio/webm','audio/wav','audio/x-wav','audio/aac']);
create policy alertalocal_media_upload on storage.objects for insert to authenticated with check(bucket_id='evidence' and public.can_upload_path(name));
create policy alertalocal_media_read on storage.objects for select to anon,authenticated using(bucket_id='evidence' and (public.can_read_media(name) or public.is_admin() or (auth.uid() is not null and split_part(name,'/',1)=auth.uid()::text)));
create policy alertalocal_media_cleanup on storage.objects for delete to authenticated using(bucket_id='evidence' and split_part(name,'/',1)=auth.uid()::text and public.is_unlinked_media(name));

create function public.notify_followers(p_id uuid,p_message text,p_actor uuid) returns void language sql security definer set search_path='' as $$insert into public.notifications(user_id,occurrence_id,message) select distinct u,p_id,p_message from (select user_id u from public.follows where occurrence_id=p_id union select user_id from public.occurrences where id=p_id) x where u is distinct from p_actor$$;
create function public.record_history() returns trigger language plpgsql security definer set search_path='' as $$begin
 if tg_op='INSERT' then insert into public.status_history(occurrence_id,changed_by,new_status,description) values(new.id,new.user_id,new.status,case when new.status='pending' then 'Registro recebido para análise.' else 'Registro inicial de demonstração.' end);
 elsif old.status is distinct from new.status then insert into public.status_history(occurrence_id,changed_by,previous_status,new_status,description) values(new.id,auth.uid(),old.status,new.status,coalesce(nullif(current_setting('alertalocal.status_note',true),''),'Status atualizado.')); perform public.notify_followers(new.id,'O status de uma ocorrência acompanhada foi alterado.',auth.uid()); end if;
 return new;
end$$;
create trigger occurrence_history after insert or update of status on public.occurrences for each row execute function public.record_history();

-- Validate file metadata against the actual stored object and restrict to own path.
create function public.attach_media(p_occ uuid,p_entry uuid,p_media jsonb) returns void language plpgsql security definer set search_path='' as $$declare x jsonb; obj storage.objects%rowtype; m text; k text; sz bigint; begin
 if jsonb_typeof(p_media) is distinct from 'array' or jsonb_array_length(p_media)>5 then raise exception 'Limite de 5 arquivos.'; end if;
 for x in select value from jsonb_array_elements(p_media) loop
  if split_part(x->>'path','/',1) is distinct from auth.uid()::text or split_part(x->>'path','/',2) is distinct from p_occ::text then raise exception 'Arquivo fora da pasta autorizada.'; end if;
  select * into obj from storage.objects where bucket_id='evidence' and name=x->>'path';
  if not found then raise exception 'Arquivo não localizado no Storage.'; end if;
  m:=obj.metadata->>'mimetype'; sz:=(obj.metadata->>'size')::bigint;
  if m not in ('image/jpeg','image/png','image/webp','video/mp4','video/webm','audio/mpeg','audio/mp4','audio/ogg','audio/webm','audio/wav','audio/x-wav','audio/aac') or m is null or sz is null or sz<=0 then raise exception 'Tipo ou tamanho de arquivo inválido.'; end if;
  k:=split_part(m,'/',1);
  if sz>(case k when 'image' then 5242880 when 'audio' then 10485760 else 26214400 end) then raise exception 'Arquivo excede o limite da categoria.'; end if;
  insert into public.occurrence_media(occurrence_id,entry_id,user_id,path,mime,media_type,description,size_bytes) values(p_occ,p_entry,auth.uid(),obj.name,m,k,coalesce(x->>'description',''),sz);
 end loop;
end$$;
create function public.create_occurrence(p_id uuid,p_title text,p_description text,p_category text,p_address text,p_lat double precision,p_lng double precision,p_media jsonb default '[]') returns uuid language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null then raise exception 'Autenticação necessária.'; end if;
 if not exists(select 1 from public.categories where id=p_category and active) then raise exception 'Categoria inválida.'; end if;
 insert into public.occurrences(id,user_id,title,description,category_id,address,latitude,longitude) values(p_id,auth.uid(),trim(p_title),trim(p_description),p_category,trim(p_address),p_lat,p_lng);
 perform public.attach_media(p_id,null,p_media); return p_id;
end$$;
create function public.edit_occurrence(p_id uuid,p_title text,p_description text,p_category text,p_address text,p_lat double precision,p_lng double precision) returns void language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null then raise exception 'Autenticação necessária.'; end if;
 if not exists(select 1 from public.categories where id=p_category and active) then raise exception 'Categoria inválida.'; end if;
 perform set_config('alertalocal.status_note','Registro corrigido e reenviado para análise.',true);
 update public.occurrences set title=trim(p_title),description=trim(p_description),category_id=p_category,address=trim(p_address),latitude=p_lat,longitude=p_lng,status='pending',updated_at=now() where id=p_id and user_id=auth.uid() and status in ('pending','needs_changes');
 if not found then raise exception 'Edição permitida apenas ao autor antes da publicação.'; end if;
end$$;
create function public.moderate_occurrence(p_id uuid,p_status public.occurrence_status,p_note text default '') returns void language plpgsql security definer set search_path='' as $$begin
 if not public.is_admin() then raise exception 'Acesso administrativo necessário.'; end if;
 if char_length(coalesce(p_note,''))>500 then raise exception 'Justificativa muito longa.'; end if;
 perform set_config('alertalocal.status_note',coalesce(nullif(trim(p_note),''),'Status alterado pela moderação.'),true);
 update public.occurrences set status=p_status,updated_at=now() where id=p_id;
 if not found then raise exception 'Ocorrência não localizada.'; end if;
end$$;
create function public.confirm_occurrence(p_id uuid) returns void language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null or not public.can_interact(p_id) or exists(select 1 from public.occurrences where id=p_id and user_id=auth.uid()) then raise exception 'Confirmação não permitida.'; end if;
 insert into public.confirmations(occurrence_id,user_id) values(p_id,auth.uid()) on conflict do nothing;
end$$;
create function public.set_follow(p_id uuid,p_follow boolean) returns void language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null or not public.can_read_occurrence(p_id) then raise exception 'Acompanhamento não permitido.'; end if;
 if p_follow then insert into public.follows(occurrence_id,user_id) values(p_id,auth.uid()) on conflict do nothing; else delete from public.follows where occurrence_id=p_id and user_id=auth.uid(); end if;
end$$;
create function public.post_entry(p_id uuid,p_occ uuid,p_kind text,p_content text,p_media jsonb default '[]') returns uuid language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null or not public.can_interact(p_occ) then raise exception 'Interação não permitida.'; end if;
 if p_kind='comment' and p_media<>'[]'::jsonb then raise exception 'Anexe mídia a uma atualização, não a um comentário.'; end if;
 insert into public.entries(id,user_id,occurrence_id,kind,content) values(p_id,auth.uid(),p_occ,p_kind,trim(p_content));
 perform public.attach_media(p_occ,p_id,p_media); return p_id;
end$$;
create function public.moderate_entry(p_id uuid,p_status public.entry_status) returns void language plpgsql security definer set search_path='' as $$declare e public.entries%rowtype; old_status public.entry_status; begin
 if not public.is_admin() then raise exception 'Acesso administrativo necessário.'; end if;
 select * into e from public.entries where id=p_id for update;
 if not found then raise exception 'Interação não localizada.'; end if;
 old_status:=e.status;
 update public.entries set status=p_status where id=p_id;
 if p_status='approved' and old_status is distinct from p_status then
 update public.occurrences set updated_at=now() where id=e.occurrence_id;
 perform public.notify_followers(e.occurrence_id,case e.kind when 'update' then 'Uma ocorrência acompanhada recebeu uma atualização.' else 'Uma ocorrência acompanhada recebeu um comentário.' end,e.user_id);
 end if;
end$$;
create function public.report_content(p_occ uuid,p_entry uuid,p_reason text) returns void language plpgsql security definer set search_path='' as $$begin
 if auth.uid() is null or not public.can_read_occurrence(p_occ) or (p_entry is not null and (not public.can_read_entry(p_entry) or not exists(select 1 from public.entries where id=p_entry and occurrence_id=p_occ))) then raise exception 'Denúncia não permitida.'; end if;
 insert into public.reports(occurrence_id,entry_id,user_id,reason) values(p_occ,p_entry,auth.uid(),trim(p_reason)) on conflict do nothing;
end$$;
create function public.resolve_report(p_id uuid) returns void language plpgsql security definer set search_path='' as $$begin if not public.is_admin() then raise exception 'Acesso administrativo necessário.'; end if; update public.reports set resolved_at=now() where id=p_id; end$$;
create function public.update_profile(p_name text) returns void language plpgsql security definer set search_path='' as $$begin if auth.uid() is null then raise exception 'Autenticação necessária.'; end if; update public.profiles set display_name=trim(p_name) where id=auth.uid(); end$$;
create function public.mark_notifications() returns void language plpgsql security definer set search_path='' as $$begin update public.notifications set read_at=now() where user_id=auth.uid() and read_at is null; end$$;
create function public.save_category(p_id text,p_name text,p_description text,p_color text,p_active boolean) returns void language plpgsql security definer set search_path='' as $$begin if not public.is_admin() then raise exception 'Acesso administrativo necessário.'; end if; insert into public.categories(id,name,description,color,active) values(p_id,trim(p_name),trim(p_description),p_color,p_active) on conflict(id) do update set name=excluded.name,description=excluded.description,color=excluded.color,active=excluded.active; end$$;
create function public.dashboard_stats(p_public_only boolean default false) returns jsonb language plpgsql stable security definer set search_path='' as $$declare a boolean:=public.is_admin() and not coalesce(p_public_only,false); result jsonb; begin
 select jsonb_build_object('total',count(*),'pending',count(*) filter(where status='pending'),'active',count(*) filter(where status in ('published','tracking','unconfirmed')),'resolved',count(*) filter(where status='resolved'),'statuses',coalesce((select jsonb_agg(jsonb_build_object('key',s.status,'count',s.n)) from (select status,count(*) n from public.occurrences where a or public.is_public_status(status) group by status)s),'[]'::jsonb),'categories',coalesce((select jsonb_agg(jsonb_build_object('key',s.category_id,'count',s.n)) from (select category_id,count(*) n from public.occurrences where a or public.is_public_status(status) group by category_id)s),'[]'::jsonb),'entries_pending',case when a then (select count(*) from public.entries where status='pending') else 0 end,'reports_pending',case when a then (select count(*) from public.reports where resolved_at is null) else 0 end) into result from public.occurrences where a or public.is_public_status(status); return result;
end$$;

-- Remove PostgreSQL's default PUBLIC execute from every function introduced here.
do $$declare f record; begin for f in select p.oid::regprocedure as signature,p.proname from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname=any(array['is_admin','is_public_status','can_read_occurrence','can_interact','can_read_entry','can_read_profile','can_read_media','is_unlinked_media','can_upload_path','new_profile','notify_followers','record_history','attach_media','create_occurrence','edit_occurrence','moderate_occurrence','confirm_occurrence','set_follow','post_entry','moderate_entry','report_content','resolve_report','update_profile','mark_notifications','save_category','dashboard_stats']) loop
 execute format('revoke all on function %s from public, anon, authenticated',f.signature);
 if f.proname=any(array['is_admin','is_public_status','can_read_occurrence','can_read_entry','can_read_profile','can_read_media','dashboard_stats']) then execute format('grant execute on function %s to anon, authenticated',f.signature);
 elsif f.proname=any(array['can_upload_path','is_unlinked_media','create_occurrence','edit_occurrence','moderate_occurrence','confirm_occurrence','set_follow','post_entry','moderate_entry','report_content','resolve_report','update_profile','mark_notifications','save_category']) then execute format('grant execute on function %s to authenticated',f.signature); end if;
 end loop; end$$;
commit;
