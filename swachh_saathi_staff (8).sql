-- Swachh Saathi: link staff logins to their roles.
-- Run this AFTER creating these users in Supabase -> Authentication -> Users -> Add user
-- (tick "Auto Confirm User"):
--   c-07@swachhsaathi.app  password clean07
--   s-01@swachhsaathi.app  password super01
--   a-01@swachhsaathi.app  password admin01

insert into profiles (user_id, staff_id, name, role) select id, 'C-07', 'Ramesh Pawar', 'Cleaner'    from auth.users where email = 'c-07@swachhsaathi.app' on conflict (user_id) do nothing;
insert into profiles (user_id, staff_id, name, role) select id, 'S-01', 'S. Jadhav',    'Supervisor' from auth.users where email = 's-01@swachhsaathi.app' on conflict (user_id) do nothing;
insert into profiles (user_id, staff_id, name, role) select id, 'A-01', 'Ward officer', 'Admin'      from auth.users where email = 'a-01@swachhsaathi.app' on conflict (user_id) do nothing;

-- Check: you should see 3 rows
select staff_id, name, role from profiles;
