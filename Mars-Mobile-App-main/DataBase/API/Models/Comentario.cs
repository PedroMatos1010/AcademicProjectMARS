using MarsApp.API.Models;

public class Comentario
{
    public int ComentarioID { get; set; }
    public string Texto { get; set; }
    public DateTime DataComentario { get; set; }

    public int UtilizadorID { get; set; }
    public Utilizador Utilizador { get; set; }

    public int EventoID { get; set; }
    public Evento Evento { get; set; }
}
