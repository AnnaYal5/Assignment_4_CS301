create table members (
    id serial primary key,
    first_name varchar(50),
    last_name varchar(50),
    email varchar(100) unique,
    phone varchar(20),
    join_date date
);

create table lockers (
    id serial primary key,
    locker_number int unique,
    status varchar(20),
    member_id int unique references members
);

create table trainers (
    id serial primary key,
    first_name varchar(50),
    last_name varchar(50),
    specialization varchar(50)
);

create table classes (
    id serial primary key,
    title varchar(50),
    trainer_id int references trainers,
    start_time timestamp
);

create table class_registrations (
    id serial primary key,
    member_id int references members,
    class_id int references classes,
    registration_time timestamp,
    status varchar(20)
);