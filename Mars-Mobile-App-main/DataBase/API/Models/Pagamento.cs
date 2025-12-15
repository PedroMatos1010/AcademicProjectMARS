using System;

namespace MarsApp.API.Models
{
    public class Pagamento
    {
        public int PagamentoID { get; set; }
        public int InscricaoID { get; set; }
        public int? MetodoPagamentoID { get; set; }
        public decimal Valor { get; set; }
        public DateTime DataPagamento { get; set; }

        // Propriedades de navegação
        public Inscricao Inscricao { get; set; }
        public MetodoPagamento MetodoPagamento { get; set; }
    }
}