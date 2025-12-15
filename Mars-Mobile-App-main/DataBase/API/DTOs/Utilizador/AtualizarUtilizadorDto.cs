namespace MarsApp.API.DTOs
{
    public class AtualizarUtilizadorDto
    {
        public string Nome { get; set; }
        public string Email { get; set; }
        public string Username { get; set; }
        public string Phone { get; set; }
        public string NIF { get; set; }
        public bool IsAdmin { get; set; }
    }
}
