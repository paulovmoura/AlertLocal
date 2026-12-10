-- Read-only inspection. Run in Supabase SQL Editor after 001_schema.sql.
select schemaname,tablename,rowsecurity from pg_tables where schemaname='public' and tablename in ('profiles','admin_users','categories','occurrences','entries','occurrence_media','confirmations','follows','status_history','notifications','reports') order by tablename;
select schemaname,tablename,policyname,cmd,roles from pg_policies where (schemaname='public' and tablename in ('profiles','admin_users','categories','occurrences','entries','occurrence_media','confirmations','follows','status_history','notifications','reports')) or (schemaname='storage' and policyname like 'alertalocal_%') order by schemaname,tablename,policyname;
select id,public,file_size_limit,allowed_mime_types from storage.buckets where id='evidence';
select count(*) as categories from public.categories;
select count(*) as administrators from public.admin_users;
select grantee,table_name,privilege_type from information_schema.role_table_grants where table_schema='public' and grantee in ('anon','authenticated') and table_name in ('admin_users','profiles','occurrences','entries','occurrence_media','confirmations','follows','status_history','notifications','reports') order by table_name,grantee,privilege_type;
