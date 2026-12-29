namespace OffsetPlaning.Components.Shared
{
    /// <summary>یک شاخص در نوار KPI. Tone یکی از success، warning، danger، info، neutral است.</summary>
    public class KpiItem
    {
        public string Label { get; set; } = string.Empty;
        public string Value { get; set; } = string.Empty;
        public string? Unit { get; set; }
        public string Icon { get; set; } = "activity";
        public string Tone { get; set; } = "neutral";
        public string? Hint { get; set; }
    }
}
