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
    public class MetodoPagamentoController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public MetodoPagamentoController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/MetodoPagamento
        [HttpGet]
        public async Task<ActionResult<IEnumerable<MetodoPagamento>>> GetMetodoPagamento()
        {
            return await _context.MetodoPagamento.ToListAsync();
        }

        // GET: api/MetodoPagamento/5
        [HttpGet("{id}")]
        public async Task<ActionResult<MetodoPagamento>> GetMetodoPagamento(int id)
        {
            var metodoPagamento = await _context.MetodoPagamento.FindAsync(id);

            if (metodoPagamento == null)
            {
                return NotFound();
            }

            return metodoPagamento;
        }

        // PUT: api/MetodoPagamento/5
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutMetodoPagamento(int id, MetodoPagamento metodoPagamento)
        {
            if (id != metodoPagamento.MetodoPagamentoID)
            {
                return BadRequest();
            }

            _context.Entry(metodoPagamento).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!MetodoPagamentoExists(id))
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

        // POST: api/MetodoPagamento
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<MetodoPagamento>> PostMetodoPagamento(CriarMetodoPagamentoDto dto)
        {
            var metodoPagamento = new MetodoPagamento
            {
                Nome = dto.Nome,
                Descricao = dto.Descricao
            };

            _context.MetodoPagamento.Add(metodoPagamento);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetMetodoPagamento), new { id = metodoPagamento.MetodoPagamentoID }, metodoPagamento);
        }


        // DELETE: api/MetodoPagamento/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteMetodoPagamento(int id)
        {
            var metodoPagamento = await _context.MetodoPagamento.FindAsync(id);
            if (metodoPagamento == null)
            {
                return NotFound();
            }

            _context.MetodoPagamento.Remove(metodoPagamento);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool MetodoPagamentoExists(int id)
        {
            return _context.MetodoPagamento.Any(e => e.MetodoPagamentoID == id);
        }
    }
}
