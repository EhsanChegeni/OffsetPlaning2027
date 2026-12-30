namespace OffsetPlaning.Dto.Technology
{
    public class OrderTechnologyDto
    {
        public int SaleYear { get; set; }
        public int Section { get; set; }
        public int DocNumber { get; set; }
        public string? DocDate { get; set; }
        public string? CustomerName { get; set; }
        public List<OrderTechnologyItemDto> Items { get; set; } = new();
        public List<TechnologyProcessOptionDto> Processes { get; set; } = new();
        public List<TechnologyProcessMachineOptionDto> ProcessMachines { get; set; } = new();
        public List<TechnologyMachineOptionDto> Machines { get; set; } = new();
    }

    public class OrderTechnologyItemDto
    {
        public string ItemProd { get; set; } = string.Empty;
        public string? ProductName { get; set; }
        public int Version { get; set; }
        public List<int> Versions { get; set; } = new();
        public List<OrderTechnologyRowDto> Rows { get; set; } = new();
    }

    public class OrderTechnologyRowDto
    {
        public int Priority { get; set; }
        public int ProductProcessId { get; set; }
        public string? ProcessName { get; set; }
        public int? ProductStepId { get; set; }
        public string? StepName { get; set; }
        public string MachineId { get; set; } = string.Empty;
        public string? MachineName { get; set; }
        public int NextProductProcessId { get; set; }
    }

    public class TechnologyProcessOptionDto
    {
        public int ProductProcessId { get; set; }
        public string ProcessName { get; set; } = string.Empty;
        public int ProductStepId { get; set; }
        public string? StepName { get; set; }
    }

    public class TechnologyProcessMachineOptionDto
    {
        public int ProductProcessId { get; set; }
        public string MachineId { get; set; } = string.Empty;
        public string? MachineName { get; set; }
    }
}
