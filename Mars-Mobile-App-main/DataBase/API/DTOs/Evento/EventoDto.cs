namespace MarsApp.API.DTOs
{
    public class EventoDto
    {
        public int EventoID { get; set; }
        public string Nome { get; set; }
        public string Descricao { get; set; }
        public string ImageUrl { get; set; }
        public DateTime DataEvento { get; set; }
        public string Duration { get; set; }
        public int Capacity { get; set; }
        public int CurrentSubscribers { get; set; }
        public bool IsPastEvent { get; set; }
        public int? SalaID { get; set; }
        public int? TipoEventoID { get; set; }
        public string? TipoEventoNome { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }

        // Statistics fields
        public int TotalComentarios { get; set; }
        public int TotalAvaliacoes { get; set; }
        public double MediaAvaliacoes { get; set; }

        // New fields for subscribers and revenue
        public decimal? Preco { get; set; } // Price per ticket
        public decimal TotalRevenue { get; set; } // Calculated: CurrentSubscribers * Preco
    }
}