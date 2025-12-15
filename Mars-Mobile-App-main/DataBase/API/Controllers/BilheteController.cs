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
    public class BilheteController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public BilheteController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Bilhete
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Bilhete>>> GetBilhete()
        {
            return await _context.Bilhete
                .Include(b => b.Sala)
                .Include(b => b.Inscricao)
                .ToListAsync();
        }


        // GET: api/Bilhete/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Bilhete>> GetBilhete(int id)
        {
            var bilhete = await _context.Bilhete.FindAsync(id);

            if (bilhete == null)
            {
                return NotFound();
            }

            return bilhete;
        }

        // GET: api/Bilhete/UserTickets/5
        [HttpGet("UserTickets/{userId}")]
        public async Task<ActionResult<IEnumerable<BilheteEventoDto>>> GetUserTickets(int userId)
        {
            var bilhetes = await _context.Inscricao
                .Where(i => i.UtilizadorID == userId && i.Bilhete != null)
                .Include(i => i.Bilhete) 
                .Include(i => i.Evento)
                .Select(i => new BilheteEventoDto
                {
                    BilheteID = i.Bilhete.BilheteID,
                    NomeEvento = i.Evento.Nome,
                    DataEvento = i.Evento.DataEvento,
                    Duracao = i.Evento.Duration,
                    ImageUrlEvento = i.Evento.ImageUrl,
                    DescricaoEvento = i.Evento.Descricao
                })
                .ToListAsync();

            if (!bilhetes.Any())
            {
                return NotFound("Nenhum bilhete encontrado para este utilizador.");
            }

            return Ok(bilhetes);
        }




        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPut("{id}")]
        public async Task<IActionResult> PutBilhete(int id, Bilhete bilhete)
        {
            if (id != bilhete.BilheteID)
            {
                return BadRequest();
            }

            _context.Entry(bilhete).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!BilheteExists(id))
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

        // POST: api/Bilhete
        // To protect from overposting attacks, see https://go.microsoft.com/fwlink/?linkid=2123754
        [HttpPost]
        public async Task<ActionResult<Bilhete>> PostBilhete(Bilhete bilhete)
        {
            // Verificar se a inscrição existe
            var inscricao = await _context.Inscricao.FindAsync(bilhete.InscricaoID);
            if (inscricao == null)
            {
                return BadRequest("Inscrição inválida.");
            }

            // Verificar se a inscrição tem pelo menos um pagamento
            bool pagamentoExiste = await _context.Pagamento.AnyAsync(p => p.InscricaoID == bilhete.InscricaoID);

            if (!pagamentoExiste)
            {
                return BadRequest("Não é possível emitir bilhete: inscrição não está paga.");
            }

            // Se passou as verificações, adiciona o bilhete
            _context.Bilhete.Add(bilhete);
            await _context.SaveChangesAsync();

            return CreatedAtAction("GetBilhete", new { id = bilhete.BilheteID }, bilhete);
        }


        // DELETE: api/Bilhete/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteBilhete(int id)
        {
            var bilhete = await _context.Bilhete.FindAsync(id);
            if (bilhete == null)
            {
                return NotFound();
            }

            _context.Bilhete.Remove(bilhete);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool BilheteExists(int id)
        {
            return _context.Bilhete.Any(e => e.BilheteID == id);
        }
    }
}
