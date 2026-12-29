namespace OffsetPlaning.Domain
{
    public class ActionType
    {
        public int ActionTypeId { get; set; }
        public string Name { get; set; } = string.Empty;
        public bool Active { get; set; } = true;

        public ICollection<Action> Actions { get; set; } = new List<Action>();
    }
}
