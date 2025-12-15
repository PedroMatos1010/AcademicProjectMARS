using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedInscricoes")]
    public class ArchivedInscricao
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedInscricaoID { get; set; }

        [Required]
        public int OriginalInscricaoID { get; set; }

        [Required]
        public int UtilizadorID { get; set; }

        [Required]
        public int? EventoID { get; set; } // Made nullable in C# model to satisfy EF Core's change tracker
                                           // The DB column is still NOT NULL and will always be populated.

        public int? MetodoPagamentoID { get; set; }

        [Column(TypeName = "decimal(10, 2)")]
        public decimal? ValorPago { get; set; }

        [Required]
        public DateTime DataInscricao { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow; // Default to current UTC time

        public int? ArquivadoPorUtilizadorID { get; set; }

        // Navigation properties
        [ForeignKey("UtilizadorID")]
        public virtual Utilizador Utilizador { get; set; }

        // EventoID is stored as a historical reference to the original event.
        // No direct navigation property to the Evento table from the archive record 
        // to avoid EF Core relationship tracking issues when the original Evento is deleted.
        // The [ForeignKey("EventoID")] attribute and 'public virtual Evento Evento { get; set; }' are removed.

        [ForeignKey("MetodoPagamentoID")]
        public virtual MetodoPagamento MetodoPagamento { get; set; }

        [ForeignKey("ArquivadoPorUtilizadorID")]
        public virtual Utilizador ArquivadoPorUtilizador { get; set; }
    }
}