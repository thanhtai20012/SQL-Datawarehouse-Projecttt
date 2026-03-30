-- Phần dữ liệu này được sử dụng dể cập nhập dữ liệu của dbo silver nó cho phép chuyển đổi dữ liệu đúng với dữ liệu cần nhập
-- ta phải clean dữ liệu từ bronze để có thể nhập nó vào silver, 
--EXEC silver.load_silver
CREATE  OR ALTER PROCEDURE silver.load_silver AS
BEGIN
     Declare @start_time Datetime,@end_time datetime, @batch_start_time datetime,@batch_end_time datetime
  Begin try
		Set @batch_start_time = getdate()
		print '==============================='
		print 'Loading Silver Layer'
		print '==============================='

		PRINT '------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------------------------';
  ------Loading silver.crm_cust_info
   SET @start_time = GETDATE();
		PRINT '>> Truncating Table: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info;
		PRINT '>> Inserting Data Into: silver.crm_cust_info';

Truncate table silver.crm_cust_info; -- Xóa đi dữ liệu cũ và thêm vào dữ liệu đã clean auto
INSERT INTO silver.crm_cust_info (
			cst_id, 
			cst_key, 
			cst_firstname, 
			cst_lastname, 
			cst_marital_status, 
			cst_gndr,
			cst_create_date
		)
		-- subquery đưa dữ liệu clean vào 
SELECT
			cst_id,
			cst_key,
			TRIM(cst_firstname) AS cst_firstname,-- TRIM(column) xóa đi các dấu các ở phía trước và sau dữ liệu
			TRIM(cst_lastname) AS cst_lastname,
			CASE -- hàm IF nâng cao có thể if liên tục sau một dòng mà không cần thêm điều kiện
				WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single' -- Upper(column) chuyển dữ liệu thành in Hoa để đạt đươc
				WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'-- điều kiện đã gán Kèm TRIM() tránh sai dữ liệu
				ELSE 'n/a'
			END AS cst_marital_status, -- End as để gán nó về đúng column cần làm
			CASE 
				WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
				WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
				ELSE 'n/a'
			END AS cst_gndr, 
			cst_create_date
		FROM -- Subquery Tạo một bảng dữ liệu truy vấn mới mà ở đó ta chỉ lấy điều kiện đã lọc ra 
		(
			SELECT
				*, -- ROW_number dùng để tạo số ranking của cột dữ liệu cần xếp hạng 
				ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
			FROM bronze.crm_cust_info
			WHERE cst_id IS NOT NULL
		) t -- 't' dùng để nhận diện subquey
 		WHERE flag_last = 1; -- điều kiện cần lấy trong bảng mới 
	------------import prd_info
	 SET @start_time = GETDATE();
	Truncate table silver.prd_info
	INSERT INTO silver.prod_info(
			prd_id,
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
	Select prd_id,		
			replace(SUBSTRING(prd_key,1,5),'-','_')as cat_id,
			SUBSTRING(prd_key,7,len(prd_key)) as prd_key ,
			prd_nm,
			isnull(prd_cost,0) as prd_cost,
			Case when Upper(Trim(prd_line)) ='M' Then 'Mountain'
				 when Upper(Trim(prd_line)) ='R' Then 'Road'
				 when Upper(Trim(prd_line)) ='S' Then 'Other Sales '
				 when Upper(Trim(prd_line)) ='T' Then 'Touring'
				 else 'N/A'
			End as prd_line
			,cast(prd_start_dt as DATE ) as prd_start_dt ,
			CAST(DATEADD(DAY, -1, 
						  LEAD(prd_start_dt) OVER (
							  PARTITION BY prd_key 
						 ORDER BY prd_start_dt  )
				)as date) as prd_end_dt
			-- câu lệnh miêu tả rằng điểm end time là Next startdr time -1
from bronze.prod_info
---------------- import silver sales_details
 SET @start_time = GETDATE();
Truncate table silver.crm_sales_details
insert into silver.crm_sales_details(
                sls_ord_num  ,
                sls_prd_key  ,
                sls_cust_id  ,
                sls_order_dt ,
                sls_ship_dt  ,
                sls_due_dt   ,
                sls_sales    ,
                sls_quantity ,
                sls_price    
            )
select sls_ord_num,
		sls_prd_key,
		sls_cust_id,
	Case When sls_order_dt = 0 Or LEN(sls_order_dt) != 8 Then Null
		Else CAST (CAST(sls_order_dt as varchar) as DATE)
		End as sls_order_dt
	-- Dòng lệnh miêu tả chuyển đổi kiểu dữ liệu sang varchar -> DATE nếu như column là null hoặc
	-- Dữ liệu khác sẽ đẩy nó về Null
   ,Case When sls_ship_dt = 0 Or LEN(sls_ship_dt) != 8 Then Null
		Else CAST (CAST(sls_ship_dt as varchar) as DATE)
		End as sls_ship_dt,
	-- Dòng lệnh miêu tả chuyển đổi kiểu dữ liệu sang varchar -> DATE nếu như column là null hoặc
	-- Dữ liệu khác sẽ đẩy nó về Null
	-->> Điểm chung do dữ liệu đang là dạng INT nên phải đổi lại và check từng dữ liệu
	Case When sls_due_dt = 0 Or LEN(sls_due_dt) != 8 Then Null
		Else CAST (CAST(sls_due_dt as varchar) as DATE)
	End as sls_due_dt,
		-- Dòng lệnh miêu tả chuyển đổi kiểu dữ liệu sang varchar -> DATE nếu như column là null hoặc
	-- Dữ liệu khác sẽ đẩy nó về Null
	-->> Điểm chung do dữ liệu đang là dạng INT nên phải đổi lại và check từng dữ liệu
	Case when sls_sales is null or sls_sales <=0 or 
			sls_sales != sls_quantity*ABS(sls_price)
		Then sls_quantity * ABS(sls_price)
		else sls_sales
		End as sls_sales,
	-- Chuyển dữ liệu sales = quantity * ABS_price (ABS là giá trị tuyệt đối)
	Case when sls_price is null or sls_price <= 0
		Then sls_sales/nullif(sls_quantity,0)
		else sls_price
		end as sls_price,
	-- Chuyển dữ liệu price nếu như null hoặc <0 thì sales/ nullif_quantity (nullif là nếu null thì chuyển về 0)
		sls_quantity
from bronze.crm_sales_details
 -->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
 -- Import ERP_cust_az12
  SET @start_time = GETDATE();
 INSERT INTO silver.erp_cust_az12(CID,BDATE,GEN
		)
SELECT 
CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID,4,LEN(CID))
	ELSE CID
			END AS CID,
