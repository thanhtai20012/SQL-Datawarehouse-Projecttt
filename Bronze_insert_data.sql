-- Data CRM
-- Việc sử dụng khung mẫu dươi đây có thể thay đổi dữ liệu csv trong file cần lấy và nó có thể cập nhập theo năm tháng
-- Ta phải đẩy vào trong bronze để có thể tiếp tục lấy thêm các dữ liệu mới cần sửa chữa
-- Thay vì sử dụng IF OBJECT_ID(...) IS NOT NULL DROP PROCEDURE ... để kiểm tra cập nhập dữ liệu 
-- Ta thay thế chúng bằng EXEC bronze.load_bronze; giống như tạp một câu lệnh mới theo điều kiện
-- chỉ cần gọi nó là sẽ ra kết quả mà không cần viết code lại nữa, phu hợp làm cập nhập dữ liệu
-- Lưu ý: việc viết code thì mình có thể hiểu nhưng đôi khi mình lại không nhớ cập nhập khi nào
-- ta phải thêm lưu ý trong đó:
-- Hãy sử dụng:
--EXEC bronze.load_bronze

Create or alter Procedure bronze.load_bronze as
	Begin
		Declare @start_time Datetime, @end_time Datetime
	begin try 
		print '==================================='
		print 'Load Bronze Layer'
		print '==================================='

		print '=========================='
		print 'Load bronze.crm_cust_info '
		print '=========================='
	print '>>Truncate bronze.crm_cust_info '
			Set @start_time = GETDATE()
truncate table bronze.crm_cust_info
	print 'Insert bronze.crm_cust_info'
Bulk insert bronze.crm_cust_info
	from "D:\SQL2025\Data WareHouse Projec\Data\CRM Data\cust_info.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
		Set @end_time = GETDATE()
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';
-------------------------------------------------
		print '=========================='
		print 'Load bronze.prod_info '
		print '=========================='
	print 'Truncate bronze.prod_info '
			SET @start_time = GETDATE();
Truncate table bronze.prod_info
	print 'Insert bronze.prod_info'
Bulk insert bronze.prod_info
	from "D:\SQL2025\Data WareHouse Projec\Data\CRM Data\prod_info.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';

------------------------------------------------
		print '============================'
		print 'Load bronze.crm_sales_details '
		print '============================'
		print 'Truncate bronze.crm_sales_details '
			SET @start_time = GETDATE();
Truncate table bronze.crm_sales_details
	print 'Insert bronze.crm_sales_details'
Bulk insert bronze.crm_sales_details
	from "D:\SQL2025\Data WareHouse Projec\Data\CRM Data\sales_details.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';

---------- ERP-----------------------------------
		print '=========================='
		print 'Load bronze.erp_cust_az12 '
		print '=========================='
	print 'Truncate bronze.erp_cust_az12 '
			SET @start_time = GETDATE();
Truncate table bronze.erp_cust_az12
	print 'Insert bronze.erp_cust_az12'
Bulk insert bronze.erp_cust_az12
from "D:\SQL2025\Data WareHouse Projec\Data\ERP Data\CUST_AZ12.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';

-------------------------------------------------
		print '=========================='
		print 'Load bronze.erp_loc_a101 '
		print '=========================='
	print 'Truncate bronze.erp_loc_a101 '
			SET @start_time = GETDATE();
Truncate table bronze.erp_loc_a101
	print 'Insert bronze.erp_loc_a101'
Bulk insert bronze.erp_loc_a101
	from "D:\SQL2025\Data WareHouse Projec\Data\ERP Data\LOC_A101.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';

-----
		print '=========================='
		print 'bronze.erp_px_cat_g1v2 '
		print '=========================='
	print 'Truncate bronze.erp_px_cat_g1v2 '
			SET @start_time = GETDATE();
Truncate table bronze.erp_px_cat_g1v2
	print 'Insert bronze.erp_px_cat_g1v2'
Bulk insert bronze.erp_px_cat_g1v2
	from "D:\SQL2025\Data WareHouse Projec\Data\ERP Data\PX_CAT_G1V2.csv"
with (
		firstrow = 2,
		fieldterminator = ',',
		tablock
		)
			print '>>Load Duration: ' + Cast( datediff(second,@start_time,@end_time) as Nvarchar) + ' second';

End try
	BEGIN CATCH
		PRINT '=========================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
		PRINT '=========================================='
	END CATCH
END