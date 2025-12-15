using System;

namespace MarsApp.API.DTOs
{
    public class BilheteEventoDto
    {
        public int BilheteID { get; set; }
        public string NomeEvento { get; set; }
        public DateTime DataEvento { get; set; }
        public string Duracao { get; set; }
        public string ImageUrlEvento { get; set; }
        public string DescricaoEvento { get; set; }
    }
}
