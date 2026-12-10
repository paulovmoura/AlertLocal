-- Run after creating and confirming the administrator's account normally.
-- Replace the email with the actual user (do not grant admin to all users).
insert into public.admin_users(user_id)
select id from auth.users where lower(email)=lower('admin@exemplo.com')
on conflict do nothing;
-- Verify (this SQL is for the dashboard operator, not the public client):
select u.email from public.admin_users a join auth.users u on u.id=a.user_id;
