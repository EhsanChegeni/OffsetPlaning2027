namespace OffsetPlaning.Dto
{
    public class MessageDto
    {
        public MessageStatus Status { get; set; } = MessageStatus.danger;
        public string Message { get; set; } = "";
        public string ClassName { get; set; } = "error";

        public MessageDto(string message)
        {
            Message = message;
        }
        public MessageDto(MessageStatus status, string message)
        {
            Status = status;
            Message = message;
            ClassName = status.ToString();
        }
    }

    public enum MessageStatus
    {
        error = 0,
        warning = 1,
        success = 2,
        danger = 3,
    }
}
