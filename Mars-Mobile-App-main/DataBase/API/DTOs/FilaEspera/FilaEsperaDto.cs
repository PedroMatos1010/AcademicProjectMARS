namespace MarsApp.API.DTOs
{
    public class FilaEsperaDto
    {
        public int FilaEsperaID { get; set; }
        public int UtilizadorID { get; set; }
        public int EventoID { get; set; }
        public int OrdemFila { get; set; }
        public DateTime DataEntradaFila { get; set; }

        // Opcional: podes adicionar info extra, como nome do utilizador/evento, se quiseres
        // public string NomeUtilizador { get; set; }
        // public string NomeEvento { get; set; }
    }
}
