using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedPagamentos")]
    public class ArchivedPagamento
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedPagamentoID { get; set; }

        [Required]
        public int OriginalPagamentoID { get; set; }

        [Required]
        public int OriginalInscricaoID { get; set; }

        public int? MetodoPagamentoID { get; set; }

        [Required]
        [Column(TypeName = "decimal(10, 2)")]
        public decimal Valor { get; set; }

        [Required]
        public DateTime DataPagamento { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow;

        public int? ArquivadoPorUtilizadorID { get; set; }

        // Navigation properties
        [ForeignKey("MetodoPagamentoID")]
        public virtual MetodoPagamento MetodoPagamento { get; set; }

        [ForeignKey("ArquivadoPorUtilizadorID")]
        public virtual Utilizador ArquivadoPorUtilizador { get; set; }
    }
}