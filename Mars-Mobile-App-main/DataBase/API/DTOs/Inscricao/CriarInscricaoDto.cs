namespace MarsApp.API.DTOs
{
    public class CriarInscricaoDto
    {
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int? MetodoPagamentoID { get; set; }
        public decimal? ValorPago { get; set; }
        public DateTime DataInscricao { get; set; }
    }
}
