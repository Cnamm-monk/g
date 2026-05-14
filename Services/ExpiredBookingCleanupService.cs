using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using Web_Stadium.EFCore;
using Web_Stadium.Hubs;

namespace Web_Stadium.Services
{
    public class ExpiredBookingCleanupService : BackgroundService
    {
        private readonly IServiceScopeFactory _scopeFactory;
        private readonly IHubContext<SanBongHub> _hub;
        private readonly ILogger<ExpiredBookingCleanupService> _logger;

        public ExpiredBookingCleanupService(
            IServiceScopeFactory scopeFactory,
            IHubContext<SanBongHub> hub,
            ILogger<ExpiredBookingCleanupService> logger)
        {
            _scopeFactory = scopeFactory;
            _hub = hub;
            _logger = logger;
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("ExpiredBookingCleanupService started.");
            while (!stoppingToken.IsCancellationRequested)
            {
                await Task.Delay(TimeSpan.FromSeconds(60), stoppingToken);
                await CleanupExpiredHoldsAsync();
            }
        }

        private async Task CleanupExpiredHoldsAsync()
        {
            try
            {
                using var scope = _scopeFactory.CreateScope();
                var context = scope.ServiceProvider.GetRequiredService<SanBongContext>();

                var now = DateTime.Now;
                var expiredSlots = await context.KhungGios
                    .Where(k => k.TrangThai == "DangGiu"
                             && k.ThoiGianHetGiuCho.HasValue
                             && k.ThoiGianHetGiuCho < now)
                    .ToListAsync();

                if (!expiredSlots.Any()) return;

                var sanIds = new HashSet<int>();
                foreach (var slot in expiredSlots)
                {
                    slot.TrangThai = "Trong";
                    slot.ThoiGianHetGiuCho = null;
                    sanIds.Add(slot.SanBongId);
                    _logger.LogInformation(
                        "Released expired hold: KhungGio {Id} (SanBong {SanId})",
                        slot.Id, slot.SanBongId);
                }

                await context.SaveChangesAsync();

                // Broadcast qua SignalR để client cập nhật UI ngay lập tức
                foreach (var sanId in sanIds)
                {
                    await _hub.Clients
                        .Group($"san_{sanId}")
                        .SendAsync("CapNhatKhungGio", new
                        {
                            action = "released",
                            sanId,
                            count = expiredSlots.Count(s => s.SanBongId == sanId)
                        });
                }

                _logger.LogInformation(
                    "Released {Count} expired slot(s) across {SanCount} venue(s).",
                    expiredSlots.Count, sanIds.Count);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during expired booking cleanup.");
            }
        }
    }
}
