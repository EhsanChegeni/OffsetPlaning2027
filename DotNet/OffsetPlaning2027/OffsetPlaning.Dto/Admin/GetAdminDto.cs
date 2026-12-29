using System.ComponentModel.DataAnnotations;

namespace OffsetPlaning.Dto.Admin
{
    public class GetAdminDto
    {
        [Required(ErrorMessage = "شناسه کاربری خالی است")]
        public int? AdminId { get; set; }
        [Required(ErrorMessage = "نقش خالی است")]
        public string? RoleId { get; set; }
        [Required(ErrorMessage = "نام کاربری خالی است")]
        public string? Username { get; set; }
        public string? Password { get; set; }
        public string? NewPassword { get; set; }
        [Compare(nameof(NewPassword), ErrorMessage = "رمز عبور و تکرار آن یکسان نیست")]
        public string? RePassword { get; set; }
        public string? Name { get; set; }
        public string? Lastname { get; set; }
        public string? Mobile { get; set; }
        public string? EnterDateShow { get; set; }
        public bool Active { get; set; }
    }
}
