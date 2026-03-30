-- Bảng này dùm để check dữ liệu xem đang cần xem lỗi ở đâu
-- Các lỗi thường check: dữ liệu có null hay không, dữ liệu có trùng khớp với các bảng, thời gian nó đúng với dữ liệu gốc
-- kiểm tra thêm primary và foreing key xem nó có thể cập nhập bản hay không để hỗ trợ
--USE DATAWAREHOUSE
--GO
--SELECT CST_ID ,COUNT(*) AS COUNT_DUPLICATE FROM BRONZE.CRM_CUST_INFO
--	GROUP BY CST_ID
--		HAVING COUNT(*) >1 OR CST_ID IS NULL -- Điều kiện để check
--- Cập nhập dữ liệu vào hệ thống silver
TRUNCATE TABLE silver.crm_cust_info;
INSERT INTO silver.crm_cust_info(
			cst_id, 
			cst_key, 
			cst_firstname, 
			cst_lastname, 
			cst_marital_status, 
			cst_gndr,
			cst_create_date)		
-- đếm tổng cust_id để xác định trùng lập id không vì mỗi id là duy nhất nên phải kiểm để tránh duplicate gây nhiễu dữ liệu
-- ta phải dùng having như điều kiện sau khi lập bảng mới
SELECT  cst_id, 
		cst_key, 
		TRIM(CST_FIRSTNAME) AS cst_firstname,
		TRIM(CST_LASTNAME) AS cst_lastname ,
		CASE WHEN UPPER(TRIM(CST_MARITAL_STATUS)) = 'S' THEN 'SINGLE'
				WHEN UPPER(TRIM(CST_MARITAL_STATUS)) = 'M' THEN 'MARRIED'
			ELSE 'N/A'
			END as cst_marital_status ,
			CASE WHEN UPPER(TRIM(CST_GNDR)) = 'F' THEN 'FEMALE' -- CHUYỂN DỮ LIỆU VIẾT HOA VÀ XÓA CÁC DẤU CÁCH TRƯỚC VÀ SAU
				 WHEN UPPER((CST_GNDR)) = 'M' THEN 'MALE' -- CHUYỂN DỮ LIỆU VIẾT HOA VÀ XÓA CÁC DẤU CÁCH TRƯỚC VÀ SAU
				 ELSE 'N/A'
            END as cst_gndr,
			cst_create_date
		
FROM
	(SELECT* ,ROW_NUMBER() 
	OVER (PARTITION BY CST_ID ORDER BY CST_CREATE_DATE DESC  ) 
	AS RANKING	
	-- ĐÂY ĐƯỢC GỌI LÀ SUBQUERY TRUY VẤN LỒNG NHIỀU LỚP, CÂU LỆNH LẤY MỘT DỮ LIỆU MỚI ĐÃ ĐƯỢC SỬ LÝ 
	-- NÓ CHO THÊM MỘT RANKING MỚI ĐỂ TRUY VẤN KHÔNG BỊ LẪN VÀO DỮ LIỆU GÓC NHƯ Ở DƯỚI
		FROM BRONZE.CRM_CUST_INFO
			WHERE CST_ID IS NOT NULL)T	
WHERE RANKING = 1	-- LÝ DO ĐỂ ĐIỀU KIỆN 1 LÀ CHỌN DỮ LIỆU ĐƯỢC PHÂN LOẠI 1 ĐỂ CẬP NHẬP
						-- NHƯNG KHÔNG THAY ĐỔI DỮ LIỆU GÓC

	