create table post (
                      post_id serial primary key,
                      user_id int not null,
                      content text,
                      tags text[],
                      created_at timestamp default current_timestamp,
                      is_public boolean default true
);

create table post_like (
                           user_id int not null,
                           post_id int not null,
                           liked_at timestamp default current_timestamp,
                           primary key (user_id, post_id)
);

EXPLAIN ANALYSE
select *
from post
where is_public = true and lower(content) like '%du lịch%';

analyze post;

create extension if not exists pg_trgm;

create index idx_post_public_lower_content on post
using gin (lower(content) gin_trgm_ops)
where is_public = true;

insert into post(user_id, content, tags, is_public)
select
    floor(random() * 1000 + 1)::int,
    case
        when i % 100 = 0 then 'Bài viết chia sẻ kinh nghiệm du lịch Đà Nẵng'
        else 'Nội dung bài viết thông thường số ' || i
        end,
    array['test', 'demo'],
    true
from generate_series(1, 20000) as i;

-- có thể thấy, hiệu suất tăng lên đáng kể sau khi dùng index khi thời gian thực hiện nhanh hon, số hàng bỏ qua là không có,...


create index idx_post_tags on post
USING gin (tags);

explain analyze
select * from post where tags @> ARRAY['travel'];

analyze post;

-- kết quả chạy nhanh hơn tương đối, gin index chạy nhanh hơn 2ms so với seq scan