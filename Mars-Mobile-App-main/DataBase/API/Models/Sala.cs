using System.Collections.Generic;

namespace MarsApp.API.Models
{
    public class Sala
    {
        public int SalaID { get; set; }
        public int LotacaoMaxima { get; set; } 
        public int? PoloID { get; set; } 
        public ICollection<Evento>? Evento { get; set; } = new List<Evento>();
        public ICollection<Bilhete>? Bilhete { get; set; } = new List<Bilhete>();

    }
}