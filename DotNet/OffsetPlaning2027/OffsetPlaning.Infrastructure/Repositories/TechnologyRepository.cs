using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Technology;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class TechnologyRepository : ITechnologyRepository
    {
        private readonly DapperContext _dapperContext;

        public TechnologyRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        public async Task<OrderTechnologyDto?> GetOrderTechnology(int saleYear, int section, int docNumber)
        {
            using var connection = _dapperContext.CreateConnection();
            var docNoN = docNumber.ToString();

            var order = await connection.QueryFirstOrDefaultAsync<OrderTechnologyDto>(@"
SELECT TOP (1)
    CAST(h.OrderYear AS INT) AS SaleYear,
    CAST(h.SectionId AS INT) AS Section,
    CAST(h.OrderNo AS INT) AS DocNumber,
    CAST(h.DocumentDate AS NVARCHAR(10)) AS DocDate,
    CAST(c.CustomerName AS NVARCHAR(500)) AS CustomerName
FROM IntegrationDB.Integration.vw_ERP_Orders AS h
LEFT JOIN IntegrationDB.Integration.vw_ERP_Customers AS c ON c.CustomerId = h.CustomerId
WHERE h.DocumentType = 62
  AND h.Store IN (6, 7)
  AND h.OrderYear = @SaleYear
  AND h.SectionId = @Section
  AND h.OrderNo = @DocNumber;",
                new { SaleYear = saleYear, Section = section, DocNumber = docNumber });

            if (order == null) return null;

            var items = (await connection.QueryAsync<OrderTechnologyItemDto>(@"
SELECT
    CAST(m.ItemProd AS NVARCHAR(50)) AS ItemProd,
    CAST(ISNULL(p.ProductName, N'') AS NVARCHAR(200)) AS ProductName,
    CAST(MAX(m.Version) AS INT) AS Version
FROM dbo.PlanMTOrder AS m
OUTER APPLY (
    SELECT TOP (1) p2.ProductName
    FROM IntegrationDB.Integration.vw_ERP_Products AS p2
    WHERE LTRIM(RTRIM(p2.ProductId)) = LTRIM(RTRIM(m.ItemProd))
) AS p
WHERE m.PlanYear = @SaleYear
  AND m.Section = @Section
  AND m.OrderNo = @DocNoN
GROUP BY m.ItemProd, p.ProductName
ORDER BY m.ItemProd;",
                new { SaleYear = saleYear, Section = section, DocNoN = docNoN })).ToList();

            foreach (var item in items)
            {
                item.Versions = (await connection.QueryAsync<int>(@"
SELECT DISTINCT CAST(Version AS INT)
FROM dbo.PlanMTItem
WHERE LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd))
  AND Section = @Section
ORDER BY 1;",
                    new { item.ItemProd, section })).ToList();

                if (item.Version == 0 && item.Versions.Count > 0)
                    item.Version = item.Versions[^1];

                item.Rows = await GetItemRowsInternal(connection, item.ItemProd, item.Version, section);
            }

            order.Items = items;
            order.Processes = (await connection.QueryAsync<TechnologyProcessOptionDto>(@"
SELECT
    CAST(p.ProductProcessId AS INT) AS ProductProcessId,
    CAST(p.ProductProcessName AS NVARCHAR(200)) AS ProcessName,
    CAST(ps.ProductStepId AS INT) AS ProductStepId,
    CAST(ps.ProductStepName AS NVARCHAR(200)) AS StepName
FROM dbo.PlanMTProcessSetting AS s
INNER JOIN dbo.PlanProductionProcess AS p ON p.ProductProcessId = s.ProductProcessId
INNER JOIN dbo.PlanProductionStep AS ps ON ps.ProductStepId = p.ProductStepId
WHERE s.Section = @Section
  AND s.Active = 1
ORDER BY s.Priority, p.ProductProcessId;",
                new { section })).ToList();

            order.ProcessMachines = (await connection.QueryAsync<TechnologyProcessMachineOptionDto>(@"
SELECT
    CAST(ppm.ProductProcessId AS INT) AS ProductProcessId,
    CAST(ppm.MachineId AS NVARCHAR(100)) AS MachineId,
    CAST(ISNULL(m.MachineName, ppm.MachineId) AS NVARCHAR(200)) AS MachineName
FROM dbo.PlanProductionMachineProcess AS ppm
INNER JOIN dbo.PlanMTProcessSetting AS s ON s.Section = @Section AND s.ProductProcessId = ppm.ProductProcessId
LEFT JOIN dbo.PlanProductionMachine AS m ON LTRIM(RTRIM(m.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
ORDER BY ppm.ProductProcessId, ISNULL(ppm.Priority, 2147483647), ppm.MachineId;",
                new { section })).ToList();

            order.Machines = (await connection.QueryAsync<TechnologyMachineOptionDto>(@"
SELECT CAST(MachineId AS NVARCHAR(100)) AS MachineId, CAST(MachineName AS NVARCHAR(200)) AS MachineName
FROM dbo.PlanProductionMachine
ORDER BY MachineName, MachineId;")).ToList();

            return order;
        }

        public async Task<List<OrderTechnologyRowDto>> GetItemRows(string itemProd, int version, int section)
        {
            using var connection = _dapperContext.CreateConnection();
            return await GetItemRowsInternal(connection, itemProd, version, section);
        }

        private static async Task<List<OrderTechnologyRowDto>> GetItemRowsInternal(IDbConnection connection, string itemProd, int version, int section)
        {
            return (await connection.QueryAsync<OrderTechnologyRowDto>(@"
SELECT
    CAST(i.Priority AS INT) AS Priority,
    CAST(i.ProductProcessId AS INT) AS ProductProcessId,
    CAST(pp.ProductProcessName AS NVARCHAR(200)) AS ProcessName,
    CAST(ps.ProductStepId AS INT) AS ProductStepId,
    CAST(ps.ProductStepName AS NVARCHAR(200)) AS StepName,
    CAST(i.MachineId AS NVARCHAR(100)) AS MachineId,
    CAST(i.NextProductProcessId AS INT) AS NextProductProcessId
FROM dbo.PlanMTItem AS i
LEFT JOIN dbo.PlanProductionProcess AS pp ON pp.ProductProcessId = i.ProductProcessId
LEFT JOIN dbo.PlanProductionStep AS ps ON ps.ProductStepId = pp.ProductStepId
WHERE LTRIM(RTRIM(i.ItemProd)) = LTRIM(RTRIM(@ItemProd))
  AND i.Version = @Version
  AND i.Section = @Section
ORDER BY i.Priority, i.ProductProcessId, i.MachineId;",
                new { ItemProd = itemProd, Version = version, Section = section })).ToList();
        }

        public async Task<int> SaveItemTechnology(int saleYear, int section, int docNumber, string itemProd, IReadOnlyList<OrderTechnologyRowDto> rows)
        {
            if (rows.Count == 0)
                throw new InvalidOperationException("حداقل یک ردیف برای تکنولوژی ساخت لازم است.");

            var duplicate = rows
                .GroupBy(r => r.ProductProcessId + "|" + r.MachineId.Trim(), StringComparer.OrdinalIgnoreCase)
                .FirstOrDefault(g => g.Count() > 1);
            if (duplicate != null)
                throw new InvalidOperationException("یک فرآیند با یک دستگاه نمی‌تواند دو بار در تکنولوژی ساخت تکرار شود.");

            var docNoN = docNumber.ToString();
            using var connection = _dapperContext.CreateConnection();
            connection.Open();
            using var tran = connection.BeginTransaction();
            try
            {
                var orderItemExists = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(*) FROM dbo.PlanMTOrder
WHERE PlanYear = @SaleYear AND Section = @Section AND OrderNo = @DocNoN AND LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd));",
                    new { SaleYear = saleYear, Section = section, DocNoN = docNoN, ItemProd = itemProd }, tran);
                if (orderItemExists == 0)
                    throw new InvalidOperationException("این کالا در تکنولوژی ساخت سفارش ثبت نشده است.");

                var nextVersion = await connection.ExecuteScalarAsync<int>(@"
SELECT ISNULL(MAX(Version), 0) + 1
FROM dbo.PlanMTItem
WHERE LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd)) AND Section = @Section;",
                    new { ItemProd = itemProd, Section = section }, tran);

                if (nextVersion > short.MaxValue)
                    throw new InvalidOperationException("تعداد ورژن‌های این کالا از حد مجاز بیشتر است.");

                for (var i = 0; i < rows.Count; i++)
                {
                    var nextProcessId = i < rows.Count - 1 ? rows[i + 1].ProductProcessId : 0;
                    await connection.ExecuteAsync(@"
INSERT INTO dbo.PlanMTItem
    (Priority, ItemProd, ProductProcessId, MachineId, NextProductProcessId, Version, Section)
VALUES
    (@Priority, @ItemProd, @ProductProcessId, @MachineId, @NextProductProcessId, @Version, @Section);",
                        new
                        {
                            Priority = i,
                            ItemProd = itemProd.Trim(),
                            rows[i].ProductProcessId,
                            MachineId = rows[i].MachineId.Trim(),
                            NextProductProcessId = nextProcessId,
                            Version = (short)nextVersion,
                            Section = (short)section
                        }, tran);
                }

                await connection.ExecuteAsync(@"
UPDATE dbo.PlanMTOrder
SET Version = @Version
WHERE PlanYear = @SaleYear AND Section = @Section AND OrderNo = @DocNoN
  AND LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd));",
                    new { Version = (short)nextVersion, SaleYear = saleYear, Section = section, DocNoN = docNoN, ItemProd = itemProd }, tran);

                tran.Commit();
                return nextVersion;
            }
            catch
            {
                tran.Rollback();
                throw;
            }
        }

        public async Task<bool> SetOrderItemVersion(int saleYear, int section, int docNumber, string itemProd, int version)
        {
            using var connection = _dapperContext.CreateConnection();
            var exists = await connection.ExecuteScalarAsync<int>(@"
SELECT COUNT(*) FROM dbo.PlanMTItem
WHERE LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd)) AND Version = @Version AND Section = @Section;",
                new { ItemProd = itemProd, Version = version, Section = section });
            if (exists == 0) return false;

            var affected = await connection.ExecuteAsync(@"
UPDATE dbo.PlanMTOrder
SET Version = @Version
WHERE PlanYear = @SaleYear AND Section = @Section AND OrderNo = @DocNoN
  AND LTRIM(RTRIM(ItemProd)) = LTRIM(RTRIM(@ItemProd));",
                new
                {
                    Version = (short)version,
                    SaleYear = saleYear,
                    Section = section,
                    DocNoN = docNumber.ToString(),
                    ItemProd = itemProd
                });
            return affected > 0;
        }
    }
}
