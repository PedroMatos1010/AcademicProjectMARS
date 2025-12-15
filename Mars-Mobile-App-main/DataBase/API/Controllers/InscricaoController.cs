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
using Microsoft.Extensions.Logging; // Added for ILogger

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class InscricaoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<InscricaoController> _logger; // Added for logging

        public InscricaoController(ApplicationDbContext context, ILogger<InscricaoController> logger) // Injected ILogger
        {
            _context = context;
            _logger = logger; // Assigned ILogger
        }

        // GET: api/Inscricao
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Inscricao>>> GetInscricao()
        {
            return await _context.Inscricao.ToListAsync();
        }

        // GET: api/Inscricao/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Inscricao>> GetInscricao(int id)
        {
            var inscricao = await _context.Inscricao.FindAsync(id);

            if (inscricao == null)
            {
                return NotFound();
            }

            return inscricao;
        }

        // PUT: api/Inscricao/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutInscricao(int id, Inscricao inscricao)
        {
            if (id != inscricao.InscricaoID)
            {
                return BadRequest();
            }

            _context.Entry(inscricao).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!InscricaoExists(id))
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

        // POST: api/Inscricao
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<IActionResult> PostInscricao([FromBody] CriarInscricaoDto dto)
        {
            var inscricao = new Inscricao
            {
                UtilizadorID = dto.UtilizadorID,
                EventoID = dto.EventoID,
                MetodoPagamentoID = dto.MetodoPagamentoID,
                ValorPago = dto.ValorPago,
                DataInscricao = dto.DataInscricao
            };

            _context.Inscricao.Add(inscricao);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetInscricao", new { id = inscricao.InscricaoID }, inscricao);
        }


        // DELETE: api/Inscricao/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteInscricao(int id)
        {
            // Start a database transaction
            using (var transaction = await _context.Database.BeginTransactionAsync())
            {
                try
                {
                    var inscricao = await _context.Inscricao
                                                  .Include(i => i.Evento)  // Include Evento to update subscriber count
                                                  .Include(i => i.Bilhete) // Include Bilhete for archiving
                                                  .Include(i => i.Pagamento) // Include Pagamentos for archiving
                                                  .FirstOrDefaultAsync(i => i.InscricaoID == id);

                    if (inscricao == null)
                    {
                        return NotFound();
                    }

                    // 1. Handle Bilhete Archiving (if exists)
                    if (inscricao.Bilhete != null)
                    {
                        var bilheteToArchive = inscricao.Bilhete;
                        var archivedBilhete = new ArchivedBilhete
                        {
                            OriginalBilheteID = bilheteToArchive.BilheteID,
                            OriginalInscricaoID = bilheteToArchive.InscricaoID,
                            TicketCode = bilheteToArchive.TicketCode,
                            SalaID = bilheteToArchive.SalaID,
                            DataEmissao = bilheteToArchive.DataEmissao,
                            IsUsed = bilheteToArchive.IsUsed,
                            DataArquivacao = DateTime.UtcNow,
                            ArquivadoPorUtilizadorID = inscricao.UtilizadorID // User initiating the unsubscription
                        };
                        _context.ArchivedBilhetes.Add(archivedBilhete);
                        _context.Bilhete.Remove(bilheteToArchive);
                    }

                    // 2. Handle Pagamento Archiving (if any)
                    // Note: inscricao.Pagamento is the navigation property ICollection<Pagamento> Pagamento in Inscricao.cs
                    if (inscricao.Pagamento != null && inscricao.Pagamento.Any())
                    {
                        var pagamentosParaRemover = new List<Pagamento>();
                        foreach (var pagamentoActual in inscricao.Pagamento)
                        {
                            var archivedPagamento = new ArchivedPagamento
                            {
                                OriginalPagamentoID = pagamentoActual.PagamentoID,
                                OriginalInscricaoID = pagamentoActual.InscricaoID,
                                MetodoPagamentoID = pagamentoActual.MetodoPagamentoID,
                                Valor = pagamentoActual.Valor,
                                DataPagamento = pagamentoActual.DataPagamento,
                                DataArquivacao = DateTime.UtcNow,
                                ArquivadoPorUtilizadorID = inscricao.UtilizadorID // User initiating the unsubscription
                            };
                            _context.ArchivedPagamentos.Add(archivedPagamento);
                            pagamentosParaRemover.Add(pagamentoActual);
                        }
                        _context.Pagamento.RemoveRange(pagamentosParaRemover);
                    }

                    // 3. Create an archived Inscricao record
                    var archivedInscricao = new ArchivedInscricao
                    {
                        OriginalInscricaoID = inscricao.InscricaoID,
                        UtilizadorID = inscricao.UtilizadorID,
                        EventoID = inscricao.EventoID,
                        MetodoPagamentoID = inscricao.MetodoPagamentoID,
                        ValorPago = inscricao.ValorPago,
                        DataInscricao = inscricao.DataInscricao,
                        DataArquivacao = DateTime.UtcNow,
                        ArquivadoPorUtilizadorID = inscricao.UtilizadorID // Assuming the user unsubscribes themselves
                    };

                    _context.ArchivedInscricoes.Add(archivedInscricao);

                    // 3. Decrement subscriber count on the event
                    if (inscricao.Evento != null)
                    {
                        if (inscricao.Evento.CurrentSubscribers > 0)
                        {
                            inscricao.Evento.CurrentSubscribers--;
                        }
                        _context.Entry(inscricao.Evento).State = EntityState.Modified;
                    }

                    // Remove the original inscription
                    _context.Inscricao.Remove(inscricao);

                    await _context.SaveChangesAsync();
                    await transaction.CommitAsync();

                    return NoContent();
                }
                catch (Exception ex) // Capture the exception object
                {
                    await transaction.RollbackAsync();
                    _logger.LogError(ex, "Error occurred while unsubscribing for InscricaoID {InscricaoID}. Transaction rolled back.", id);
                    return StatusCode(StatusCodes.Status500InternalServerError, $"An error occurred while unsubscribing. Details: {ex.Message} InnerException: {ex.InnerException?.Message}");
                }
            }
        }

        private bool InscricaoExists(int id)
        {
            return _context.Inscricao.Any(e => e.InscricaoID == id);
        }
    }
}