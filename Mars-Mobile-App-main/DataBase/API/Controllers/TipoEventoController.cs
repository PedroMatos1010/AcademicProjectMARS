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
    public class TipoEventoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public TipoEventoController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/TipoEvento
        [HttpGet]
        public async Task<ActionResult<IEnumerable<TipoEvento>>> GetTipoEvento()
        {
            return await _context.TipoEvento.ToListAsync();
        }

        // GET: api/TipoEvento/5
        [HttpGet("{id}")]
        public async Task<ActionResult<TipoEvento>> GetTipoEvento(int id)
        {
            var tipoEvento = await _context.TipoEvento.FindAsync(id);

            if (tipoEvento == null)
            {
                return NotFound();
            }

            return tipoEvento;
        }

        // PUT: api/TipoEvento/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutTipoEvento(int id, TipoEvento tipoEvento)
        {
            if (id != tipoEvento.TipoEventoID)
            {
                return BadRequest();
            }

            _context.Entry(tipoEvento).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!TipoEventoExists(id))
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

        // POST: api/TipoEvento
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<TipoEvento>> PostTipoEvento(CriarTipoEventoDto dto)
        {
            var tipoEvento = new TipoEvento
            {
                Nome = dto.Nome,
                Descricao = dto.Descricao
                // Não adicionas Temas nesta fase
            };

            _context.TipoEvento.Add(tipoEvento);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetTipoEvento", new { id = tipoEvento.TipoEventoID }, tipoEvento);
        }


        // DELETE: api/TipoEvento/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteTipoEvento(int id)
        {
            var tipoEvento = await _context.TipoEvento.FindAsync(id);
            if (tipoEvento == null)
            {
                return NotFound();
            }

            _context.TipoEvento.Remove(tipoEvento);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool TipoEventoExists(int id)
        {
            return _context.TipoEvento.Any(e => e.TipoEventoID == id);
        }
    }
}
