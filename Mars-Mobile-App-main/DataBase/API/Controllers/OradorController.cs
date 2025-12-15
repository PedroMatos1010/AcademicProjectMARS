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
    public class OradorController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public OradorController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Orador
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Orador>>> GetOradores()
        {
            return await _context.Orador.ToListAsync();
        }

        // GET: api/Orador/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Orador>> GetOrador(int id)
        {
            var orador = await _context.Orador.FindAsync(id);

            if (orador == null)
            {
                return NotFound();
            }

            return orador;
        }

        // PUT: api/Orador/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutOrador(int id, Orador orador)
        {
            if (id != orador.OradorID)
            {
                return BadRequest();
            }

            _context.Entry(orador).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!OradorExists(id))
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

        // POST: api/Orador
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<Orador>> PostOrador(Orador orador)
        {
            _context.Orador.Add(orador);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetOrador", new { id = orador.OradorID }, orador);
        }

        // DELETE: api/Orador/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteOrador(int id)
        {
            var orador = await _context.Orador.FindAsync(id);
            if (orador == null)
            {
                return NotFound();
            }

            _context.Orador.Remove(orador);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool OradorExists(int id)
        {
            return _context.Orador.Any(e => e.OradorID == id);
        }
    }
}
