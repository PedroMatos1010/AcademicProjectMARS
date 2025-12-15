using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedEventos")]
    public class ArchivedEvento
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedEventoID { get; set; }

        [Required]
        public int OriginalEventoID { get; set; }

        [Required]
        [MaxLength(255)]
        public string Nome { get; set; }

        public string Descricao { get; set; }

        public string ImageUrl { get; set; }

        [Required]
        public DateTime DataEvento { get; set; }

        [Required]
        [MaxLength(50)]
        public string Duration { get; set; }

        [Required]
        public int Capacity { get; set; }

        public int? OriginalCurrentSubscribers { get; set; }
        public bool? OriginalIsPastEvent { get; set; }

        public int? TipoEventoID { get; set; }
        public int? SalaID { get; set; }
        public int PoloID { get; set; } // Changed to non-nullable to match database constraint

        public DateTime? OriginalCreatedAt { get; set; }
        public DateTime? OriginalUpdatedAt { get; set; }

        public int OriginalTotalComentarios { get; set; }
        public int OriginalTotalAvaliacoes { get; set; }
        public double OriginalMediaAvaliacoes { get; set; }

        [Column(TypeName = "decimal(8, 2)")]
        public decimal? Preco { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow;

        public int? ArquivadoPorUtilizadorID { get; set; }

        // Navigation properties
        [ForeignKey("TipoEventoID")]
        public virtual TipoEvento TipoEvento { get; set; }

        [ForeignKey("SalaID")]
        public virtual Sala Sala { get; set; }

        [ForeignKey("PoloID")]
        public virtual Polo Polo { get; set; }

        [ForeignKey("ArquivadoPorUtilizadorID")]
        public virtual Utilizador ArquivadoPorUtilizador { get; set; }
    }
}
