using System.Collections.Generic;

namespace MarsApp.API.Models
{
    public class Polo
    {
        public int PoloID { get; set; }
        public string Nome { get; set; }

        // Propriedades de navegação
        public ICollection<Sala> Salas { get; set; }
    }
}