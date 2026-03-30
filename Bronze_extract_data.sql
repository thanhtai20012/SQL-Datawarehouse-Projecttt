-- Tạo Dữ liệu Máy chủ 
create database DataWarehouse
	use dataWarehouse
go
-- Tạo Schema Theo hệ thống ETL 
create schema bronze;
	go
create schema silver;
	go
create schema gold;
	go
-- Tạo bảng Hệ thống dữ liệu Raw của CRM 
create table bronze.crm_prd_info(
cst_id INT,	
cst_key Nvarchar(50),
cst_firstname Nvarchar(50),
cst_lastname Nvarchar(50),
cst_marital_status Nvarchar(50),
cst_gndr Nvarchar(50),
cst_create_date DATE

)