using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MarsApp.API.Data;
using MarsApp.API.Models;
using MarsApp.API.DTOs;

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ComentarioController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ComentarioController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Comentario
        [HttpGet]
        public async Task<ActionResult<IEnumerable<ComentarioDto>>> GetComentario()
        {
            var comentarios = await _context.Comentario
                .Select(c => new ComentarioDto
                {
                    ComentarioID = c.ComentarioID,
                    Texto = c.Texto,
                    DataComentario = c.DataComentario,
                    UtilizadorID = c.UtilizadorID,
                    EventoID = c.EventoID
                })
                .ToListAsync();

            return Ok(comentarios);
        }

        // GET: api/Comentario/5
        [HttpGet("{id}")]
        public async Task<ActionResult<ComentarioDto>> GetComentario(int id)
        {
            var comentario = await _context.Comentario
                .Where(c => c.ComentarioID == id)
                .Select(c => new ComentarioDto
                {
                    ComentarioID = c.ComentarioID,
                    Texto = c.Texto,
                    DataComentario = c.DataComentario,
                    UtilizadorID = c.UtilizadorID,
                    EventoID = c.EventoID
                })
                .FirstOrDefaultAsync();

            if (comentario == null)
            {
                return NotFound();
            }

            return Ok(comentario);
        }

        // POST: api/Comentario
        [HttpPost]
        public async Task<ActionResult<ComentarioDto>> PostComentario(ComentarioCreateDto dto)
        {
            var utilizador = await _context.Utilizador.FindAsync(dto.UtilizadorID);
            var evento = await _context.Evento.FindAsync(dto.EventoID);

            if (utilizador == null || evento == null)
            {
                return BadRequest("Utilizador ou Evento não encontrado.");
            }

            var comentario = new Comentario
            {
                Texto = dto.Texto,
                DataComentario = dto.DataComentario ?? DateTime.UtcNow,
                UtilizadorID = dto.UtilizadorID,
                EventoID = dto.EventoID
            };

            _context.Comentario.Add(comentario);
            await _context.SaveChangesAsync();

            // Atualiza o total de comentários do evento
            evento.TotalComentarios = await _context.Comentario
                .CountAsync(c => c.EventoID == evento.EventoID);

            await _context.SaveChangesAsync();

            var comentarioDto = new ComentarioDto
            {
                ComentarioID = comentario.ComentarioID,
                Texto = comentario.Texto,
                DataComentario = comentario.DataComentario,
                UtilizadorID = comentario.UtilizadorID,
                EventoID = comentario.EventoID
            };

            return CreatedAtAction(nameof(GetComentario), new { id = comentario.ComentarioID }, comentarioDto);
        }

        // PUT: api/Comentario/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutComentario(int id, ComentarioCreateDto dto)
        {
            if (id != dto.ComentarioID)
            {
                return BadRequest("ID do comentário inválido.");
            }

            var comentario = await _context.Comentario.FindAsync(id);
            if (comentario == null)
            {
                return NotFound();
            }

            comentario.Texto = dto.Texto;
            comentario.DataComentario = dto.DataComentario ?? comentario.DataComentario;
            comentario.UtilizadorID = dto.UtilizadorID;
            comentario.EventoID = dto.EventoID;

            _context.Entry(comentario).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!ComentarioExists(id))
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

        // DELETE: api/Comentario/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteComentario(int id)
        {
            var comentario = await _context.Comentario.FindAsync(id);
            if (comentario == null)
            {
                return NotFound();
            }

            int eventoId = comentario.EventoID;

            _context.Comentario.Remove(comentario);
            await _context.SaveChangesAsync();

            // Atualiza o total de comentários do evento após remoção
            var evento = await _context.Evento.FindAsync(eventoId);
            if (evento != null)
            {
                evento.TotalComentarios = await _context.Comentario
                    .CountAsync(c => c.EventoID == eventoId);
                await _context.SaveChangesAsync();
            }

            return NoContent();
        }

        private bool ComentarioExists(int id)
        {
            return _context.Comentario.Any(e => e.ComentarioID == id);
        }
    }
}
