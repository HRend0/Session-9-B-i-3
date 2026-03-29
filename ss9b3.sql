create schema ss9b3;
create table ss9b3.products (
product_id serial primary key,
category_id int,
name varchar(100),
price decimal(10,2),
stock_quantity int
);

insert into ss9b3.products (category_id, name, price, stock_quantity)
select 
(random() * 10)::int,
'Sản phẩm ' || i,
(random() * 1000)::decimal(10,2),
(random() * 100)::int
from generate_series(1, 10000) as i;

create index idx_products_category_cluster on ss9b3.products (category_id);
cluster ss9b3.products using idx_products_category_cluster;
create index idx_products_price on ss9b3.products (price);
explain analyze
select * from ss9b3.products 
where category_id = 5 
order by price;
-- Cách index hỗ trợ tối ưu:
/*
- clustered index (category_id): giúp sắp xếp vật lý các dòng dữ liệu trên ổ cứng. 
  khi truy vấn "where category_id = 5", máy tính sẽ tìm thấy tất cả các sản phẩm 
  của nhóm 5 nằm liên tiếp nhau trên đĩa, giúp giảm tối đa số lần đọc ổ cứng (i/o).

- non-clustered index (price): cung cấp một bảng tra cứu phụ đã được sắp xếp sẵn theo giá. 
  khi kết hợp với truy vấn trên, bộ tối ưu hóa (optimizer) có thể sử dụng chỉ mục này 
  để trả về kết quả theo đúng thứ tự "order by price" mà không cần thực hiện 
  thuật toán sắp xếp (sort) tốn kém trên toàn bộ tập dữ liệu sau khi lọc.

- sự phối hợp: máy tính dùng clustered index để nhanh chóng khoanh vùng nhóm sản phẩm, 
  sau đó dùng non-clustered index để lấy ra các bản ghi theo thứ tự giá yêu cầu, 
  giúp tốc độ truy vấn đạt mức tối ưu nhất.
*/