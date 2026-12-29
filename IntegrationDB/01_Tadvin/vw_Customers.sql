-- ============================================================
-- IntegrationDB :: Tadvin.vw_Customers
-- منبع: TFMIS.dbo.SaleCustomer
-- ستون‌های قدیمی ویو در DB حفظ شده‌اند:
--   CustomerId, CustomerName, CustomerDescription, IsActive
-- ستون‌های مصرف‌شده در افست Section=2 (همان ستون‌های موجود ویو):
--   CustomerId   : کلید مشتری (SaleHeder.Customer / SaleDetail.Customer)
--   CustomerName : Fdesc مشتری (CustomerName در گریدها و برگه کار)
-- ============================================================
CREATE OR ALTER VIEW [Tadvin].[vw_Customers]
AS
SELECT
    CAST(c.IdCustomer AS INT) AS CustomerId,                  -- کد مشتری (نام قدیمی)
    CAST(c.Fdesc AS NVARCHAR(500)) AS CustomerName, -- نام مشتری
    CAST(c.Ldesc AS NVARCHAR(500)) AS CustomerDescription, -- توضیحات
    CAST(ISNULL(c.Active, 0) AS BIT) AS IsActive              -- فعال است یا نه
FROM TFMIS.dbo.SaleCustomer AS c;
GO
