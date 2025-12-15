using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MarsApp.API.Data;
using MarsApp.API.Models;

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class OradorEventoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public OradorEventoController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/OradorEvento
        [HttpGet]
        public async Task<ActionResult<IEnumerable<OradorEvento>>> GetOradorEvento()
        {
            return await _context.OradorEvento.ToListAsync();
        }

        // GET: api/OradorEvento/5
        [HttpGet("{id}")]
        public async Task<ActionResult<OradorEvento>> GetOradorEvento(int id)
        {
            var oradorEvento = await _context.OradorEvento.FindAsync(id);

            if (oradorEvento == null)
            {
                return NotFound();
            }

            return oradorEvento;
        }

        // PUT: api/OradorEvento/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutOradorEvento(int id, OradorEvento oradorEvento)
        {
            if (id != oradorEvento.OradorID)
            {
                return BadRequest();
            }

            _context.Entry(oradorEvento).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!OradorEventoExists(id))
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

        // POST: api/OradorEvento
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<OradorEvento>> PostOradorEvento(OradorEvento oradorEvento)
        {
            _context.OradorEvento.Add(oradorEvento);
            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateException)
            {
                if (OradorEventoExists(oradorEvento.OradorID))
                {
                    return Conflict();
                }
                else
                {
                    throw;
                }
            }

            return CreatedAtAction("GetOradorEvento", new { id = oradorEvento.OradorID }, oradorEvento);
        }

        // DELETE: api/OradorEvento/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteOradorEvento(int id)
        {
            var oradorEvento = await _context.OradorEvento.FindAsync(id);
            if (oradorEvento == null)
            {
                return NotFound();
            }

            _context.OradorEvento.Remove(oradorEvento);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool OradorEventoExists(int id)
        {
            return _context.OradorEvento.Any(e => e.OradorID == id);
        }
    }
}
