namespace MarsApp.API.DTOs
{
    public class ComentarioDto
    {
        public int ComentarioID { get; set; }
        public string Texto { get; set; }
        public DateTime DataComentario { get; set; }
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
    }
}
