namespace MarsApp.API.Models
{
    public class OradorEvento
    {
        public int OradorID { get; set; }
        public int EventoID { get; set; }

        // Propriedades de navegação
        public Orador Orador { get; set; }
        public Evento Evento { get; set; }
    }
}