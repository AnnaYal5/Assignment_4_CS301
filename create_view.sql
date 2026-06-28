create or replace view view_club_schedule as
select 
    c.id as class_id,
    c.title as class_name,
    t.last_name as trainer_name,
    c.start_time
from classes c
left join trainers t on c.trainer_id = t.id;

create or replace procedure update_specialization(t_id int, new_spec varchar)
language plpgsql as $$
begin
    update trainers
    set specialization = new_spec
    where id = t_id;
end $$;
call update_specialization(1, 'super yoga');

create or replace function set_default_status()
returns trigger as $$
begin
    if new.status is null then
        new.status = 'confirmed';
    end if;
    return new;
end;
$$ language plpgsql;

create trigger trg_default_status
before insert on class_registrations
for each row execute function set_default_status();

insert into class_registrations (member_id, class_id, registration_time, status)
values (1, 1, now(), null);