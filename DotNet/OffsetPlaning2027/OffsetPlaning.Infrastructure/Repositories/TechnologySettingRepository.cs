using System.Data;
using Dapper;
using OffsetPlaning.Domain.Interfaces;
using OffsetPlaning.Dto.Technology;
using OffsetPlaning.Infrastructure.Persistence.Dapper;

namespace OffsetPlaning.Infrastructure.Repositories
{
    public class TechnologySettingRepository : ITechnologySettingRepository
    {
        private readonly DapperContext _dapperContext;

        public TechnologySettingRepository(DapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }

        private static readonly HashSet<string> AllowedFields = new(StringComparer.OrdinalIgnoreCase)
        {
            "Always", "ColorQty", "IdPrint", "DownColor", "LocalVarnished", "Uv", "UVPrint", "LocalUV",
            "Inlay", "Silver", "FittingBox", "Windowich", "JointTypeId", "OrderDot", "LengthSheet",
            "CountItem", "CountProduct"
        };

        private static readonly HashSet<string> AllowedOperators = new(StringComparer.OrdinalIgnoreCase)
        {
            "=", "<>", ">", ">=", "<", "<=", "hasValue", "isNull", "always"
        };

        public async Task<TechnologySettingsDto> GetSettings()
        {
            using var connection = _dapperContext.CreateConnection();
            using var multi = await connection.QueryMultipleAsync(@"
SELECT ProductStepId, ProductStepName, CAST(ISNULL(Active, 1) AS BIT) AS Active
FROM dbo.PlanProductionStep
WHERE Section = 2
ORDER BY ProductStepId;

SELECT p.ProductProcessId,
       CAST(p.ProductProcessName AS NVARCHAR(50)) AS ProductProcessName,
       p.ProductStepId,
       CAST(CASE WHEN ISNULL(s.Active, ISNULL(p.Active, 1)) = 1 THEN 1 ELSE 0 END AS BIT) AS Active,
       CAST(ISNULL(s.Priority, 1000) AS INT) AS Priority,
       CAST(ISNULL(s.UseAllMachines, 0) AS BIT) AS UseAllMachines,
       s.Notes
FROM dbo.PlanProductionProcess p
INNER JOIN dbo.PlanProductionStep ps ON ps.ProductStepId = p.ProductStepId AND ps.Section = 2
LEFT JOIN dbo.PlanMTProcessSetting s ON s.Section = 2 AND s.ProductProcessId = p.ProductProcessId
ORDER BY ISNULL(s.Priority, 1000), p.ProductProcessId;

SELECT ConditionId, ProductProcessId, GroupNo, OrderField, Operator, Value
FROM dbo.PlanMTProcessCondition
WHERE Section = 2
ORDER BY ProductProcessId, GroupNo, ConditionId;

SELECT ppm.ProductProcessId, ppm.MachineId, m.MachineName, ppm.Priority
FROM dbo.PlanProductionMachineProcess ppm
INNER JOIN dbo.PlanProductionProcess p ON p.ProductProcessId = ppm.ProductProcessId
INNER JOIN dbo.PlanProductionStep ps ON ps.ProductStepId = p.ProductStepId AND ps.Section = 2
LEFT JOIN dbo.PlanProductionMachine m ON LTRIM(RTRIM(m.MachineId)) = LTRIM(RTRIM(ppm.MachineId))
ORDER BY ppm.ProductProcessId, ISNULL(ppm.Priority, 2147483647), ppm.MachineId;

SELECT MachineId, MachineName
FROM dbo.PlanProductionMachine
ORDER BY MachineName, MachineId;");

            var result = new TechnologySettingsDto
            {
                Steps = (await multi.ReadAsync<TechnologyStepDto>()).ToList(),
                Processes = (await multi.ReadAsync<TechnologyProcessDto>()).ToList()
            };
            var conditions = (await multi.ReadAsync<TechnologyConditionDto>()).ToList();
            var machines = (await multi.ReadAsync<TechnologyProcessMachineDto>()).ToList();
            result.AvailableMachines = (await multi.ReadAsync<TechnologyMachineOptionDto>()).ToList();
            foreach (var process in result.Processes)
            {
                process.Conditions = conditions.Where(c => c.ProductProcessId == process.ProductProcessId).ToList();
                process.Machines = machines.Where(m => m.ProductProcessId == process.ProductProcessId).ToList();
            }
            return result;
        }

        public async Task SaveSettings(TechnologySettingsDto settings)
        {
            using var connection = _dapperContext.CreateConnection();
            connection.Open();
            using var tran = connection.BeginTransaction();
            try
            {
                var existingStepIds = (await connection.QueryAsync<int>(
                    "SELECT ProductStepId FROM dbo.PlanProductionStep WHERE Section = 2",
                    transaction: tran)).ToHashSet();

                var keptStepIds = settings.Steps.Where(s => s.ProductStepId > 0).Select(s => s.ProductStepId).ToHashSet();
                var deletedStepIds = existingStepIds.Where(id => !keptStepIds.Contains(id)).ToList();
                foreach (var stepId in deletedStepIds)
                {
                    var used = settings.Processes.Any(p => p.ProductStepId == stepId);
                    if (used)
                    {
                        var stepName = settings.Steps.FirstOrDefault(s => s.ProductStepId == stepId)?.ProductStepName
                                       ?? stepId.ToString();
                        var procName = settings.Processes.FirstOrDefault(p => p.ProductStepId == stepId)?.ProductProcessName ?? "";
                        throw new InvalidOperationException(
                            $"مرحلهٔ «{stepName}» به فرآیند «{procName}» اختصاص دارد؛ ابتدا فرآیند را به مرحلهٔ دیگری منتقل کنید.");
                    }
                }

                foreach (var step in settings.Steps)
                {
                    if (string.IsNullOrWhiteSpace(step.ProductStepName))
                        throw new InvalidOperationException("نام مرحله نمی‌تواند خالی باشد.");
                    if (step.ProductStepId <= 0)
                    {
                        var newId = await connection.ExecuteScalarAsync<int>(
                            "SELECT ISNULL(MAX(ProductStepId), 0) + 1 FROM dbo.PlanProductionStep WHERE Section = 2",
                            transaction: tran);
                        await connection.ExecuteAsync(
                            "INSERT INTO dbo.PlanProductionStep (ProductStepId, ProductStepName, Section, Active) VALUES (@Id, @Name, 2, @Active)",
                            new { Id = newId, Name = step.ProductStepName.Trim(), step.Active }, tran);
                        step.ProductStepId = newId;
                    }
                    else
                    {
                        await connection.ExecuteAsync(
                            "UPDATE dbo.PlanProductionStep SET ProductStepName = @Name, Active = @Active WHERE ProductStepId = @Id AND Section = 2",
                            new { Id = step.ProductStepId, Name = step.ProductStepName.Trim(), step.Active }, tran);
                    }
                }

                foreach (var stepId in deletedStepIds)
                {
                    await connection.ExecuteAsync(
                        "DELETE FROM dbo.PlanProductionStep WHERE ProductStepId = @Id AND Section = 2",
                        new { Id = stepId }, tran);
                }

                foreach (var process in settings.Processes)
                {
                    if (string.IsNullOrWhiteSpace(process.ProductProcessName))
                        throw new InvalidOperationException("نام فرآیند نمی‌تواند خالی باشد.");
                    await connection.ExecuteAsync(
                        @"UPDATE dbo.PlanProductionProcess
                          SET ProductProcessName = @Name, ProductStepId = @StepId, Active = @Active
                          WHERE ProductProcessId = @Id",
                        new
                        {
                            Id = process.ProductProcessId,
                            Name = process.ProductProcessName.Trim(),
                            StepId = process.ProductStepId,
                            Active = process.Active
                        }, tran);
                }

                await connection.ExecuteAsync("DELETE FROM dbo.PlanMTProcessCondition WHERE Section = 2", transaction: tran);
                await connection.ExecuteAsync("DELETE FROM dbo.PlanMTProcessSetting WHERE Section = 2", transaction: tran);

                foreach (var process in settings.Processes)
                {
                    await connection.ExecuteAsync(
                        @"INSERT INTO dbo.PlanMTProcessSetting
                            (Section, ProductProcessId, Priority, Active, UseAllMachines, Notes)
                          VALUES (2, @Id, @Priority, @Active, @UseAllMachines, @Notes)",
                        new
                        {
                            Id = process.ProductProcessId,
                            Priority = process.Priority,
                            Active = process.Active,
                            UseAllMachines = process.UseAllMachines,
                            Notes = string.IsNullOrWhiteSpace(process.Notes) ? null : process.Notes.Trim()
                        }, tran);

                    foreach (var condition in process.Conditions)
                    {
                        if (!AllowedFields.Contains(condition.OrderField))
                            throw new InvalidOperationException($"فیلد شرط «{condition.OrderField}» معتبر نیست.");
                        if (!AllowedOperators.Contains(condition.Operator))
                            throw new InvalidOperationException($"عملگر شرط «{condition.Operator}» معتبر نیست.");
                        await connection.ExecuteAsync(
                            @"INSERT INTO dbo.PlanMTProcessCondition
                                (Section, ProductProcessId, GroupNo, OrderField, Operator, Value)
                              VALUES (2, @ProcessId, @GroupNo, @OrderField, @Operator, @Value)",
                            new
                            {
                                ProcessId = process.ProductProcessId,
                                GroupNo = condition.GroupNo <= 0 ? 1 : condition.GroupNo,
                                condition.OrderField,
                                condition.Operator,
                                Value = string.IsNullOrWhiteSpace(condition.Value) ? null : condition.Value.Trim()
                            }, tran);
                    }

                    await connection.ExecuteAsync(
                        "DELETE FROM dbo.PlanProductionMachineProcess WHERE ProductProcessId = @Id",
                        new { Id = process.ProductProcessId }, tran);

                    foreach (var machine in process.Machines
                        .Where(m => !string.IsNullOrWhiteSpace(m.MachineId))
                        .GroupBy(m => m.MachineId.Trim())
                        .Select(g => g.OrderBy(m => m.Priority ?? int.MaxValue).First()))
                    {
                        await connection.ExecuteAsync(
                            @"INSERT INTO dbo.PlanProductionMachineProcess (MachineId, ProductProcessId, Priority)
                              VALUES (@MachineId, @ProcessId, @Priority)",
                            new
                            {
                                MachineId = machine.MachineId.Trim(),
                                ProcessId = process.ProductProcessId,
                                machine.Priority
                            }, tran);
                    }
                }

                tran.Commit();
            }
            catch
            {
                tran.Rollback();
                throw;
            }
        }
    }
}
