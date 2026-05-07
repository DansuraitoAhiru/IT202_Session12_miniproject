create database Layer; 
use Layer;

create table Users(
	user_id INT PRIMARY KEY AUTO_INCREMENT,
	username VARCHAR(50) UNIQUE NOT NULL,
	password VARCHAR(255) NOT NULL,
	email VARCHAR(100) UNIQUE NOT NULL,
	created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

create table Posts (
	post_id INT PRIMARY KEY AUTO_INCREMENT,
	user_id INT,
    FOREIGN KEY(user_id) REFERENCES Users(user_id),
	content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

create table Comments (
	comment_id INT PRIMARY KEY AUTO_INCREMENT,
	post_id INT,
    FOREIGN KEY(post_id) REFERENCES Posts(post_id),
	user_id INT,
    FOREIGN KEY(user_id) REFERENCES Users(user_id),
	content TEXT NOT NULL,
	created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

create table Friends (
    user_id INT,
    FOREIGN KEY(user_id) REFERENCES Users(user_id),
	friend_id INT,
    FOREIGN KEY(friend_id) REFERENCES Users(user_id),
    status VARCHAR(20) CHECK (status IN ('pending','accepted')),
	PRIMARY KEY (user_id, friend_id),
    CHECK (user_id != friend_id)
);

create table Likes (
	user_id INT,
    FOREIGN KEY(user_id) REFERENCES Users(user_id),
	post_id INT,
    FOREIGN KEY(post_id) REFERENCES Posts(post_id),
	PRIMARY KEY (user_id, post_id)
);

INSERT INTO Users (username, password, email)
VALUES
	('Dansuraito Ahiru', 'UXtm6936', 'ahiru@gmail.com'),
	('Dick Grayson', 'rd123456', 'gray@gmail.com'),
	('Charlie Morningstar', 'char0383', 'charlie@gmail.com'),
	('David Nguyễn', 'dan456@@', 'david@gmail.com'),
	('Emma Rock', 'stoneandrock', 'emma@gmail.com'),
	('Mixi Đỗ', 'CamonanhDoMiXI', 'domixi@gmail.com'),
	('Caelus', 'calu9999', 'calu@gmail.com'),
	('Firefly', 'domlaso1', 'thieuthan@gmail.com'),
	('Silver Wolf', 'sandoi999', 'sandoi@gmail.com'),
	('jack98', '98989898', 'jack36@gmail.com');
    
INSERT INTO Posts (user_id, content)
VALUES
	(1, 'Hello world!'),
	(2, 'Con sói trong tôi'),
	(3, 'See u 2morrow'),
	(4, 'Hot take: Re: zero iz da bezt Isekai'),
	(5, 'Genki ii na! Araragi-kun'),
	(6, 'Aki Fes 28/6 xin hãy là ở royal'),
	(7, 'Of course, this will be a romantic story like none that has come before'),
	(8, 'Đây là Âm phủ re út cùng Goblin Hồng yapping 7 tiếng về tình iu'),
	(9, 'Kono dio da'),
	(10, 'Đi date là phải đi đêm');
    
INSERT INTO Comments (post_id, user_id, content) 
VALUES
	(1, 2, 'Nice!'),
	(1, 3, 'Ahayo, Gud to morning lew warudo'),
	(2, 1, 'Huh?'),
	(3, 4, 'See u tomore...TT'),
	(4, 5, 'Base!'),
	(5, 6, 'Nani ka ii koto de mo atta no kai?﻿'),
	(6, 7, 'Yeh'),
	(7, 8, 'Here we go again'),
	(8, 9, 'Great taste'),
	(9, 10, 'Da Warudo');
    
INSERT INTO Friends (user_id, friend_id, status) 
VALUES
	(1, 2, 'accepted'),
	(1, 3, 'pending'),
	(2, 3, 'accepted'),
	(2, 4, 'pending'),
	(3, 5, 'accepted'),
	(4, 6, 'accepted'),
	(5, 7, 'pending'),
	(6, 8, 'accepted'),
	(7, 9, 'pending'),
	(8, 10, 'pending'),
	(3, 6, 'accepted'),
    (3, 7, 'accepted'),
    (4, 7, 'accepted'),
    (5, 8, 'accepted'),
    (6, 9, 'pending'),
    (1, 4, 'accepted'),
    (1, 5, 'accepted'),
	(2, 5, 'accepted'),
    (2, 6, 'accepted');
    
INSERT INTO Likes (user_id, post_id)
VALUES
	(1, 2),
	(1, 3),
	(2, 1),
	(2, 3),
	(3, 1),
	(4, 5),
	(5, 6),
	(6, 7),
	(7, 4),
	(8, 9);

-- req 1
create view vw_UserInfo
as 
select user_id, username, email, created_at from Users;
select * from vw_UserInfo;

-- req 2
create view vw_PostStatistics
as
select p.post_id, p.content, u.username, count(distinct l.user_id) as total_likes, count(distinct c.comment_id) as total_comments
from Posts p
join Users u on u.user_id = p.user_id
left join Likes l on l.post_id = p.post_id
left join Comments c on c.post_id = p.post_id
group by p.post_id, p.content, p.user_id;
select * from vw_PostStatistics;

-- req 3
delimiter //
create procedure addUser (
	in p_username VARCHAR(50),
	in p_password VARCHAR(255),
	in p_email VARCHAR(100)
)
begin
	if exists (
		select 1 from Users where email = p_email
	) then
		signal sqlstate '45000'
        set message_text = 'Email đã được sử dụng';
    else 
		insert into Users(username, password, email)
        values (p_username, p_password, p_email);
	end if;
end //
delimiter ;

call addUser('Ahiru', 'siuCapDEPZ@I', 'ahiru@gmail.com');
call addUser('Ahiru', 'siuCapDEPZ@I', 'vit@gmail.com');
select * from Users;

-- req 4
delimiter //
create procedure createPost (
	in p_user_id INT,
	in P_content TEXT,
    out p_post_id INT
)
begin 
	insert into Posts(user_id, content)
    values (p_user_id, p_content);
    set p_post_id = last_insert_id();
end //
delimiter ;

call createPost('6', 'Na ná nà na, cảm ơn chúa tể Voldemort', @new_post_id);
select * from Posts;

-- req 5
delimiter //
create procedure getListFriends (
	in p_user_id int, 
    in p_limit int, 
    in p_offset int
)
begin
	select u.user_id, u.username, u.email from Users u
    join Friends f on
		(f.user_id = p_user_id and f.friend_id = u.user_id)
        or
        (f.friend_id = p_user_id and f.user_id = u.user_id)
	where f.status = 'accepted'
    order by u.user_id
    limit p_limit offset p_offset;
end //
delimiter ;

call getListFriends (2, 4, 1);

-- req 6
create index idx_post_created_at on Posts(created_at);

-- req 7
alter table Posts
add constraint FOREIGN KEY(user_id) REFERENCES Users(user_id) ON DELETE CASCADE;

alter table Comments
add constraint FOREIGN KEY(post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
add constraint FOREIGN KEY(user_id) REFERENCES Users(user_id) ON DELETE CASCADE;

alter table Friends
add constraint FOREIGN KEY(user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
add constraint FOREIGN KEY(friend_id) REFERENCES Users(user_id) ON DELETE CASCADE;

alter table Likes
add constraint FOREIGN KEY(post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
add constraint FOREIGN KEY(user_id) REFERENCES Users(user_id) ON DELETE CASCADE;