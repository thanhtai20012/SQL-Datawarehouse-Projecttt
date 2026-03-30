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
if OBJECT_ID(' bronze.crm_cust_info','U') is not null
    drop table  bronze.crm_cust_info;
    
create table bronze.crm_cust_info(
cst_id INT,	
cst_key Nvarchar(50),
cst_firstname Nvarchar(50),
cst_lastname Nvarchar(50),
cst_marital_status Nvarchar(50),
cst_gndr Nvarchar(50),
cst_create_date DATE
)
if OBJECT_ID('bronze.prod_info','U') is not null
    drop table bronze.prod_info;
create table bronze.prod_info(
prd_id INT,
prd_key Nvarchar(50),
prd_nm Nvarchar(50),
prd_cost INT,
prd_line Nvarchar(50) ,
prd_start_dt DATETIME,
prd_end_dt DATETIme
)
if OBJECT_ID(' bronze.crm_sales_details','U') is not null
    drop table  bronze.crm_sales_details;
CREATE TABLE bronze.crm_sales_details (
    sls_ord_num  NVARCHAR(50),
    sls_prd_key  NVARCHAR(50),
    sls_cust_id  INT,
    sls_order_dt INT,
    sls_ship_dt  INT,
    sls_due_dt   INT,
    sls_sales    INT,
    sls_quantity INT,
    sls_price    INT
);
-- Khởi tạo dữ liệu ERP 
if OBJECT_ID(' bronze.erp_loc_a101','U') is not null
    drop table  bronze.erp_loc_a101;
CREATE TABLE bronze.erp_loc_a101 (
    cid    NVARCHAR(50),
    cntry  NVARCHAR(50)
);
if OBJECT_ID('bronze.erp_cust_az12','U') is not null
    drop table  bronze.erp_cust_az12;
CREATE TABLE bronze.erp_cust_az12 (
    cid    NVARCHAR(50),
    bdate  DATE,
    gen    NVARCHAR(50)
);

if OBJECT_ID('bronze.erp_px_cat_g1v2','U') is not null
    drop table  bronze.erp_px_cat_g1v2;
CREATE TABLE bronze.erp_px_cat_g1v2 (
    id           NVARCHAR(50),
    cat          NVARCHAR(50),
    subcat       NVARCHAR(50),
    maintenance  NVARCHAR(50)
);