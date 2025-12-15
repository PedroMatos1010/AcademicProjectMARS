using MarsApp.API.Models;

public class Evento
{
    public int EventoID { get; set; }
    public string Nome { get; set; }
    public string? Descricao { get; set; }
    public string? ImageUrl { get; set; }
    public DateTime DataEvento { get; set; }
    public string Duration { get; set; }
    public int Capacity { get; set; }
    public int? CurrentSubscribers { get; set; }
    public bool? IsPastEvent { get; set; }
    public decimal? Preco { get; set; }
    public int? SalaID { get; set; }
    public int? TipoEventoID { get; set; } 
    public TipoEvento? TipoEvento { get; set; }

    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }

   
    public int TotalComentarios { get; set; } = 0;
    public double MediaAvaliacoes { get; set; } = 0;
    public int TotalAvaliacoes { get; set; } = 0;


    public ICollection<Inscricao> Inscricao { get; set; } = new List<Inscricao>();
    public ICollection<Comentario> Comentario { get; set; } = new List<Comentario>();
    public ICollection<Avaliacao> Avaliacao { get; set; } = new List<Avaliacao>();
    public ICollection<FilaEspera> FilaEspera { get; set; } = new List<FilaEspera>();
    public ICollection<OradorEvento> OradorEvento { get; set; } = new List<OradorEvento>();
    public ICollection<Temas> Temas { get; set; } = new List<Temas>();
}