-- Optional: use only on an isolated academic demo project. Create an admin first.
-- Clearly fictitious occurrences, no actual incidents.
insert into public.occurrences(id,user_id,category_id,title,description,address,latitude,longitude,status)
select v.id::uuid,a.user_id,v.category,v.title,v.description,v.address,v.lat,v.lng,v.status::public.occurrence_status
from (select user_id from public.admin_users limit 1)a cross join (values
('00000000-0000-4000-8000-000000000001','flood','[DEMO] Acúmulo de água na via','Ocorrência fictícia utilizada exclusivamente para demonstrar a plataforma acadêmica.','Nazaré, Belém (local ilustrativo)',-1.450,-48.483,'published'),
('00000000-0000-4000-8000-000000000002','infra','[DEMO] Buraco na pavimentação','Exemplo fictício de problema de infraestrutura. Não representa um alerta real.','Batista Campos, Belém (local ilustrativo)',-1.459,-48.487,'tracking'),
('00000000-0000-4000-8000-000000000003','light','[DEMO] Iluminação pública reparada','Simulação de uma ocorrência encerrada para fins de apresentação.','São Brás, Belém (local ilustrativo)',-1.451,-48.473,'resolved')
)v(id,category,title,description,address,lat,lng,status) on conflict do nothing;
