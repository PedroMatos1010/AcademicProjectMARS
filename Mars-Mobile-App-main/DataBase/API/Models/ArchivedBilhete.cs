using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MarsApp.API.Models
{
    [Table("ArchivedBilhetes")]
    public class ArchivedBilhete
    {
        [Key]
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public int ArchivedBilheteID { get; set; }

        [Required]
        public int OriginalBilheteID { get; set; }

        [Required]
        public int OriginalInscricaoID { get; set; } // Storing the original InscricaoID

        public string TicketCode { get; set; }

        public int? SalaID { get; set; }

        [Required]
        public DateTime DataEmissao { get; set; }

        [Required]
        public bool IsUsed { get; set; }

        [Required]
        public DateTime DataArquivacao { get; set; } = DateTime.UtcNow;

        public int? ArquivadoPorUtilizadorID { get; set; }

        // Optional: Navigation properties if you need to link to Sala or the archiving Utilizador directly
        // These would not link to the original Inscricao or original Bilhete via navigation properties
        // as those original records will be deleted or are in other tables.

        [ForeignKey("SalaID")]
        public virtual Sala Sala { get; set; }

        [ForeignKey("ArquivadoPorUtilizadorID")]
        public virtual Utilizador ArquivadoPorUtilizador { get; set; }
    }
}