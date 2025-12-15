    using System;
using System.ComponentModel.DataAnnotations.Schema;

    namespace MarsApp.API.Models
    {
        public class Bilhete
        {
            public int BilheteID { get; set; }
            public int InscricaoID { get; set; }
            public string TicketCode { get; set; }
            public int? SalaID { get; set; } 
            public DateTime DataEmissao { get; set; }
            public bool IsUsed { get; set; }

        // Propriedades de navegação
        public Inscricao? Inscricao { get; set; }
        [ForeignKey("SalaID")]
        public Sala? Sala { get; set; }
        }
    }