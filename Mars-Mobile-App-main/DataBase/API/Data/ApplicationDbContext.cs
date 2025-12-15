using Microsoft.EntityFrameworkCore;
using MarsApp.API.Models;

namespace MarsApp.API.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options) : base(options)
        {
        }

        public DbSet<Utilizador> Utilizador { get; set; }
        public DbSet<TipoEvento> TipoEvento { get; set; }
        public DbSet<Polo> Polo { get; set; }
        public DbSet<Sala> Sala { get; set; }
        public DbSet<Evento> Evento { get; set; }
        public DbSet<Orador> Orador { get; set; }
        public DbSet<MetodoPagamento> MetodoPagamento { get; set; }
        public DbSet<Inscricao> Inscricao { get; set; }
        public DbSet<Pagamento> Pagamento { get; set; }
        public DbSet<OradorEvento> OradorEvento { get; set; }
        public DbSet<Comentario> Comentario { get; set; }
        public DbSet<Avaliacao> Avaliacao { get; set; }
        public DbSet<FilaEspera> FilaEspera { get; set; }
        public DbSet<Bilhete> Bilhete { get; set; }
        public DbSet<Temas> Temas { get; set; }
        public DbSet<ArchivedInscricao> ArchivedInscricoes { get; set; }
        public DbSet<ArchivedBilhete> ArchivedBilhetes { get; set; }
        public DbSet<ArchivedPagamento> ArchivedPagamentos { get; set; }
        public DbSet<ArchivedEvento> ArchivedEventos { get; set; }
        public DbSet<ArchivedComentario> ArchivedComentarios { get; set; }
        public DbSet<ArchivedAvaliacao> ArchivedAvaliacoes { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // OradorEvento N:M
            modelBuilder.Entity<OradorEvento>()
                .HasKey(oe => new { oe.OradorID, oe.EventoID });

            modelBuilder.Entity<OradorEvento>()
                .HasOne(oe => oe.Evento)
                .WithMany(e => e.OradorEvento)
                .HasForeignKey(oe => oe.EventoID);

            // Temas N:M
            modelBuilder.Entity<Temas>()
                .HasKey(t => new { t.EventoID, t.TipoEventoID });

            modelBuilder.Entity<Temas>()
                .HasOne(t => t.Evento)
                .WithMany(e => e.Temas)
                .HasForeignKey(t => t.EventoID);

            modelBuilder.Entity<Temas>()
                .HasOne(t => t.TipoEvento)
                .WithMany(te => te.Temas)
                .HasForeignKey(t => t.TipoEventoID);

            // Avaliação única por utilizador/evento
            modelBuilder.Entity<Avaliacao>(entity =>
            {
                entity.HasIndex(a => new { a.UtilizadorID, a.EventoID }).IsUnique();
                entity.Property(a => a.Nota).IsRequired();
            });

            // Bilhete: configuração 1:1 com Inscricao
            modelBuilder.Entity<Bilhete>(entity =>
            {
                entity.HasKey(b => b.BilheteID);

                entity.HasOne(b => b.Inscricao)
                      .WithOne(i => i.Bilhete)
                      .HasForeignKey<Bilhete>(b => b.InscricaoID)
                      .OnDelete(DeleteBehavior.Cascade);

                entity.HasOne(b => b.Sala)
                      .WithMany(s => s.Bilhete)
                      .HasForeignKey(b => b.SalaID)
                      .OnDelete(DeleteBehavior.Restrict);
            });

            // FilaEspera — CORREÇÃO aqui:
            modelBuilder.Entity<FilaEspera>(entity =>
            {
                entity.HasKey(f => f.FilaEsperaID);

                entity.HasOne(f => f.Utilizador)
                      .WithMany(u => u.FilaEspera)
                      .HasForeignKey(f => f.UtilizadorID)
                      .OnDelete(DeleteBehavior.Cascade);

                entity.HasOne(f => f.Evento)
                      .WithMany(e => e.FilaEspera)
                      .HasForeignKey(f => f.EventoID)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            // ArchivedInscricao configurations
            modelBuilder.Entity<ArchivedInscricao>(entity =>
            {
                entity.HasOne(ai => ai.Utilizador)
                      .WithMany() // Assuming no direct navigation collection from Utilizador to ArchivedInscricoes
                      .HasForeignKey(ai => ai.UtilizadorID)
                      .OnDelete(DeleteBehavior.Restrict); // Prevent Utilizador deletion if they have archived inscriptions

                // Removed .HasOne(ai => ai.Evento) configuration as the navigation property was removed from ArchivedInscricao.cs
                // The EventoID property in ArchivedInscricao is now a scalar property for historical reference.
                // The database FOREIGN KEY constraint from ArchivedInscricoes.EventoID to Eventos.EventoID (ON DELETE NO ACTION)
                // will still be enforced by the database if the Evento is deleted.

                entity.HasOne(ai => ai.MetodoPagamento)
                      .WithMany()
                      .HasForeignKey(ai => ai.MetodoPagamentoID)
                      .IsRequired(false) // Explicitly state that MetodoPagamentoID is optional
                      .OnDelete(DeleteBehavior.ClientSetNull); // If MetodoPagamento is deleted, set FK to null

                entity.HasOne(ai => ai.ArquivadoPorUtilizador)
                      .WithMany()
                      .HasForeignKey(ai => ai.ArquivadoPorUtilizadorID)
                      .IsRequired(false) // Explicitly state that ArquivadoPorUtilizadorID is optional
                      .OnDelete(DeleteBehavior.ClientSetNull); // If the archiving user is deleted, set FK to null
            });

            // ArchivedBilhete configurations
            modelBuilder.Entity<ArchivedBilhete>(entity =>
            {
                entity.HasOne(ab => ab.Sala)
                      .WithMany() // Assuming no direct navigation collection from Sala to ArchivedBilhetes
                      .HasForeignKey(ab => ab.SalaID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull); // If Sala is deleted, set SalaID in ArchivedBilhete to null

                entity.HasOne(ab => ab.ArquivadoPorUtilizador)
                      .WithMany()
                      .HasForeignKey(ab => ab.ArquivadoPorUtilizadorID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull); // If the archiving user is deleted, set FK to null
            });

            // ArchivedPagamento configurations
            modelBuilder.Entity<ArchivedPagamento>(entity =>
            {
                entity.HasOne(ap => ap.MetodoPagamento)
                      .WithMany() // Assuming no direct navigation collection from MetodoPagamento to ArchivedPagamentos
                      .HasForeignKey(ap => ap.MetodoPagamentoID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull); // If MetodoPagamento is deleted, set MetodoPagamentoID in ArchivedPagamento to null

                entity.HasOne(ap => ap.ArquivadoPorUtilizador)
                      .WithMany()
                      .HasForeignKey(ap => ap.ArquivadoPorUtilizadorID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull); // If the archiving user is deleted, set FK to null
            });

            // ArchivedEvento configurations
            modelBuilder.Entity<ArchivedEvento>(entity =>
            {
                entity.HasOne(ae => ae.TipoEvento)
                      .WithMany() // Assuming no direct navigation from TipoEvento to ArchivedEventos
                      .HasForeignKey(ae => ae.TipoEventoID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(ae => ae.Sala)
                      .WithMany()
                      .HasForeignKey(ae => ae.SalaID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(ae => ae.Polo)
                      .WithMany()
                      .HasForeignKey(ae => ae.PoloID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(ae => ae.ArquivadoPorUtilizador)
                      .WithMany()
                      .HasForeignKey(ae => ae.ArquivadoPorUtilizadorID)
                      .IsRequired(false)
                      .OnDelete(DeleteBehavior.SetNull);
            });

            // ArchivedComentario configurations
            modelBuilder.Entity<ArchivedComentario>(entity =>
            {
                entity.HasOne(ac => ac.Utilizador)
                      .WithMany() // Assuming no direct navigation from Utilizador to ArchivedComentarios
                      .HasForeignKey(ac => ac.UtilizadorID)
                      .IsRequired(true) // UtilizadorID is not nullable in ArchivedComentario model
                      .OnDelete(DeleteBehavior.Restrict); // Prevent Utilizador deletion if they have archived comentarios; adjust if needed
            });

            // ArchivedAvaliacao configurations
            modelBuilder.Entity<ArchivedAvaliacao>(entity =>
            {
                entity.HasOne(aa => aa.Utilizador)
                      .WithMany() // Assuming no direct navigation from Utilizador to ArchivedAvaliacoes
                      .HasForeignKey(aa => aa.UtilizadorID)
                      .IsRequired(true) // UtilizadorID is not nullable in ArchivedAvaliacao model
                      .OnDelete(DeleteBehavior.Restrict); // Prevent Utilizador deletion if they have archived avaliacoes; adjust if needed
            });
        }
    }
}