using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedComentarios")]
    public class ArchivedComentario
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedComentarioID { get; set; }

        [Required]
        public int OriginalComentarioID { get; set; }

        [Required]
        public int OriginalEventoID { get; set; } // References the OriginalEventoID from ArchivedEventos

        [Required]
        public int UtilizadorID { get; set; }

        [Required]
        public string Texto { get; set; }

        [Required]
        public DateTime DataComentario { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow;

        // Navigation properties
        [ForeignKey("UtilizadorID")]
        public virtual Utilizador Utilizador { get; set; }
        // No direct navigation to ArchivedEvento here, link is via OriginalEventoID
    }
}