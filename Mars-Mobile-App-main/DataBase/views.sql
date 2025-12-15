SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_AvaliacoesComComentarios] AS
SELECT 
    A.AvaliacaoID,
    A.Nota,
    A.DataAvaliacao,
    C.ComentarioID,
    C.Texto AS TextoComentario,
    C.DataComentario,
    U.Nome AS NomeUtilizador,
    U.Email AS EmailUtilizador,
    E.Nome AS NomeEvento,
    E.DataEvento
FROM dbo.Avaliacao A
INNER JOIN dbo.Utilizador U ON A.UtilizadorID = U.UtilizadorID
INNER JOIN dbo.Evento E ON A.EventoID = E.EventoID
LEFT JOIN dbo.Comentario C ON A.UtilizadorID = C.UtilizadorID AND A.EventoID = C.EventoID;
GO

--------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_EventosCompletos] AS
SELECT 
    E.EventoID,
    E.Nome AS NomeEvento,
    E.Descricao,
    E.ImageUrl,
    E.DataEvento,
    E.Duration,
    E.Capacity,
    E.CurrentSubscribers,
    (E.Capacity - E.CurrentSubscribers) AS VagasDisponiveis,
    E.IsPastEvent,
    TE.Nome AS TipoEventoNome,
    TE.Descricao AS TipoEventoDescricao,
    S.LotacaoMaxima AS SalaLotacaoMaxima,
    P.Nome AS PoloNome,
    E.TotalComentarios,
    E.TotalAvaliacoes,
    E.MediaAvaliacoes,
    E.CreatedAt,
    E.UpdatedAt
FROM dbo.Evento E
LEFT JOIN dbo.TipoEvento TE ON E.TipoEventoID = TE.TipoEventoID
LEFT JOIN dbo.Sala S ON E.SalaID = S.SalaID
LEFT JOIN dbo.Polo P ON E.PoloID = P.PoloID;

GO

--------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_InscricoesDetalhe] AS
SELECT 
    I.InscricaoID,
    U.UtilizadorID,
    U.Nome AS NomeUtilizador,
    U.Email AS EmailUtilizador,
    E.EventoID,
    E.Nome AS NomeEvento,
    E.DataEvento,
    I.DataInscricao,
    MP.Nome AS MetodoPagamentoNome,
    I.ValorPago
FROM dbo.Inscricao I
INNER JOIN dbo.Utilizador U ON I.UtilizadorID = U.UtilizadorID
INNER JOIN dbo.Evento E ON I.EventoID = E.EventoID
LEFT JOIN dbo.MetodoPagamento MP ON I.MetodoPagamentoID = MP.MetodoPagamentoID;
GO

-----

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_MediaInscritosPorEvento] AS
SELECT 
    AVG(CAST(E.CurrentSubscribers AS DECIMAL(10, 2))) AS MediaInscritosPorEvento
FROM dbo.Evento E;
GO

--------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_MediaInscritosPorEvento] AS
SELECT 
    AVG(CAST(E.CurrentSubscribers AS DECIMAL(10, 2))) AS MediaInscritosPorEvento
FROM dbo.Evento E;
GO

----------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[vw_OradoresPorEvento] AS
SELECT 
    E.EventoID,
    E.Nome AS NomeEvento,
    E.DataEvento,
    O.OradorID,
    O.Nome AS NomeOrador,
    O.Biografia AS BiografiaOrador,
    O.Email AS EmailOrador
FROM dbo.Evento E
INNER JOIN dbo.OradorEvento OE ON E.EventoID = OE.EventoID
INNER JOIN dbo.Orador O ON OE.OradorID = O.OradorID;
GO
