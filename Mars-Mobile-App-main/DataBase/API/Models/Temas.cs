namespace MarsApp.API.Models
{
    public class Temas
    {
        public int EventoID { get; set; }
        public int TipoEventoID { get; set; }

        // Propriedades de navegação
        public Evento Evento { get; set; }
        public TipoEvento TipoEvento { get; set; }
    }
}