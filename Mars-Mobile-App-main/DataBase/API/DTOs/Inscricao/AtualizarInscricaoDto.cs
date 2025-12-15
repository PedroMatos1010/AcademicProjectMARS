namespace MarsApp.API.DTOs
{
    public class AtualizarInscricaoDto
    {
        public int? MetodoPagamentoID { get; set; }
        public decimal? ValorPago { get; set; }
        public DateTime DataInscricao { get; set; }
    }
}
