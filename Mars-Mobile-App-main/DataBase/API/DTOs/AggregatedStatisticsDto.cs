namespace MarsApi.Dtos // Replace MarsApi with your actual project's namespace
{
    public class AggregatedStatisticsDto
    {
        public int TotalComentarios { get; set; }
        public int TotalAvaliacoes { get; set; }
        public double MediaAvaliacoes { get; set; }

        // New fields for aggregated subscribers and revenue
        public int TotalSubscribers { get; set; }
        public decimal TotalOverallRevenue { get; set; }
    }
}