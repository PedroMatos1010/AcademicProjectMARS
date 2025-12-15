namespace MarsApp.API.DTOs
{
    public class AtualizarEventoDto
    {
        public string Nome { get; set; }
        public string Descricao { get; set; }
        public string ImageUrl { get; set; }
        public DateTime DataEvento { get; set; }
        public string Duration { get; set; }
        public int Capacity { get; set; }
        public decimal? Preco { get; set; }
        public bool IsPastEvent { get; set; }
        public int? SalaID { get; set; }
        public int? TipoEventoID { get; set; } 
    }
}