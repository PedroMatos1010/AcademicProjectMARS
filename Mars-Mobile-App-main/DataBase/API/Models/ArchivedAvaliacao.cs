using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedAvaliacoes")]
    public class ArchivedAvaliacao
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedAvaliacaoID { get; set; }

        [Required]
        public int OriginalAvaliacaoID { get; set; }

        [Required]
        public int OriginalEventoID { get; set; } // References the OriginalEventoID from ArchivedEventos

        [Required]
        public int UtilizadorID { get; set; }

        [Required]
        [Range(1, 5)] // Match CHECK constraint in SQL
        public int Nota { get; set; }

        [Required]
        public DateTime DataAvaliacao { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow;

        // Navigation properties
        [ForeignKey("UtilizadorID")]
        public virtual Utilizador Utilizador { get; set; }
        // No direct navigation to ArchivedEvento here, link is via OriginalEventoID
    }
}