CASE WHEN BDATE > GETDATE() THEN CAST (GETDATE() AS DATE)
	ELSE BDATE
			END AS BDATE,
CASE WHEN UPPER(TRIM(GEN)) IN ('F','FEMALE') THEN 'Female'
	 WHEN UPPER(TRIM(GEN)) IN ('M','MALE') THEN 'Male'
	  ELSE 'N/A'
			END AS GEN
FROM BRONZE.ERP_CUST_AZ12
-->>>>>>>>>>>>>>>>>>>>>>>>>
--- Import ERP_loc_a101
 SET @start_time = GETDATE();
insert into silver.erp_loc_a101(cid, cntry
)
select replace(cid,'-','') as cid,
		Case when TRIM(cntry) = 'DE' then 'Germany'
			 when trim(cntry) in ('Us','Usa') then 'United State'
			 when trim(cntry) is null or cntry = '' then 'n/a'
			 else trim(cntry)
			 end as cntry
 from bronze.erp_loc_a101
 ----->>>>>>>>>>>>>>>>>>>>>>>>>>
 -- Import ERp_px_cat
  SET @start_time = GETDATE();
 insert into silver.erp_px_cat_g1v2(id,cat,subcat,maintenance)
  select id,cat,subcat,maintenance
  from bronze.erp_px_cat_g1v2
  end try
  BEGIN CATCH
		PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
		PRINT '=========================================='
	END CATCH
 END  