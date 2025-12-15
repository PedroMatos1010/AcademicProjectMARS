using System;
using System.ComponentModel.DataAnnotations;

namespace MarsApp.API.DTOs.Subscricao
{
    public class ProcessarSubscricaoCompletaDto
    {
        [Required]
        public string EmailUtilizador { get; set; }
        public int? UtilizadorID { get; set; }

        [Required]
        public string NomeEvento { get; set; }
        public int? EventoID { get; set; }

        [Required]
        public decimal PrecoEvento { get; set; }

        [Required]
        public string MetodoPagamentoSelecionado { get; set; }

        public string? CardHolderName { get; set; }
        public string? CardNumberLast4 { get; set; }
        public string? CardExpiryDate { get; set; }
        public string? MbwayPhone { get; set; }

        [Required]
        public string StatusPagamento { get; set; }
    }
}