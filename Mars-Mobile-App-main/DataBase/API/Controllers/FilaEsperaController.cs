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

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class FilaEsperaController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public FilaEsperaController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/FilaEspera
        [HttpGet]
        public async Task<ActionResult<IEnumerable<FilaEspera>>> GetFilaEspera()
        {
            return await _context.FilaEspera.ToListAsync();
        }

        // GET: api/FilaEspera/5
        [HttpGet("{id}")]
        public async Task<ActionResult<FilaEspera>> GetFilaEspera(int id)
        {
            var filaEspera = await _context.FilaEspera.FindAsync(id);

            if (filaEspera == null)
            {
                return NotFound();
            }

            return filaEspera;
        }

        // PUT: api/FilaEspera/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutFilaEspera(int id, FilaEspera filaEspera)
        {
            if (id != filaEspera.FilaEsperaID)
            {
                return BadRequest();
            }

            _context.Entry(filaEspera).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!FilaEsperaExists(id))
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

        // POST: api/FilaEspera
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        // POST: api/FilaEspera
        [HttpPost]
        public async Task<ActionResult<FilaEspera>> PostFilaEspera(CriarFilaEsperaDto dto)
        {
            var evento = await _context.Evento.FindAsync(dto.EventoID);
            if (evento == null)
                return NotFound("Evento não encontrado.");

            var jaNaFila = await _context.FilaEspera
                .AnyAsync(f => f.EventoID == dto.EventoID && f.UtilizadorID == dto.UtilizadorID);
            if (jaNaFila)
                return Conflict("Utilizador já está na fila de espera.");

            var inscritos = await _context.Inscricao
                .CountAsync(i => i.EventoID == dto.EventoID);

            if (inscritos < evento.Capacity)
            {
                var novaInscricao = new Inscricao
                {
                    UtilizadorID = dto.UtilizadorID,
                    EventoID = dto.EventoID,
                    DataInscricao = DateTime.Now
                };

                _context.Inscricao.Add(novaInscricao);
                await _context.SaveChangesAsync();

                return Ok("Inscrição feita diretamente (havia vaga).");
            }

            var ordem = await _context.FilaEspera
                .CountAsync(f => f.EventoID == dto.EventoID) + 1;

            var fila = new FilaEspera
            {
                UtilizadorID = dto.UtilizadorID,
                EventoID = dto.EventoID,
                OrdemFila = ordem,
                DataEntradaFila = DateTime.Now
            };

            _context.FilaEspera.Add(fila);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetFilaEspera), new { id = fila.FilaEsperaID }, fila);
        }




        // DELETE: api/FilaEspera/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteFilaEspera(int id)
        {
            var filaEspera = await _context.FilaEspera.FindAsync(id);
            if (filaEspera == null)
            {
                return NotFound();
            }

            _context.FilaEspera.Remove(filaEspera);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool FilaEsperaExists(int id)
        {
            return _context.FilaEspera.Any(e => e.FilaEsperaID == id);
        }
    }
}
