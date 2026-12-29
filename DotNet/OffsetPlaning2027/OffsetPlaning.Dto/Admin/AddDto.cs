using System.ComponentModel.DataAnnotations;

namespace OffsetPlaning.Dto.Admin
{
    public class AddDto
    {
        [Required(ErrorMessage = "نام کاربری خالی است")]
        public string? Username { get; set; }
        public string? Password { get; set; }
        [Compare(nameof(Password), ErrorMessage = "رمز عبور و تکرار آن یکسان نیست")]
        public string? RePassword { get; set; }
        [Required(ErrorMessage = "نقش خالی است")]
        public string? RoleId { get; set; }
    }
}
