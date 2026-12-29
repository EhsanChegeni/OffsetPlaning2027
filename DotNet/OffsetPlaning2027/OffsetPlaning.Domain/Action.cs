namespace OffsetPlaning.Domain
{
    public class Action
    {
        public string ActionId { get; set; } = string.Empty;
        public int ActionTypeId { get; set; }
        public string Name { get; set; } = string.Empty;
        public string? Link { get; set; }
        public bool Active { get; set; } = true;

        public virtual ActionType? ActionType { get; set; }
        public ICollection<RoleAction> RoleActions { get; set; } = new List<RoleAction>();
    }
}
