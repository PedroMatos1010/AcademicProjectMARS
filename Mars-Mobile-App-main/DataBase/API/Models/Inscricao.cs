using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    public class Inscricao
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int InscricaoID { get; set; }

        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }

        public int? MetodoPagamentoID { get; set; } // Nullable caso pagamento não obrigatório no momento da inscrição

        public decimal? ValorPago { get; set; }

        public DateTime DataInscricao { get; set; }

        // Propriedades de navegação
        public Utilizador Utilizador { get; set; }
        public Evento Evento { get; set; }
        public MetodoPagamento MetodoPagamento { get; set; }
        public ICollection<Pagamento> Pagamento { get; set; }
        public Bilhete Bilhete { get; set; } // Relação 1:1
    }
}
