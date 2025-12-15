namespace MarsApp.API.DTOs
{
    public class ComentarioCreateDto
    {
        public int ComentarioID { get; set; }  
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public string Texto { get; set; }
        public DateTime? DataComentario { get; set; }  // opcional
    }
}
