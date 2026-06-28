do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'fitness_admin') then
        create role fitness_admin login password 'admin12345Aa@';
    end if;
end
$$;

grant all privileges on database postgres to fitness_admin;

do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'fitness_manager') then
        create role fitness_manager login password 'manager12345Aa@';
    end if;
end
$$;

grant connect on database postgres to fitness_manager;
grant usage on schema public to fitness_manager;
grant select, insert, update on members, lockers, class_registrations to fitness_manager;

do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'fitness_trainer') then
        create role fitness_trainer login password 'trainer12345Aa@';
    end if;
end
$$;

grant connect on database postgres to fitness_trainer;
grant usage on schema public to fitness_trainer;
grant select on members, classes, class_registrations to fitness_trainer;

