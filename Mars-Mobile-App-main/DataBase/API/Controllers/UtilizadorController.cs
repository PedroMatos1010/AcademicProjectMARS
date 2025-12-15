using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MarsApp.API.Data;
using MarsApp.API.Models;
using Microsoft.AspNetCore.Identity;
using MarsApp.API.DTOs;

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UtilizadorController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly IPasswordHasher<Utilizador> _passwordHasher;

        public UtilizadorController(ApplicationDbContext context, IPasswordHasher<Utilizador> passwordHasher)
        {
            _context = context;
            _passwordHasher = passwordHasher;
        }

        // GET: api/Utilizador
        [HttpGet]
        public async Task<ActionResult<IEnumerable<Utilizador>>> GetUtilizador()
        {
            return await _context.Utilizador.ToListAsync();
        }

        // GET: api/Utilizador/5
        [HttpGet("{id}")]
        public async Task<ActionResult<Utilizador>> GetUtilizador(int id)
        {
            var utilizador = await _context.Utilizador
                .Include(u => u.Inscricao)
                    .ThenInclude(i => i.Bilhete)
                .FirstOrDefaultAsync(u => u.UtilizadorID == id);

            if (utilizador == null)
                return NotFound();

            return utilizador;
        }


        // PUT: api/Utilizador/5
        [HttpPut("{id}")]
        public async Task<IActionResult> PutUtilizador(int id, Utilizador utilizador)
        {
            if (id != utilizador.UtilizadorID)
                return BadRequest();

            _context.Entry(utilizador).State = EntityState.Modified;

            try
            {
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!UtilizadorExists(id))
                    return NotFound();
                else
                    throw;
            }

            return NoContent();
        }

        // GET: api/Utilizador/{utilizadorId}/inscrito/{eventoId}
        [HttpGet("{utilizadorId}/inscrito/{eventoId}")]
        public async Task<IActionResult> VerificarInscricao(int utilizadorId, int eventoId)
        {
            var inscricao = await _context.Inscricao
                .FirstOrDefaultAsync(i => i.UtilizadorID == utilizadorId && i.EventoID == eventoId);

            if (inscricao != null)
            {
                return Ok(new { isSubscribed = true, inscricaoId = inscricao.InscricaoID });
            }
            else
            {
                return Ok(new { isSubscribed = false, inscricaoId = (int?)null });
            }
        }


        // POST: api/Utilizador
        [HttpPost]
        public async Task<ActionResult<Utilizador>> PostUtilizador(CriarUtilizadorDto dto)
        {
            if (await _context.Utilizador.AnyAsync(u => u.Email == dto.Email || u.Username == dto.Username))
            {
                return BadRequest("Já existe um utilizador com este email ou username.");
            }

            var novoUtilizador = new Utilizador
            {
                Nome = dto.Nome,
                Email = dto.Email,
                Username = dto.Username,
                Phone = dto.Phone,
                NIF = dto.NIF,
                Sexo = dto.Sexo,
            };

            novoUtilizador.PasswordHash = _passwordHasher.HashPassword(novoUtilizador, dto.Password);

            _context.Utilizador.Add(novoUtilizador);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetUtilizador), new { id = novoUtilizador.UtilizadorID }, new
            {
                novoUtilizador.UtilizadorID,
                novoUtilizador.Nome,
                novoUtilizador.Email,
                novoUtilizador.Username,
                novoUtilizador.Phone,
                novoUtilizador.NIF,
                novoUtilizador.Sexo,
                novoUtilizador.IsAdmin
            });
        }

        // POST: api/Utilizador/login
        [HttpPost("login")]
        public async Task<IActionResult> Login(LoginDto dto)
        {
            var utilizador = await _context.Utilizador
                .SingleOrDefaultAsync(u => u.Email == dto.Username || u.Username == dto.Username);

            if (utilizador == null)
                return Unauthorized("Email ou password inválidos.");

            var resultado = _passwordHasher.VerifyHashedPassword(utilizador, utilizador.PasswordHash, dto.Password);

            if (resultado == PasswordVerificationResult.Failed)
                return Unauthorized("Email ou password inválidos.");

            return Ok(new
            {
                utilizador.UtilizadorID,
                utilizador.Nome,
                utilizador.Email,
                utilizador.Username,
                utilizador.Phone,
                utilizador.NIF,
                utilizador.Sexo,
                utilizador.IsAdmin
            });
        }

        // DELETE: api/Utilizador/5
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteUtilizador(int id)
        {
            var utilizador = await _context.Utilizador.FindAsync(id);
            if (utilizador == null)
                return NotFound();

            _context.Utilizador.Remove(utilizador);
            await _context.SaveChangesAsync();

            return NoContent();
        }

        private bool UtilizadorExists(int id)
        {
            return _context.Utilizador.Any(e => e.UtilizadorID == id);
        }
    }
}