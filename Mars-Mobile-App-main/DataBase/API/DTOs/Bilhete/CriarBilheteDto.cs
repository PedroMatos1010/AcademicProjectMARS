namespace MarsApp.API.DTOs
{
    public class CriarBilheteDto
    {
        public int InscricaoID { get; set; }
        public string TicketCode { get; set; }
        public int? SalaID { get; set; }
        public DateTime DataEmissao { get; set; }
        public bool IsUsed { get; set; }
    }
}
