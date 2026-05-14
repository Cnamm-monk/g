using Microsoft.AspNetCore.Mvc;
using Web_Stadium.EFCore;
using Web_Stadium.EFCore;

// Cài package: dotnet add package BCrypt.Net-Next
using BCrypt.Net;

namespace Web_Stadium.Controllers
{
    public class AuthController : Controller
    {
        private readonly IRepository<User> _userRepo;
        private readonly IConfiguration _config;

        public AuthController(IRepository<User> userRepo, IConfiguration config)
        {
            _userRepo = userRepo;
            _config = config;
        }

        // GET /Auth/Login
        public IActionResult Login()
        {
            if (Request.Cookies["jwt"] != null)
                return RedirectToAction("Index", "Home");
            return View();
        }

        // POST /Auth/Login
        [HttpPost]
        public async Task<IActionResult> Login(string email, string matkhau, bool nhoTaiKhoan = false)
        {
            // Bước 1: tìm theo email trước (không query theo password nữa)
            var user = await _userRepo.FirstOrDefaultAsync(u => u.Email == email);

            // Bước 2: kiểm tra mật khẩu bằng BCrypt
            if (user == null || !BCrypt.Net.BCrypt.Verify(matkhau, user.MatKhau))
            {
                ViewBag.Error = "Email hoặc mật khẩu không đúng.";
                return View();
            }

            // Bước 3: kiểm tra IsActive
            if (!user.IsActive)
            {
                ViewBag.Error = user.VaiTro == "Owner"
                    ? "Tài khoản đang chờ Admin phê duyệt. Vui lòng chờ thông báo."
                    : "Tài khoản đã bị khoá. Vui lòng liên hệ Admin.";
                return View();
            }

            // Bước 4: cấp JWT
            var token = TokenHelper.TaoToken(user, _config);
            var isDev = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") == "Development";

            Response.Cookies.Append("jwt", token, new CookieOptions
            {
                HttpOnly = true,
                // nhoTaiKhoan = true  → persistent 30 ngày
                // nhoTaiKhoan = false → session cookie (hết khi đóng trình duyệt)
                Expires = nhoTaiKhoan ? DateTimeOffset.Now.AddDays(30) : null,
                Path = "/",
                Secure = !isDev,
                SameSite = SameSiteMode.Lax
            });

            return user.VaiTro switch
            {
                "Admin" => RedirectToAction("Index", "Admin"),
                "Owner" => RedirectToAction("Index", "Owner"),
                "Staff" => RedirectToAction("Index", "Staff"),
                _ => RedirectToAction("Index", "Home")
            };
        }

        // GET /Auth/Register
        public IActionResult Register()
        {
            if (Request.Cookies["jwt"] != null)
                return RedirectToAction("Index", "Home");
            return View();
        }

        // POST /Auth/Register
        [HttpPost]
        public async Task<IActionResult> Register(
            string ho, string ten,
            string email, string matKhau,
            string soDienThoai, string vaiTro)
        {
            // Kiểm tra email đã tồn tại
            var existing = await _userRepo.FirstOrDefaultAsync(u => u.Email == email);
            if (existing != null)
            {
                ViewBag.Error = "Email này đã được đăng ký.";
                return View();
            }

            // Validate số điện thoại
            if (!string.IsNullOrEmpty(soDienThoai))
            {
                if (soDienThoai.Contains('@') || soDienThoai.Length > 20)
                {
                    ViewBag.Error = "Số điện thoại không hợp lệ. Vui lòng nhập số điện thoại (VD: 0901234567).";
                    return View();
                }
            }

            // Chỉ cho phép đăng ký 2 role: User hoặc Owner
            // Whitelist cứng — không tin tham số từ client
            var roleHopLe = new[] { "User", "Owner" };
            var roleCuoi = roleHopLe.Contains(vaiTro) ? vaiTro : "User";

            var user = new User
            {
                HoTen = $"{ho} {ten}".Trim(),
                Email = email,
                // Hash mật khẩu bằng BCrypt trước khi lưu
                MatKhau = BCrypt.Net.BCrypt.HashPassword(matKhau),
                SoDienThoai = soDienThoai,
                VaiTro = roleCuoi,
                // Owner mới = IsActive false, chờ Admin phê duyệt sân đầu tiên
                // User thường = IsActive true ngay
                IsActive = roleCuoi != "Owner",
                NgayTao = DateTime.Now
            };

            await _userRepo.AddAsync(user);

            TempData["Success"] = roleCuoi == "Owner"
                ? "Đăng ký thành công! Tài khoản Owner cần Admin phê duyệt trước khi đăng nhập."
                : "Đăng ký thành công! Vui lòng đăng nhập.";
            return RedirectToAction("Login");
        }

        // GET /Auth/Logout
        public IActionResult Logout()
        {
            Response.Cookies.Delete("jwt", new CookieOptions { Path = "/" });
            TempData["Success"] = "Đã đăng xuất thành công!";
            return RedirectToAction("Login");
        }

