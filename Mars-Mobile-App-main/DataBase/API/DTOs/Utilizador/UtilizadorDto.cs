namespace MarsApp.API.DTOs
{
    public class UtilizadorDto
    {
        public int UtilizadorID { get; set; }
        public string Nome { get; set; }
        public string Email { get; set; }
        public string Username { get; set; }
        public string Phone { get; set; }
        public string NIF { get; set; }
        public bool IsAdmin { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
