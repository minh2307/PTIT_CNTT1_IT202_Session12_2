create database if not exists social_network;
use social_network;

create table users (
  user_id int auto_increment primary key,
  username varchar(50) not null unique,
  password varchar(255) not null,
  email varchar(100) not null unique,
  is_active tinyint default 1,             
  created_at datetime default current_timestamp
);

insert into users (username, password, email) values
('an','123','an@gmail.com'),
('binh','123','binh@gmail.com'),
('chi','123','chi@gmail.com'),
('duong','123','duong@gmail.com');

select * from users;


create table posts (
  post_id int auto_increment primary key,
  user_id int,
  content text not null,
  created_at datetime default current_timestamp,
  foreign key (user_id) references users(user_id)
);

create table comments (
  comment_id int auto_increment primary key,
  post_id int,
  user_id int,
  content text not null,
  created_at datetime default current_timestamp,
  foreign key (post_id) references posts(post_id),
  foreign key (user_id) references users(user_id)
);

create table friends (
  user_id int,
  friend_id int,
  status varchar(20),
  foreign key (user_id) references users(user_id),
  foreign key (friend_id) references users(user_id)
);

create table likes (
  user_id int,
  post_id int,
  foreign key (user_id) references users(user_id),
  foreign key (post_id) references posts(post_id)
);

-- 2) view public users 

create view vw_public_users as
select user_id, username, created_at
from users;

select * from vw_public_users;
select user_id, username, created_at from users;


-- 3) index username 

create index idx_users_username on users(username);

select user_id, username, created_at
from users
where username = 'an';


-- 4) sp_create_post (bài 4)

delimiter $$

create procedure sp_create_post(in p_user_id int, in p_content text)
begin
  if exists (select 1 from users where user_id = p_user_id) then
    insert into posts(user_id, content) values (p_user_id, p_content);
  end if;
end $$

delimiter ;

call sp_create_post(1, 'post 1 cua an');
call sp_create_post(2, 'post 1 cua binh');

-- 5) view recent posts 7 ngày 

create view vw_recent_posts as
select post_id, user_id, content, created_at
from posts
where created_at >= date_sub(now(), interval 7 day);

select * from vw_recent_posts order by created_at desc;

-- 6) index posts 
create index idx_posts_user_id on posts(user_id);
create index idx_posts_user_created on posts(user_id, created_at);

select post_id, user_id, content, created_at
from posts
where user_id = 1
order by created_at desc;

-- 7) sp_count_posts 
delimiter $$

create procedure sp_count_posts(in p_user_id int, out p_total int)
begin
  select count(*) into p_total
  from posts
  where user_id = p_user_id;
end $$

delimiter ;

set @total = 0;
call sp_count_posts(1, @total);
select @total as total_posts_user_1;

-- 8) view with check option
create view vw_active_users as
select user_id, username, email, is_active, created_at
from users
where is_active = 1
with check option;

-- insert/update qua view
insert into vw_active_users(username, password, email, is_active)
values ('em','123','em@gmail.com',1);

-- dòng này sẽ bị từ chối (vì is_active = 0 không thỏa view)
insert into vw_active_users(username, password, email, is_active)
values ('fail_user','123','fail@gmail.com',0);

-- 9) sp_add_friend
delimiter $$

create procedure sp_add_friend(in p_user_id int, in p_friend_id int)
begin
  if p_user_id = p_friend_id then
    select 'khong duoc ket ban voi chinh minh' as message;
  else
    insert into friends(user_id, friend_id, status)
    values (p_user_id, p_friend_id, 'pending');
  end if;
end $$

delimiter ;

call sp_add_friend(1, 2);

-- 10) sp_suggest_friends
delimiter $$

create procedure sp_suggest_friends(in p_user_id int, inout p_limit int)
begin
  if p_limit is null or p_limit <= 0 then
    set p_limit = 5;
  end if;

  select user_id, username
  from users
  where user_id <> p_user_id
  limit p_limit;
end $$

delimiter ;

set @lim = 3;
call sp_suggest_friends(1, @lim);
