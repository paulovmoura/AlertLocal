-- Read-only; review orphans older than one day, then remove via Storage Dashboard/API.
-- Do NOT delete rows from storage.objects directly (the actual file can remain).
select s.name,s.created_at,s.metadata from storage.objects s
where s.bucket_id='evidence' and s.created_at<now()-interval '1 day'
  and not exists(select 1 from public.occurrence_media m where m.path=s.name)
order by s.created_at;
