using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    public class FilaEspera
    {
        [Key]
        public int FilaEsperaID { get; set; }

        // FK para Evento
        public int EventoID { get; set; }

        [ForeignKey("EventoID")]
        public Evento Evento { get; set; }

        // FK para Utilizador
        public int UtilizadorID { get; set; }

        [ForeignKey("UtilizadorID")]
        public Utilizador Utilizador { get; set; }

        public int OrdemFila { get; set; }

        public DateTime? DataEntradaFila { get; set; }
    }
}
