namespace MarsApp.API.DTOs
{
    public class PagamentoDto
    {
        public int PagamentoID { get; set; }
        public int InscricaoID { get; set; }
        public int? MetodoPagamentoID { get; set; }
        public decimal Valor { get; set; }
        public DateTime DataPagamento { get; set; }
    }
}
