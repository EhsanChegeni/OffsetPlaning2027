using System.ComponentModel.DataAnnotations;

namespace OffsetPlaning.Dto.Role
{
    public class GetDto
    {
        [Required(ErrorMessage = "شناسه نقش خالی است")]
        [RegularExpression(@"^[a-zA-Z-]+$",
            ErrorMessage = "فقط حروف انگلیسی و خط تیره - مجاز است")]
        public string? RoleId { get; set; }
        [Required(ErrorMessage = "توضیح نقش خالی است")]
        public string? Description { get; set; }
        public string? CreateDateShow { get; set; }
        public bool Active { get; set; }
    }
}
