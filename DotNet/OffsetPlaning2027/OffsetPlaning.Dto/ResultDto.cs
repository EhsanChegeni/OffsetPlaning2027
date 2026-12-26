namespace OffsetPlaning.Dto
{
    public class ResultDto
    {
        public bool Status { get; set; }
        public string Message { get; set; }
        public object? ModelId { get; set; }

        public ResultDto(bool status)
        {
            Status = status;
        }
        public ResultDto(string message)
        {
            Status = false;
            Message = message;
        }
        public ResultDto(bool status, string message)
        {
            Status = status;
            Message = message;
        }
        public ResultDto(bool status, string message, object modelId)
        {
            Status = status;
            Message = message;
            ModelId = modelId;
        }
    }
}
