-- Building A silverR LAYER từ dữ liệu silver, đây được xem là bước T: Transfrom (ETL) cho tệp dữ liệu
-- ta tạo dữ liệu y như silverr nhưng đổi mục tệp là silver
-- Tạo bảng Hệ thống dữ liệu Raw của CRM 
if OBJECT_ID(' silver.crm_cust_info','U') is not null
    drop table  silver.crm_cust_info;
    
create table silver.crm_cust_info(
            cst_id INT,	
            cst_key Nvarchar(50),
            cst_firstname Nvarchar(50),
            cst_lastname Nvarchar(50),
            cst_marital_status Nvarchar(50),
            cst_gndr Nvarchar(50),
            cst_create_date DATE,
            dwh_create_date    DATETIME2 DEFAULT GETDATE()
            )
if OBJECT_ID('silver.prod_info','U') is not null
    drop table silver.prod_info;
create table silver.prod_info(
                prd_id INT,
                cat_id NVARCHAR(50),
                prd_key Nvarchar(50),
                prd_nm Nvarchar(50),
                prd_cost INT,
                prd_line Nvarchar(50) ,
                prd_start_dt DATETIME,
                prd_end_dt DATETIme,
                dwh_create_date    DATETIME2 DEFAULT GETDATE()
                )
if OBJECT_ID(' silver.crm_sales_details','U') is not null
    drop table  silver.crm_sales_details;
    Go
CREATE TABLE silver.crm_sales_details (
                sls_ord_num  NVARCHAR(50),
                sls_prd_key  NVARCHAR(50),
                sls_cust_id  INT,
                sls_order_dt DATE,
                sls_ship_dt  DATE,
                sls_due_dt   DATE,
                sls_sales    INT,
                sls_quantity INT,
                sls_price    INT,
                dwh_create_date    DATETIME2 DEFAULT GETDATE()
            );
-- Khởi tạo dữ liệu ERP 
if OBJECT_ID(' silver.erp_loc_a101','U') is not null
    drop table  silver.erp_loc_a101;
CREATE TABLE silver.erp_loc_a101 (
                    cid    NVARCHAR(50),
                    cntry  NVARCHAR(50),
                    dwh_create_date    DATETIME2 DEFAULT GETDATE()
                );
if OBJECT_ID('silver.erp_cust_az12','U') is not null
    drop table  silver.erp_cust_az12;
CREATE TABLE silver.erp_cust_az12 (
      cid    NVARCHAR(50),
         bdate  DATE,
    gen    NVARCHAR(50)
,dwh_create_date    DATETIME2 DEFAULT GETDATE()
);

if OBJECT_ID('silver.erp_px_cat_g1v2','U') is not null
    drop table  silver.erp_px_cat_g1v2;
CREATE TABLE silver.erp_px_cat_g1v2 (
            id           NVARCHAR(50),
            cat          NVARCHAR(50),
            subcat       NVARCHAR(50),
            maintenance  NVARCHAR(50),
            dwh_create_date    DATETIME2 DEFAULT GETDATE()
        );