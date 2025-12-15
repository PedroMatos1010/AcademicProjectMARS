    using MarsApp.API.Models;

    public class Avaliacao
    {
        public int AvaliacaoID { get; set; }
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int Nota { get; set; }
        public DateTime DataAvaliacao { get; set; }

   
        public virtual Utilizador Utilizador { get; set; }  
        public virtual Evento Evento { get; set; }
    }
