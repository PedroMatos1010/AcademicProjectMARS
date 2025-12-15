using System;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MarsApp.API.Data;
using MarsApp.API.Models;
using MarsApp.API.DTOs.Subscricao; 
using Microsoft.AspNetCore.Http; 

namespace MarsApp.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SubscricaoCompletaController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public SubscricaoCompletaController(ApplicationDbContext context)
        {
            _context = context;
        }

        [HttpPost("Processar")] // Rota será /api/SubscricaoCompleta/Processar
        public async Task<IActionResult> ProcessarSubscricao([FromBody] ProcessarSubscricaoCompletaDto dto)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            // Iniciar transação
            using var transaction = await _context.Database.BeginTransactionAsync();

            try
            {
                // 1. Obter/Validar Utilizador
                Utilizador utilizador = null;
                if (dto.UtilizadorID.HasValue)
                {
                    utilizador = await _context.Utilizador.FindAsync(dto.UtilizadorID.Value);
                }
                else
                {
                    utilizador = await _context.Utilizador.FirstOrDefaultAsync(u => u.Email == dto.EmailUtilizador);
                }

                if (utilizador == null)
                {
                    await transaction.RollbackAsync();
                    return BadRequest(new { message = $"Utilizador não encontrado com email: {dto.EmailUtilizador} ou ID fornecido." });
                }
                int utilizadorId = utilizador.UtilizadorID;

                // 2. Obter/Validar Evento
                Evento evento = null;
                if (dto.EventoID.HasValue)
                {
                    evento = await _context.Evento.FindAsync(dto.EventoID.Value);
                }
                else
                {
                    evento = await _context.Evento.FirstOrDefaultAsync(e => e.Nome.ToLower() == dto.NomeEvento.ToLower());
                }

                if (evento == null)
                {
                    await transaction.RollbackAsync();
                    return BadRequest(new { message = $"Evento não encontrado com nome: {dto.NomeEvento} ou ID fornecido." });
                }
                int eventoId = evento.EventoID;

                if (evento.CurrentSubscribers >= evento.Capacity)
                {
                    await transaction.RollbackAsync();
                    return BadRequest(new { message = "Evento lotado." });
                }

                // 3. Obter MetodoPagamentoID
                var metodoPagamento = await _context.MetodoPagamento
                                         .FirstOrDefaultAsync(mp => mp.Nome.ToLower() == dto.MetodoPagamentoSelecionado.ToLower());

                int? metodoPagamentoId = null;
                if (dto.StatusPagamento.ToLower() == "concluido")
                {
                    if (metodoPagamento == null)
                    {
                        await transaction.RollbackAsync();
                        return BadRequest(new { message = $"Método de pagamento '{dto.MetodoPagamentoSelecionado}' não encontrado e é obrigatório para pagamento concluído." });
                    }
                    metodoPagamentoId = metodoPagamento.MetodoPagamentoID;
                }
                else if (metodoPagamento != null) // Se status não é concluído mas método foi enviado
                {
                    metodoPagamentoId = metodoPagamento.MetodoPagamentoID;
                }


                // 4. Criar Inscrição
                var inscricao = new Inscricao
                {
                    UtilizadorID = utilizadorId,
                    EventoID = eventoId,
                    MetodoPagamentoID = metodoPagamentoId,
                    ValorPago = (dto.StatusPagamento.ToLower() == "concluido") ? dto.PrecoEvento : 0,
                    DataInscricao = DateTime.UtcNow
                };
                _context.Inscricao.Add(inscricao);
                await _context.SaveChangesAsync();


                Pagamento novoPagamento = null;
                Bilhete novoBilhete = null;

                if (dto.StatusPagamento.ToLower() == "concluido")
                {
                    if (!metodoPagamentoId.HasValue) // Dupla verificação, mas importante
                    {
                        await transaction.RollbackAsync();
                        return BadRequest(new { message = "Erro crítico: Método de pagamento ID nulo para pagamento concluído." });
                    }

                    // 5a. Criar Pagamento
                    novoPagamento = new Pagamento
                    {
                        InscricaoID = inscricao.InscricaoID,
                        MetodoPagamentoID = metodoPagamentoId.Value,
                        Valor = dto.PrecoEvento,
                        DataPagamento = DateTime.UtcNow
                    };
                    _context.Pagamento.Add(novoPagamento);
                    await _context.SaveChangesAsync();

                    // 5b. Criar Bilhete
                    string ticketCode = $"TICKET-{inscricao.InscricaoID}-{DateTime.UtcNow.Ticks}";

                    novoBilhete = new Bilhete
                    {
                        InscricaoID = inscricao.InscricaoID,
                        TicketCode = ticketCode,
                        DataEmissao = DateTime.UtcNow,
                        IsUsed = false,
                        SalaID = evento.SalaID
                    };
                    _context.Bilhete.Add(novoBilhete);
                    await _context.SaveChangesAsync();

                    evento.CurrentSubscribers += 1;
                    _context.Entry(evento).State = EntityState.Modified;
                    await _context.SaveChangesAsync();
                }

                await transaction.CommitAsync();

                return Ok(new
                {
                    message = "Inscrição processada com sucesso!",
                    inscricaoId = inscricao.InscricaoID,
                    utilizadorId = inscricao.UtilizadorID,
                    eventoId = inscricao.EventoID,
                    valorPago = inscricao.ValorPago,
                    metodoPagamentoId = inscricao.MetodoPagamentoID,
                    bilheteId = novoBilhete?.BilheteID,
                    ticketCode = novoBilhete?.TicketCode,
                    statusPagamento = dto.StatusPagamento // Retornar o status para confirmação
                });
            }
            catch (Exception ex)
            {
                await transaction.RollbackAsync();
                Console.WriteLine($"Erro ao processar subscrição: {ex.ToString()}"); // Log completo da excepção
                return StatusCode(StatusCodes.Status500InternalServerError, new { message = "Ocorreu um erro interno ao processar a sua inscrição.", details = ex.Message });
            }
        }
    }
}