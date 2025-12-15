using System;
using System.ComponentModel.DataAnnotations;

namespace MarsApp.API.Models.DTOs
{
    public class CriarEventoDTO
    {
        [Required]
        public string Nome { get; set; }

        public string? Descricao { get; set; }

        public string? ImageUrl { get; set; }

        [Required]
        public DateTime DataEvento { get; set; }

        public string Duration { get; set; }

        public int Capacity { get; set; }

        public bool IsPastEvent { get; set; }

        public decimal? Preco { get; set; }

        [Required]
        public int SalaID { get; set; }

        [Required] 
        public int TipoEventoID { get; set; } 
    }
}