        // GET /Auth/Profile
        public async Task<IActionResult> Profile()
        {
            var userId = TokenHelper.LayUserId(Request, _config);
            if (userId == null) return RedirectToAction("Login");

            var user = await _userRepo.FirstOrDefaultAsync(u => u.Id == userId);
            if (user == null) return RedirectToAction("Login");

            return View(user);
        }

        // POST /Auth/Profile
        [HttpPost]
        public async Task<IActionResult> Profile(string hoTen, string soDienThoai)
        {
            var userId = TokenHelper.LayUserId(Request, _config);
            if (userId == null) return RedirectToAction("Login");

            var user = await _userRepo.FirstOrDefaultAsync(u => u.Id == userId);
            if (user == null) return RedirectToAction("Login");

            if (!string.IsNullOrEmpty(soDienThoai) && (soDienThoai.Contains('@') || soDienThoai.Length > 20))
            {
                TempData["Error"] = "Số điện thoại không hợp lệ.";
                return RedirectToAction("Profile");
            }

            user.HoTen = hoTen.Trim();
            user.SoDienThoai = soDienThoai?.Trim();
            await _userRepo.UpdateAsync(user);

            // Cấp lại JWT để cập nhật tên trong navbar
            var isDev = Environment.GetEnvironmentVariable("ASPNETCORE_ENVIRONMENT") == "Development";
            var token = TokenHelper.TaoToken(user, _config);
            var existingCookie = Request.Cookies["jwt"];
            Response.Cookies.Append("jwt", token, new CookieOptions
            {
                HttpOnly = true,
                Path = "/",
                Secure = !isDev,
                SameSite = SameSiteMode.Lax
            });

            TempData["Success"] = "Cập nhật thông tin thành công!";
            return RedirectToAction("Profile");
        }

        // POST /Auth/DoiMatKhau
        [HttpPost]
        public async Task<IActionResult> DoiMatKhau(string matKhauCu, string matKhauMoi, string xacNhan)
        {
            var userId = TokenHelper.LayUserId(Request, _config);
            if (userId == null) return RedirectToAction("Login");

            var user = await _userRepo.FirstOrDefaultAsync(u => u.Id == userId);
            if (user == null) return RedirectToAction("Login");

            if (!BCrypt.Net.BCrypt.Verify(matKhauCu, user.MatKhau))
            {
                TempData["Error"] = "Mật khẩu hiện tại không đúng.";
                return RedirectToAction("Profile");
            }

            if (matKhauMoi != xacNhan)
            {
                TempData["Error"] = "Mật khẩu xác nhận không khớp.";
                return RedirectToAction("Profile");
            }

            if (matKhauMoi.Length < 6)
            {
                TempData["Error"] = "Mật khẩu mới phải có ít nhất 6 ký tự.";
                return RedirectToAction("Profile");
            }

            user.MatKhau = BCrypt.Net.BCrypt.HashPassword(matKhauMoi);
            await _userRepo.UpdateAsync(user);

            TempData["Success"] = "Đổi mật khẩu thành công!";
            return RedirectToAction("Profile");
        }

        // GET /Auth/ForgotPassword
        public IActionResult ForgotPassword()
        {
            if (Request.Cookies["jwt"] != null)
                return RedirectToAction("Index", "Home");
            return View();
        }

        // POST /Auth/ForgotPassword — bước 1: xác nhận email
        [HttpPost]
        public async Task<IActionResult> ForgotPassword(string email)
        {
            var user = await _userRepo.FirstOrDefaultAsync(u => u.Email == email);
            if (user == null)
            {
                ViewBag.Error = "Không tìm thấy tài khoản với email này.";
                return View();
            }
            // Lưu email vào TempData để dùng ở bước đặt lại
            TempData["ResetEmail"] = email;
            return RedirectToAction("ResetPassword");
        }

        // GET /Auth/ResetPassword
        public IActionResult ResetPassword()
        {
            var email = TempData["ResetEmail"] as string;
            if (string.IsNullOrEmpty(email))
                return RedirectToAction("ForgotPassword");

            TempData.Keep("ResetEmail");
            ViewBag.Email = email;
            return View();
        }

        // POST /Auth/ResetPassword — bước 2: đặt lại mật khẩu
        [HttpPost]
        public async Task<IActionResult> ResetPassword(string email, string matKhauMoi, string xacNhan)
        {
            if (matKhauMoi != xacNhan)
            {
                ViewBag.Error = "Mật khẩu xác nhận không khớp.";
                ViewBag.Email = email;
                return View();
            }

            if (matKhauMoi.Length < 6)
            {
                ViewBag.Error = "Mật khẩu phải có ít nhất 6 ký tự.";
                ViewBag.Email = email;
                return View();
            }

            var user = await _userRepo.FirstOrDefaultAsync(u => u.Email == email);
            if (user == null)
                return RedirectToAction("ForgotPassword");

            user.MatKhau = BCrypt.Net.BCrypt.HashPassword(matKhauMoi);
            await _userRepo.UpdateAsync(user);

            TempData["Success"] = "Đặt lại mật khẩu thành công! Vui lòng đăng nhập.";
            return RedirectToAction("Login");
        }
    }
}