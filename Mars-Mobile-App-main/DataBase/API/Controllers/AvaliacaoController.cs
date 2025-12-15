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
using Microsoft.Extensions.Logging; // Added for logging

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AvaliacaoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly ILogger<AvaliacaoController> _logger; // Added for logging

        public AvaliacaoController(ApplicationDbContext context, ILogger<AvaliacaoController> logger) // Added logger injection
        {
            _context = context;
            _logger = logger; // Added for logging
        }

        // GET: api/Avaliacao
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Avaliacao>>> GetAvaliacoes()
        {
            return await _context.Avaliacao.ToListAsync();
        }

        // GET: api/Avaliacao/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Avaliacao>> GetAvaliacao(int id)
        {
            var avaliacao = await _context.Avaliacao.FindAsync(id);

            if (avaliacao == null)
            {
                return NotFound();
            }

            return avaliacao;
        }

        // PUT: api/Avaliacao/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutAvaliacao(int id, Avaliacao avaliacao)
        {
            if (id != avaliacao.AvaliacaoID)
            {
                return BadRequest();
            }

            _context.Entry(avaliacao).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!AvaliacaoExists(id))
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

        // POST: api/Avaliacao
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<Avaliacao>> PostAvaliacao(CriarAvaliacaoDto dto)
        {
            var avaliacao = new Avaliacao
            {
                UtilizadorID = dto.UtilizadorID,
                EventoID = dto.EventoID,
                Nota = dto.Nota,
                DataAvaliacao = dto.DataAvaliacao
            };

            _context.Avaliacao.Add(avaliacao);
            await _context.SaveChangesAsync(); // Saves the new rating

            _logger.LogInformation($"New rating saved. AvaliacaoID: {avaliacao.AvaliacaoID}, EventoID: {avaliacao.EventoID}, Nota: {avaliacao.Nota}");

            var evento = await _context.Evento.FindAsync(avaliacao.EventoID);
            if (evento != null)
            {
                _logger.LogInformation($"Found Evento: {evento.EventoID} (Name: {evento.Nome}) for updating stats.");
                int oldTotalAvaliacoes = evento.TotalAvaliacoes;

                // 1. Update TotalAvaliacoes and save it
                evento.TotalAvaliacoes = await _context.Avaliacao.CountAsync(a => a.EventoID == avaliacao.EventoID);
                _logger.LogInformation($"EventoID: {evento.EventoID} - Recalculated TotalAvaliacoes. Old: {oldTotalAvaliacoes}, New: {evento.TotalAvaliacoes}");
                _context.Entry(evento).State = EntityState.Modified;
                try
                {
                    await _context.SaveChangesAsync(); // Save TotalAvaliacoes update
                    _logger.LogInformation($"EventoID: {evento.EventoID} - Successfully saved TotalAvaliacoes ({evento.TotalAvaliacoes}).");
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, $"EventoID: {evento.EventoID} - Error saving TotalAvaliacoes.");
                    // Return or handle error appropriately
                    return StatusCode(StatusCodes.Status500InternalServerError, "Error updating event statistics (TotalAvaliacoes).");
                }

                // 2. Execute the Stored Procedure
                try
                {
                    _logger.LogInformation($"EventoID: {evento.EventoID} - Attempting to execute sp_AtualizarMediaAvaliacaoEvento.");
                    await _context.Database.ExecuteSqlRawAsync("EXEC dbo.sp_AtualizarMediaAvaliacaoEvento @EventoID = {0}", avaliacao.EventoID);
                    _logger.LogInformation($"EventoID: {evento.EventoID} - Successfully executed sp_AtualizarMediaAvaliacaoEvento.");
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, $"EventoID: {evento.EventoID} - Error executing sp_AtualizarMediaAvaliacaoEvento.");
                    // Return or handle error appropriately
                    return StatusCode(StatusCodes.Status500InternalServerError, "Error updating event statistics (MediaAvaliacoes SP).");
                }

                // 3. Detach and Re-fetch the Evento to get the SP's changes
                try
                {
                    _context.Entry(evento).State = EntityState.Detached; // Detach the current tracked instance
                    _logger.LogInformation($"EventoID: {evento.EventoID} - Detached entity from context.");
                    evento = await _context.Evento.FindAsync(avaliacao.EventoID); // Re-fetch from DB

                    if (evento != null)
                    {
                        _logger.LogInformation($"EventoID: {evento.EventoID} - Re-fetched. DB TotalAvaliacoes: {evento.TotalAvaliacoes}, DB MediaAvaliacoes: {evento.MediaAvaliacoes}");
                    }
                    else
                    {
                        _logger.LogWarning($"EventoID: {avaliacao.EventoID} - Failed to re-fetch event after detaching.");
                    }
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, $"EventoID: {avaliacao.EventoID} - Error detaching/re-fetching Evento."); // Corrected to avaliacao.EventoID for logging if evento is null
                }
            }
            else
            {
                _logger.LogWarning($"Could not find Evento with ID: {avaliacao.EventoID} to update statistics.");
            }

            return CreatedAtAction("GetAvaliacao", new { id = avaliacao.AvaliacaoID }, avaliacao);
        }


        // DELETE: api/Avaliacao/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteAvaliacao(int id)
        {
            var avaliacao = await _context.Avaliacao.FindAsync(id);
            if (avaliacao == null)
            {
                return NotFound();
            }

            _context.Avaliacao.Remove(avaliacao);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool AvaliacaoExists(int id)
        {
            return _context.Avaliacao.Any(e => e.AvaliacaoID == id);
        }
    }
}