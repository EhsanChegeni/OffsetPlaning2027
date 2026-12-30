namespace OffsetPlaning.Dto.Technology
{
    public class TechnologySettingsDto
    {
        public List<TechnologyStepDto> Steps { get; set; } = new();
        public List<TechnologyProcessDto> Processes { get; set; } = new();
        public List<TechnologyMachineOptionDto> AvailableMachines { get; set; } = new();
    }

    public class TechnologyStepDto
    {
        public int ProductStepId { get; set; }
        public string? ProductStepName { get; set; }
        public bool Active { get; set; } = true;
    }

    public class TechnologyProcessDto
    {
        public int ProductProcessId { get; set; }
        public string ProductProcessName { get; set; } = string.Empty;
        public int ProductStepId { get; set; }
        public bool Active { get; set; } = true;
        public int Priority { get; set; } = 1000;
        public bool UseAllMachines { get; set; }
        public string? Notes { get; set; }
        public List<TechnologyConditionDto> Conditions { get; set; } = new();
        public List<TechnologyProcessMachineDto> Machines { get; set; } = new();
    }

    public class TechnologyConditionDto
    {
        public int ConditionId { get; set; }
        public int ProductProcessId { get; set; }
        public int GroupNo { get; set; } = 1;
        public string OrderField { get; set; } = "Always";
        public string Operator { get; set; } = "always";
        public string? Value { get; set; }
    }

    public class TechnologyProcessMachineDto
    {
        public int ProductProcessId { get; set; }
        public string MachineId { get; set; } = string.Empty;
        public string? MachineName { get; set; }
        public int? Priority { get; set; }
    }

    public class TechnologyMachineOptionDto
    {
        public string MachineId { get; set; } = string.Empty;
        public string? MachineName { get; set; }
    }
}
