namespace MarsApp.API.DTOs
{
    public class AtualizarBilheteDto
    {
        public int? SalaID { get; set; }
        public DateTime DataEmissao { get; set; }
        public bool IsUsed { get; set; }
    }
}
