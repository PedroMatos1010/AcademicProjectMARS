namespace MarsApp.API.DTOs
{
    public class AtualizarPagamentoDto
    {
        public int InscricaoID { get; set; }
        public int? MetodoPagamentoID { get; set; }
        public decimal Valor { get; set; }
        public DateTime DataPagamento { get; set; }
    }
}
