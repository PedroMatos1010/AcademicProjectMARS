using System.Collections.Generic;

namespace MarsApp.API.Models
{
    public class TipoEvento
    {
        public int TipoEventoID { get; set; }
        public string Nome { get; set; }
        public string Descricao { get; set; }

        // Propriedades de navegação (para a tabela de junção Temas)
        public ICollection<Temas> Temas { get; set; }
    }
}