namespace MarsApp.API.DTOs
{
    public class CriarAvaliacaoDto
    {
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int Nota { get; set; }
        public DateTime DataAvaliacao { get; set; }
    }
}
