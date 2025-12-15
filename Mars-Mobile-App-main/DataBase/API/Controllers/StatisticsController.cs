using MarsApi.Dtos; // Your DTO namespace
using MarsApp.API.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using System.Threading.Tasks;

namespace MarsApi.Controllers // Replace MarsApi with your actual project's namespace
{
    [Route("api/[controller]")]
    [ApiController]
    public class StatisticsController : ControllerBase
    {
        private readonly ApplicationDbContext _context; // Replace YourAppDbContext with your actual DbContext name

        public StatisticsController(ApplicationDbContext context) // Inject your DbContext
        {
            _context = context;
        }

        [HttpGet("aggregated")] // This will respond to GET /api/Statistics/aggregated
        public async Task<ActionResult<AggregatedStatisticsDto>> GetAggregatedStatistics()
        {
            if (_context.Evento == null)
            {
                return NotFound("Evento DbSet is not available in the current context.");
            }

            // Check if there are any events to avoid errors on SumAsync or AverageAsync on empty sets
            bool anyEvents = await _context.Evento.AnyAsync();
            int totalComments = 0;
            int totalRatingsSubmitted = 0;
            int totalSubscribers = 0;
            decimal totalOverallRevenue = 0; // Use decimal for currency
            double averageRating = 0;

            if (anyEvents)
            {
                var eventos = await _context.Evento.Include(e => e.Inscricao).ToListAsync(); // Include Inscricoes

                totalComments = eventos.Sum(e => e.TotalComentarios);
                totalRatingsSubmitted = eventos.Sum(e => e.TotalAvaliacoes);
                totalSubscribers = eventos.Sum(e => e.Inscricao.Count()); // Sum of actual inscription counts
                totalOverallRevenue = eventos.Sum(e => e.Inscricao.Count() * (e.Preco ?? 0)); // Sum of calculated revenue per event

                var eventsWithRatings = eventos.Where(e => e.TotalAvaliacoes > 0);
                if (eventsWithRatings.Any())
                {
                    averageRating = eventsWithRatings.Average(e => e.MediaAvaliacoes);
                }
            }

            var statistics = new AggregatedStatisticsDto
            {
                TotalComentarios = totalComments,
                TotalAvaliacoes = totalRatingsSubmitted,
                MediaAvaliacoes = averageRating,
                TotalSubscribers = totalSubscribers,
                TotalOverallRevenue = totalOverallRevenue
            };

            return Ok(statistics);
        }
    }
}