namespace MarsApp.API.DTOs
{
    public class InscricaoDto
    {
        public int InscricaoID { get; set; }
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int? MetodoPagamentoID { get; set; }
        public decimal? ValorPago { get; set; }
        public DateTime DataInscricao { get; set; }
    }
}
