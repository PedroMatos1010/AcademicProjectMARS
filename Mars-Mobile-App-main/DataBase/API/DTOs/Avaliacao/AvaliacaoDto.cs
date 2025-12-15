namespace MarsApp.API.DTOs
{
    public class AvaliacaoDto
    {
        public int AvaliacaoID { get; set; }
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int Nota { get; set; }
        public DateTime DataAvaliacao { get; set; }

        // Podes incluir nomes do utilizador/evento se precisares mostrar mais informação
        // public string NomeUtilizador { get; set; }
        // public string NomeEvento { get; set; }
    }
}
