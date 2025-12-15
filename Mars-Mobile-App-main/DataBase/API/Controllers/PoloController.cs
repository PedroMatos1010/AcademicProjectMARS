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
    public class PoloController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public PoloController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Polo
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Polo>>> GetPolos()
        {
            return await _context.Polo.ToListAsync();
        }

        // GET: api/Polo/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Polo>> GetPolo(int id)
        {
            var polo = await _context.Polo.FindAsync(id);

            if (polo == null)
            {
                return NotFound();
            }

            return polo;
        }

        // PUT: api/Polo/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutPolo(int id, Polo polo)
        {
            if (id != polo.PoloID)
            {
                return BadRequest();
            }

            _context.Entry(polo).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!PoloExists(id))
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

        // POST: api/Polo
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<Polo>> PostPolo(CriarPoloDto dto)
        {
            var novoPolo = new Polo
            {
                Nome = dto.Nome,
            };

            _context.Polo.Add(novoPolo);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetPolo", new { id = novoPolo.PoloID }, novoPolo);
        }


        // DELETE: api/Polo/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeletePolo(int id)
        {
            var polo = await _context.Polo.FindAsync(id);
            if (polo == null)
            {
                return NotFound();
            }

            _context.Polo.Remove(polo);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool PoloExists(int id)
        {
            return _context.Polo.Any(e => e.PoloID == id);
        }
    }
}
