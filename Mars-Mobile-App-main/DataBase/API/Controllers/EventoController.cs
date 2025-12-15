using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MarsApp.API.Data;
using MarsApp.API.Models;
using MarsApp.API.DTOs;
using MarsApp.API.Models.DTOs; // Certifique-se de que este using está correto para CriarEventoDTO

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class EventoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public EventoController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Evento
        [HttpGet]
        public async Task<ActionResult<IEnumerable<EventoDto>>> GetEvento()
        {
            var eventos = await _context.Evento
                                        .Include(e => e.TipoEvento) // Include related TipoEvento
                                        .Include(e => e.Inscricao) // Include Inscricoes to count subscribers
                                        .ToListAsync();

            var eventoDtos = eventos.Select(evento => new EventoDto
            {
                EventoID = evento.EventoID,
                Nome = evento.Nome,
                Descricao = evento.Descricao ?? string.Empty,
                ImageUrl = evento.ImageUrl ?? string.Empty,
                DataEvento = evento.DataEvento,
                Duration = evento.Duration,
                Capacity = evento.Capacity,
                CurrentSubscribers = evento.Inscricao.Count(), // Calculate from included Inscricoes
                IsPastEvent = evento.IsPastEvent ?? false,
                SalaID = evento.SalaID,
                TipoEventoID = evento.TipoEventoID,
                TipoEventoNome = evento.TipoEvento?.Nome,
                CreatedAt = evento.CreatedAt,
                UpdatedAt = evento.UpdatedAt,
                TotalComentarios = evento.TotalComentarios,
                TotalAvaliacoes = evento.TotalAvaliacoes,
                MediaAvaliacoes = evento.MediaAvaliacoes,
                Preco = evento.Preco,
                TotalRevenue = (evento.Inscricao.Count()) * (evento.Preco ?? 0) // Calculate from actual subscribers and preco
            }).ToList();

            return Ok(eventoDtos);
        }

        // GET: api/Evento/5
        [HttpGet("{id:int}")] // Added :int constraint
        public async Task<ActionResult<EventoDto>> GetEvento(int id)
        {
            var evento = await _context.Evento
                                       .Include(e => e.TipoEvento) // Include related TipoEvento
                                       .Include(e => e.Inscricao)  // Include Inscricoes
                                       .FirstOrDefaultAsync(e => e.EventoID == id);

            if (evento == null)
            {
                return NotFound();
            }

            var eventoDto = new EventoDto
            {
                EventoID = evento.EventoID,
                Nome = evento.Nome,
                Descricao = evento.Descricao ?? string.Empty,
                ImageUrl = evento.ImageUrl ?? string.Empty,
                DataEvento = evento.DataEvento,
                Duration = evento.Duration,
                Capacity = evento.Capacity,
                CurrentSubscribers = evento.Inscricao.Count(), // Calculate from included Inscricoes
                IsPastEvent = evento.IsPastEvent ?? false,
                SalaID = evento.SalaID,
                TipoEventoID = evento.TipoEventoID,
                TipoEventoNome = evento.TipoEvento?.Nome,
                CreatedAt = evento.CreatedAt,
                UpdatedAt = evento.UpdatedAt,
                TotalComentarios = evento.TotalComentarios,
                TotalAvaliacoes = evento.TotalAvaliacoes,
                MediaAvaliacoes = evento.MediaAvaliacoes,
                Preco = evento.Preco,
                TotalRevenue = (evento.Inscricao.Count()) * (evento.Preco ?? 0) // Calculate from actual subscribers and preco
            };

            return Ok(eventoDto);
        }

        // PUT: api/Evento/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutEvento(int id, [FromBody] AtualizarEventoDto dto) // Assumindo que AtualizarEventoDto tem Preco
        {
            var evento = await _context.Evento.FindAsync(id);

            if (evento == null)
            {
                return NotFound();
            }

            // Atualizar os campos com os dados do DTO
            evento.Nome = dto.Nome;
            evento.Descricao = dto.Descricao;
            evento.ImageUrl = dto.ImageUrl;
            evento.DataEvento = dto.DataEvento;
            evento.Duration = dto.Duration;
            evento.Capacity = dto.Capacity;
            evento.IsPastEvent = dto.IsPastEvent;
            evento.SalaID = dto.SalaID;
            evento.TipoEventoID = dto.TipoEventoID; // Added line
            evento.Preco = dto.Preco; // <<-- ADICIONADO: Atualiza o preço
            evento.UpdatedAt = DateTime.Now;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!EventoExists(id))
                {
                    return NotFound();
                }
                else
                {
                    throw;
                }
            }

            return NoContent();
        }

        // POST: api/Evento
        [HttpPost]
        public async Task<ActionResult<EventoDto>> CriarEvento([FromBody] CriarEventoDTO dto) // Return type changed
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var evento = new Evento
            {
                Nome = dto.Nome,
                Descricao = dto.Descricao,
                ImageUrl = dto.ImageUrl,
                DataEvento = dto.DataEvento,
                Duration = dto.Duration,
                Capacity = dto.Capacity,
                IsPastEvent = dto.IsPastEvent, // This should ideally be calculated or validated
                Preco = dto.Preco,
                SalaID = dto.SalaID,
                TipoEventoID = dto.TipoEventoID, // Assign TipoEventoID from DTO
                CreatedAt = DateTime.Now,
                UpdatedAt = DateTime.Now
            };

            _context.Evento.Add(evento);
            await _context.SaveChangesAsync();

            // Fetch the related TipoEvento to get its name for the response DTO
            var tipoEvento = await _context.TipoEvento.FindAsync(evento.TipoEventoID);

            var eventoDto = new EventoDto
            {
                EventoID = evento.EventoID,
                Nome = evento.Nome,
                Descricao = evento.Descricao ?? string.Empty,
                ImageUrl = evento.ImageUrl ?? string.Empty,
                DataEvento = evento.DataEvento,
                Duration = evento.Duration,
                Capacity = evento.Capacity,
                CurrentSubscribers = evento.CurrentSubscribers ?? 0, // Default to 0 for new event
                IsPastEvent = evento.IsPastEvent ?? false, // Use value from DTO/entity
                SalaID = evento.SalaID,
                TipoEventoID = evento.TipoEventoID,
                TipoEventoNome = tipoEvento?.Nome, // Set name from fetched TipoEvento
                CreatedAt = evento.CreatedAt,
                UpdatedAt = evento.UpdatedAt
            };

            return CreatedAtAction(nameof(GetEvento), new { id = evento.EventoID }, eventoDto);
        }

        // GET: api/Evento/past
        [HttpGet("past")]
        public async Task<ActionResult<IEnumerable<EventoDto>>> GetPastEventos()
        {
            var pastEventos = await _context.Evento
                                        .Where(e => e.IsPastEvent == true)
                                        .Include(e => e.TipoEvento)
                                        .Include(e => e.Inscricao) // Include Inscricoes
                                        .ToListAsync();

            if (!pastEventos.Any())
            {
                return NotFound("No past events found.");
            }

            var pastEventoDtos = pastEventos.Select(evento => new EventoDto
            {
                EventoID = evento.EventoID,
                Nome = evento.Nome,
                Descricao = evento.Descricao ?? string.Empty,
                ImageUrl = evento.ImageUrl ?? string.Empty,
                DataEvento = evento.DataEvento,
                Duration = evento.Duration,
                Capacity = evento.Capacity,
                CurrentSubscribers = evento.Inscricao.Count(), // Calculate from included Inscricoes
                IsPastEvent = evento.IsPastEvent ?? true, // Explicitly true as per query
                SalaID = evento.SalaID,
                TipoEventoID = evento.TipoEventoID,
                TipoEventoNome = evento.TipoEvento?.Nome,
                CreatedAt = evento.CreatedAt,
                UpdatedAt = evento.UpdatedAt,
                TotalComentarios = evento.TotalComentarios,
                TotalAvaliacoes = evento.TotalAvaliacoes,
                MediaAvaliacoes = evento.MediaAvaliacoes,
                Preco = evento.Preco,
                TotalRevenue = (evento.Inscricao.Count()) * (evento.Preco ?? 0) // Calculate from actual subscribers and preco
            }).ToList();

            return Ok(pastEventoDtos);
        }

        // DELETE: api/Evento/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteEvento(int id)
        {
            var evento = await _context.Evento.FindAsync(id);
            if (evento == null)
            {
                return NotFound();
            }

            _context.Evento.Remove(evento);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        // POST: api/Evento/5/archive
        [HttpPost("{id}/archive")]
        public async Task<IActionResult> ArchiveEvento(int id)
        {
            // Fetch the Evento with related Inscricoes, and for each Inscricao, its related Bilhete and Pagamentos
            var evento = await _context.Evento
                                     .Include(e => e.Inscricao)               // Include Inscricoes
                                        .ThenInclude(i => i.Bilhete)        // For each Inscricao, include its Bilhete
                                     .Include(e => e.Inscricao)               // Re-include Inscricoes for Pagamento path (EF Core needs this sometimes for multiple .ThenInclude on same level)
                                        .ThenInclude(i => i.Pagamento)      // For each Inscricao, include its Pagamentos
                                     .FirstOrDefaultAsync(e => e.EventoID == id);

            if (evento == null)
            {
                return NotFound($"Event with ID {id} not found.");
            }

            // Fetch the Sala entity separately to get PoloID, if SalaID is present
            Sala sala = null;
            if (evento.SalaID.HasValue)
            {
                sala = await _context.Sala.FindAsync(evento.SalaID.Value);
            }

            // Ensure PoloID can be determined, as it's required in ArchivedEvento table
            if (sala == null || !sala.PoloID.HasValue)
            {
                return BadRequest("Event cannot be archived because its associated PoloID could not be determined or is missing. A valid Sala with a PoloID is required.");
            }

            // 1. Prepare ArchivedEvento
            var archivedEvento = new ArchivedEvento
            {
                OriginalEventoID = evento.EventoID,
                Nome = evento.Nome ?? "N/A",
                Descricao = evento.Descricao ?? string.Empty,
                ImageUrl = evento.ImageUrl ?? string.Empty,
                DataEvento = evento.DataEvento,
                Duration = evento.Duration ?? "00:00:00",
                Capacity = evento.Capacity,
                OriginalIsPastEvent = evento.IsPastEvent,
                Preco = evento.Preco,
                OriginalCurrentSubscribers = evento.Inscricao.Count(),
                TipoEventoID = evento.TipoEventoID,
                SalaID = evento.SalaID,
                PoloID = sala.PoloID.Value,
                OriginalTotalComentarios = evento.TotalComentarios,
                OriginalTotalAvaliacoes = evento.TotalAvaliacoes,
                OriginalMediaAvaliacoes = evento.MediaAvaliacoes,
                OriginalCreatedAt = evento.CreatedAt,
                OriginalUpdatedAt = evento.UpdatedAt,
                DataArquivacao = DateTime.UtcNow,
                ArquivadoPorUtilizadorID = null // Placeholder
            };
            _context.ArchivedEventos.Add(archivedEvento);

            // 2. Archive related Inscricoes and their Bilhetes
            if (evento.Inscricao != null)
            {
                // Iterate over a copy for safe removal within the loop
                foreach (var inscricao in evento.Inscricao.ToList()) 
                {
                    // 2a. Archive Bilhete if it exists
                    if (inscricao.Bilhete != null)
                    {
                        var bilhete = inscricao.Bilhete;
                        var archivedBilhete = new ArchivedBilhete
                        {
                            OriginalBilheteID = bilhete.BilheteID,
                            OriginalInscricaoID = bilhete.InscricaoID,
                            TicketCode = bilhete.TicketCode,
                            SalaID = bilhete.SalaID,
                            DataEmissao = bilhete.DataEmissao,
                            IsUsed = bilhete.IsUsed,
                            DataArquivacao = DateTime.UtcNow,
                            ArquivadoPorUtilizadorID = null // Placeholder
                        };
                        _context.ArchivedBilhetes.Add(archivedBilhete);
                        _context.Bilhete.Remove(bilhete); // Remove original Bilhete
                    }

                    // 2c. Archive Pagamentos for the current Inscricao
                    if (inscricao.Pagamento != null)
                    {
                        foreach (var pagamento in inscricao.Pagamento.ToList())
                        {
                            var archivedPagamento = new ArchivedPagamento
                            {
                                OriginalPagamentoID = pagamento.PagamentoID,
                                OriginalInscricaoID = pagamento.InscricaoID,
                                MetodoPagamentoID = pagamento.MetodoPagamentoID,
                                Valor = pagamento.Valor,
                                DataPagamento = pagamento.DataPagamento,
                                DataArquivacao = DateTime.UtcNow,
                                ArquivadoPorUtilizadorID = null // Placeholder
                            };
                            _context.ArchivedPagamentos.Add(archivedPagamento);
                            _context.Pagamento.Remove(pagamento); // Remove original Pagamento
                        }
                    }

                    // 2d. Archive Inscricao (was 2b)
                    var archivedInscricao = new ArchivedInscricao
                    {
                        OriginalInscricaoID = inscricao.InscricaoID,
                        UtilizadorID = inscricao.UtilizadorID,
                        EventoID = inscricao.EventoID, // Historical reference to original EventoID
                        MetodoPagamentoID = inscricao.MetodoPagamentoID,
                        ValorPago = inscricao.ValorPago,
                        DataInscricao = inscricao.DataInscricao,
                        DataArquivacao = DateTime.UtcNow,
                        ArquivadoPorUtilizadorID = null // Placeholder
                    };
                    _context.ArchivedInscricoes.Add(archivedInscricao);
                    _context.Inscricao.Remove(inscricao); // Remove original Inscricao
                }
            }

            // 3. Remove original Evento
            _context.Evento.Remove(evento);

            // 4. Save all changes atomically
            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateException ex)
            {
                // Log the exception details for better diagnostics
                var errorMessage = $"Error during the archiving process. Inner Exception: {ex.InnerException?.Message ?? "N/A"}. Full Exception: {ex.Message}";
                return StatusCode(StatusCodes.Status500InternalServerError, errorMessage);
            }

            return NoContent();
        }

        private bool EventoExists(int id)
        {
            return _context.Evento.Any(e => e.EventoID == id);
        }
    }
}