using System.Collections.Generic;
using System;

namespace MarsApp.API.Models
{
    public class Utilizador
    {
        public int UtilizadorID { get; set; }
        public string Nome { get; set; }
        public string Email { get; set; }
        public string Username { get; set; }
        public string? Phone { get; set; }
        public string NIF { get; set; }
        public string PasswordHash { get; set; }
        public bool IsAdmin { get; set; }
        public string? Sexo { get; set; } 

       
        public ICollection<Inscricao> Inscricao { get; set; } = new List<Inscricao>();
        public ICollection<Comentario> Comentario { get; set; } = new List<Comentario>();
        public ICollection<Avaliacao> Avaliacao { get; set; } = new List<Avaliacao>();
        public ICollection<FilaEspera> FilaEspera { get; set; } = new List<FilaEspera>();
    }
}
