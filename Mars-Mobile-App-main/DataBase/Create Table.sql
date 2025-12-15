CREATE TABLE [dbo].[Avaliacao] (
    [AvaliacaoID]   INT      IDENTITY (1, 1) NOT NULL,
    [UtilizadorID]  INT      NOT NULL,
    [EventoID]      INT      NOT NULL,
    [Nota]          INT      NOT NULL,
    [DataAvaliacao] DATETIME DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([AvaliacaoID] ASC),
    CHECK ([Nota]>=(1) AND [Nota]<=(5)),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]),
    UNIQUE NONCLUSTERED ([UtilizadorID] ASC, [EventoID] ASC)
);


GO
CREATE NONCLUSTERED INDEX [IX_Avaliacao_UtilizadorID]
    ON [dbo].[Avaliacao]([UtilizadorID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Avaliacao_EventoID]
    ON [dbo].[Avaliacao]([EventoID] ASC);

-----

CREATE TABLE [dbo].[Comentario] (
    [ComentarioID]   INT            IDENTITY (1, 1) NOT NULL,
    [UtilizadorID]   INT            NOT NULL,
    [EventoID]       INT            NOT NULL,
    [Texto]          NVARCHAR (MAX) NOT NULL,
    [DataComentario] DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([ComentarioID] ASC),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID])
);


GO
CREATE NONCLUSTERED INDEX [IX_Comentario_UtilizadorID]
    ON [dbo].[Comentario]([UtilizadorID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Comentario_EventoID]
    ON [dbo].[Comentario]([EventoID] ASC);

---------

CREATE TABLE [dbo].[Evento] (
    [EventoID]           INT            IDENTITY (1, 1) NOT NULL,
    [Nome]               NVARCHAR (255) NOT NULL,
    [Descricao]          NVARCHAR (MAX) NULL,
    [ImageUrl]           NVARCHAR (MAX) NULL,
    [DataEvento]         DATETIME       NOT NULL,
    [Duration]           NVARCHAR (50)  NOT NULL,
    [Capacity]           INT            NOT NULL,
    [CurrentSubscribers] INT            DEFAULT ((0)) NULL,
    [IsPastEvent]        BIT            DEFAULT ((0)) NULL,
    [TipoEventoID]       INT            NULL,
    [SalaID]             INT            NULL,
    [PoloID]             INT            NULL,
    [CreatedAt]          DATETIME       DEFAULT (getdate()) NULL,
    [UpdatedAt]          DATETIME       DEFAULT (getdate()) NULL,
    [TotalComentarios]   INT            DEFAULT ((0)) NOT NULL,
    [TotalAvaliacoes]    INT            DEFAULT ((0)) NOT NULL,
    [MediaAvaliacoes]    FLOAT (53)     DEFAULT ((0)) NOT NULL,
    [Preco]              DECIMAL (8, 2) NULL,
    PRIMARY KEY CLUSTERED ([EventoID] ASC),
    FOREIGN KEY ([PoloID]) REFERENCES [dbo].[Polo] ([PoloID]),
    FOREIGN KEY ([SalaID]) REFERENCES [dbo].[Sala] ([SalaID]),
    FOREIGN KEY ([TipoEventoID]) REFERENCES [dbo].[TipoEvento] ([TipoEventoID])
);


GO
CREATE NONCLUSTERED INDEX [IX_Evento_SalaID]
    ON [dbo].[Evento]([SalaID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Evento_DataEvento]
    ON [dbo].[Evento]([DataEvento] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Evento_TipoEventoID]
    ON [dbo].[Evento]([TipoEventoID] ASC);

---------

CREATE TABLE [dbo].[FilaEspera] (
    [FilaEsperaID]    INT      IDENTITY (1, 1) NOT NULL,
    [UtilizadorID]    INT      NOT NULL,
    [EventoID]        INT      NOT NULL,
    [OrdemFila]       INT      NOT NULL,
    [DataEntradaFila] DATETIME DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([FilaEsperaID] ASC),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID])
);


GO
CREATE TRIGGER trg_FilaEspera_Remove
ON dbo.FilaEspera
AFTER DELETE
AS
BEGIN
    DECLARE @EventoID INT;
    DECLARE @UtilizadorID INT;

    SELECT TOP 1 @EventoID = EventoID, @UtilizadorID = UtilizadorID
    FROM deleted;

    DECLARE @Capacidade INT = (SELECT Capacity FROM Evento WHERE EventoID = @EventoID);
    DECLARE @Inscritos INT = (SELECT COUNT(*) FROM Inscricao WHERE EventoID = @EventoID);

    IF @Inscritos < @Capacidade
    BEGIN
        INSERT INTO Inscricao (UtilizadorID, EventoID)
        VALUES (@UtilizadorID, @EventoID);
    END
END;

-------

CREATE TABLE [dbo].[Inscricao] (
    [InscricaoID]       INT             IDENTITY (1, 1) NOT NULL,
    [UtilizadorID]      INT             NOT NULL,
    [EventoID]          INT             NOT NULL,
    [MetodoPagamentoID] INT             NULL,
    [ValorPago]         DECIMAL (10, 2) NULL,
    [DataInscricao]     DATETIME        DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([InscricaoID] ASC),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([MetodoPagamentoID]) REFERENCES [dbo].[MetodoPagamento] ([MetodoPagamentoID]),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID])
);


GO
CREATE NONCLUSTERED INDEX [IX_Inscricao_EventoID]
    ON [dbo].[Inscricao]([EventoID] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Inscricao_UtilizadorID]
    ON [dbo].[Inscricao]([UtilizadorID] ASC);

--------

CREATE TABLE [dbo].[MetodoPagamento] (
    [MetodoPagamentoID] INT            IDENTITY (1, 1) NOT NULL,
    [Nome]              NVARCHAR (40)  NOT NULL,
    [Descricao]         NVARCHAR (200) NOT NULL,
    PRIMARY KEY CLUSTERED ([MetodoPagamentoID] ASC)
);

-------

CREATE TABLE [dbo].[Orador] (
    [OradorID]  INT            IDENTITY (1, 1) NOT NULL,
    [Nome]      NVARCHAR (250) NOT NULL,
    [Biografia] NVARCHAR (500) NOT NULL,
    [Idade]     INT            NOT NULL,
    [Email]     NVARCHAR (100) NOT NULL,
    PRIMARY KEY CLUSTERED ([OradorID] ASC)
);

-------

CREATE TABLE [dbo].[OradorEvento] (
    [OradorID] INT NOT NULL,
    [EventoID] INT NOT NULL,
    PRIMARY KEY CLUSTERED ([OradorID] ASC, [EventoID] ASC),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([OradorID]) REFERENCES [dbo].[Orador] ([OradorID])
);

----

CREATE TABLE [dbo].[Pagamento] (
    [PagamentoID]       INT             IDENTITY (1, 1) NOT NULL,
    [InscricaoID]       INT             NOT NULL,
    [MetodoPagamentoID] INT             NULL,
    [Valor]             DECIMAL (10, 2) NOT NULL,
    [DataPagamento]     DATETIME        DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([PagamentoID] ASC),
    FOREIGN KEY ([InscricaoID]) REFERENCES [dbo].[Inscricao] ([InscricaoID]),
    FOREIGN KEY ([MetodoPagamentoID]) REFERENCES [dbo].[MetodoPagamento] ([MetodoPagamentoID])
);

------

CREATE TABLE [dbo].[Polo] (
    [PoloID] INT           IDENTITY (1, 1) NOT NULL,
    [Nome]   NVARCHAR (40) NOT NULL,
    PRIMARY KEY CLUSTERED ([PoloID] ASC)
);

-------

CREATE TABLE [dbo].[Sala] (
    [SalaID]        INT IDENTITY (1, 1) NOT NULL,
    [LotacaoMaxima] INT NOT NULL,
    [PoloID]        INT NULL,
    PRIMARY KEY CLUSTERED ([SalaID] ASC),
    FOREIGN KEY ([PoloID]) REFERENCES [dbo].[Polo] ([PoloID])
);

---------

CREATE TABLE [dbo].[Temas] (
    [EventoID]     INT NOT NULL,
    [TipoEventoID] INT NOT NULL,
    PRIMARY KEY CLUSTERED ([EventoID] ASC, [TipoEventoID] ASC),
    FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]),
    FOREIGN KEY ([TipoEventoID]) REFERENCES [dbo].[TipoEvento] ([TipoEventoID])
);

-------

CREATE TABLE [dbo].[TipoEvento] (
    [TipoEventoID] INT            IDENTITY (1, 1) NOT NULL,
    [Nome]         NVARCHAR (40)  NOT NULL,
    [Descricao]    NVARCHAR (200) NOT NULL,
    PRIMARY KEY CLUSTERED ([TipoEventoID] ASC)
);

-------

CREATE TABLE [dbo].[Utilizador] (
    [UtilizadorID] INT            IDENTITY (1, 1) NOT NULL,
    [Nome]         NVARCHAR (250) NOT NULL,
    [Email]        NVARCHAR (255) NOT NULL,
    [Username]     NVARCHAR (50)  NOT NULL,
    [Phone]        NVARCHAR (20)  NULL,
    [NIF]          NVARCHAR (9)   NOT NULL,
    [PasswordHash] NVARCHAR (255) NOT NULL,
    [IsAdmin]      BIT            DEFAULT ((0)) NULL,
    [Sexo]         NVARCHAR (1)   NULL,
    PRIMARY KEY CLUSTERED ([UtilizadorID] ASC),
    UNIQUE NONCLUSTERED ([Email] ASC),
    UNIQUE NONCLUSTERED ([NIF] ASC),
    UNIQUE NONCLUSTERED ([Username] ASC)
);


GO
CREATE TRIGGER trg_BloquearDeleteUtilizador
ON dbo.Utilizador
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM deleted d
        WHERE EXISTS (
            SELECT 1 FROM Inscricao i WHERE i.UtilizadorID = d.UtilizadorID
        )
        OR EXISTS (
            SELECT 1 FROM Pagamento p 
            JOIN Inscricao i ON p.InscricaoID = i.InscricaoID
            WHERE i.UtilizadorID = d.UtilizadorID
        )
    )
    BEGIN
        RAISERROR('Não é possível eliminar utilizador com inscrições ou pagamentos pendentes.', 16, 1);
        ROLLBACK;
    END
    ELSE
    BEGIN
        DELETE FROM Utilizador WHERE UtilizadorID IN (SELECT UtilizadorID FROM deleted);
    END
END;
GO
CREATE NONCLUSTERED INDEX [IX_Utilizador_Username]
    ON [dbo].[Utilizador]([Username] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Utilizador_Email]
    ON [dbo].[Utilizador]([Email] ASC);


GO
CREATE NONCLUSTERED INDEX [IX_Utilizador_NIF]
    ON [dbo].[Utilizador]([NIF] ASC);



GO

-- Table for storing archived/unsubscribed inscriptions
CREATE TABLE [dbo].[ArchivedInscricoes] (
    [ArchivedInscricaoID]   INT             IDENTITY (1, 1) NOT NULL,
    [OriginalInscricaoID]   INT             NOT NULL, -- The ID from the original Inscricao table
    [UtilizadorID]          INT             NOT NULL,
    [EventoID]              INT             NOT NULL,
    [MetodoPagamentoID]     INT             NULL,
    [ValorPago]             DECIMAL (10, 2) NULL,
    [DataInscricao]         DATETIME        NOT NULL, -- Original inscription date
    [DataArquivacao]        DATETIME        DEFAULT (getdate()) NOT NULL, -- Date of unsubscription/archival
    [ArquivadoPorUtilizadorID] INT          NULL, -- ID of the user who performed the unsubscription (can be self or an admin)
    PRIMARY KEY CLUSTERED ([ArchivedInscricaoID] ASC),
    -- FOREIGN KEY ([EventoID]) REFERENCES [dbo].[Evento] ([EventoID]), -- Removed to allow original Evento to be deleted after archival. EventoID here is for historical reference.
    FOREIGN KEY ([MetodoPagamentoID]) REFERENCES [dbo].[MetodoPagamento] ([MetodoPagamentoID]),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]),
    FOREIGN KEY ([ArquivadoPorUtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) -- Optional: if an admin can unsubscribe a user
);

GO
CREATE NONCLUSTERED INDEX [IX_ArchivedInscricoes_OriginalInscricaoID]
    ON [dbo].[ArchivedInscricoes]([OriginalInscricaoID] ASC);

GO
CREATE NONCLUSTERED INDEX [IX_ArchivedInscricoes_UtilizadorID]
    ON [dbo].[ArchivedInscricoes]([UtilizadorID] ASC);

GO
CREATE NONCLUSTERED INDEX [IX_ArchivedInscricoes_EventoID]
    ON [dbo].[ArchivedInscricoes]([EventoID] ASC);
GO

-- Table for storing archived Bilhetes (Tickets)
CREATE TABLE [dbo].[ArchivedBilhetes] (
    [ArchivedBilheteID]        INT            IDENTITY (1, 1) NOT NULL,
    [OriginalBilheteID]        INT            NOT NULL, -- The ID from the original Bilhete table
    [OriginalInscricaoID]      INT            NOT NULL, -- The InscricaoID from the original Bilhete
    [TicketCode]               NVARCHAR(MAX)  NULL,     -- Assuming TicketCode can be a reasonable length, adjust if it's fixed/shorter
    [SalaID]                   INT            NULL,
    [DataEmissao]              DATETIME       NOT NULL,
    [IsUsed]                   BIT            NOT NULL,
    [DataArquivacao]           DATETIME       DEFAULT (getdate()) NOT NULL,
    [ArquivadoPorUtilizadorID]  INT            NULL,     -- User who initiated the action leading to this archival (likely via Inscricao)
    PRIMARY KEY CLUSTERED ([ArchivedBilheteID] ASC),
    FOREIGN KEY ([SalaID]) REFERENCES [dbo].[Sala] ([SalaID]) ON DELETE SET NULL, -- Set SalaID to NULL if Sala is deleted. Or use RESTRICT.
    FOREIGN KEY ([ArquivadoPorUtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) ON DELETE SET NULL -- Set to NULL if archiving user is deleted
);

GO
CREATE NONCLUSTERED INDEX [IX_ArchivedBilhetes_OriginalBilheteID]
    ON [dbo].[ArchivedBilhetes]([OriginalBilheteID] ASC);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedBilhetes_OriginalInscricaoID]
    ON [dbo].[ArchivedBilhetes]([OriginalInscricaoID] ASC);
GO

-- Table for storing archived Pagamentos (Payments)
CREATE TABLE [dbo].[ArchivedPagamentos] (
    [ArchivedPagamentoID]      INT             IDENTITY (1, 1) NOT NULL,
    [OriginalPagamentoID]      INT             NOT NULL, -- The ID from the original Pagamento table
    [OriginalInscricaoID]      INT             NOT NULL, -- The InscricaoID from the original Pagamento
    [MetodoPagamentoID]        INT             NULL,
    [Valor]                    DECIMAL (10, 2) NOT NULL, -- Assuming same precision as ValorPago in Inscricao
    [DataPagamento]            DATETIME        NOT NULL,
    [DataArquivacao]           DATETIME        DEFAULT (getdate()) NOT NULL,
    [ArquivadoPorUtilizadorID]  INT             NULL,     -- User who initiated the action leading to this archival
    PRIMARY KEY CLUSTERED ([ArchivedPagamentoID] ASC),
    FOREIGN KEY ([MetodoPagamentoID]) REFERENCES [dbo].[MetodoPagamento] ([MetodoPagamentoID]) ON DELETE SET NULL, -- Or RESTRICT
    FOREIGN KEY ([ArquivadoPorUtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) ON DELETE SET NULL
);

GO
CREATE NONCLUSTERED INDEX [IX_ArchivedPagamentos_OriginalPagamentoID]
    ON [dbo].[ArchivedPagamentos]([OriginalPagamentoID] ASC);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedPagamentos_OriginalInscricaoID]
    ON [dbo].[ArchivedPagamentos]([OriginalInscricaoID] ASC);
GO

-- Table for storing archived Eventos
CREATE TABLE [dbo].[ArchivedEventos] (
    [ArchivedEventoID]         INT            IDENTITY (1, 1) NOT NULL,
    [OriginalEventoID]         INT            NOT NULL,
    [Nome]                     NVARCHAR (255) NOT NULL,
    [Descricao]                NVARCHAR (MAX) NULL,
    [ImageUrl]                 NVARCHAR (MAX) NULL,
    [DataEvento]               DATETIME       NOT NULL,
    [Duration]                 NVARCHAR (50)  NOT NULL,
    [Capacity]                 INT            NOT NULL,
    [OriginalCurrentSubscribers] INT          NULL, -- Value at time of archival
    [OriginalIsPastEvent]      BIT            NULL, -- Value at time of archival (should be false if deletable by this process)
    [TipoEventoID]             INT            NULL,
    [SalaID]                   INT            NULL,
    [PoloID]                   INT            NULL,
    [OriginalCreatedAt]        DATETIME       NULL,
    [OriginalUpdatedAt]        DATETIME       NULL,
    [OriginalTotalComentarios] INT            NOT NULL,
    [OriginalTotalAvaliacoes]  INT            NOT NULL,
    [OriginalMediaAvaliacoes]  FLOAT (53)     NOT NULL,
    [Preco]                    DECIMAL (8, 2) NULL,
    [DataArquivacao]           DATETIME       DEFAULT (getdate()) NOT NULL,
    [ArquivadoPorUtilizadorID]  INT            NULL, -- Admin user who performed the action
    PRIMARY KEY CLUSTERED ([ArchivedEventoID] ASC),
    FOREIGN KEY ([TipoEventoID]) REFERENCES [dbo].[TipoEvento] ([TipoEventoID]) ON DELETE SET NULL,
    FOREIGN KEY ([SalaID]) REFERENCES [dbo].[Sala] ([SalaID]) ON DELETE SET NULL,
    FOREIGN KEY ([PoloID]) REFERENCES [dbo].[Polo] ([PoloID]) ON DELETE SET NULL,
    FOREIGN KEY ([ArquivadoPorUtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) ON DELETE SET NULL
);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedEventos_OriginalEventoID]
    ON [dbo].[ArchivedEventos]([OriginalEventoID] ASC);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedEventos_ArquivadoPorUtilizadorID]
    ON [dbo].[ArchivedEventos]([ArquivadoPorUtilizadorID] ASC);
GO

-- Table for storing archived Comentarios
CREATE TABLE [dbo].[ArchivedComentarios] (
    [ArchivedComentarioID]     INT            IDENTITY (1, 1) NOT NULL,
    [OriginalComentarioID]     INT            NOT NULL,
    [OriginalEventoID]         INT            NOT NULL, -- Reference to the OriginalEventoID
    [UtilizadorID]             INT            NOT NULL,
    [Texto]                    NVARCHAR (MAX) NOT NULL,
    [DataComentario]           DATETIME       NOT NULL,
    [DataArquivacao]           DATETIME       DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([ArchivedComentarioID] ASC),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) ON DELETE NO ACTION -- Commenter should exist
);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedComentarios_OriginalEventoID]
    ON [dbo].[ArchivedComentarios]([OriginalEventoID] ASC);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedComentarios_UtilizadorID]
    ON [dbo].[ArchivedComentarios]([UtilizadorID] ASC);
GO

-- Table for storing archived Avaliacoes
CREATE TABLE [dbo].[ArchivedAvaliacoes] (
    [ArchivedAvaliacaoID]      INT            IDENTITY (1, 1) NOT NULL,
    [OriginalAvaliacaoID]      INT            NOT NULL,
    [OriginalEventoID]         INT            NOT NULL, -- Reference to the OriginalEventoID
    [UtilizadorID]             INT            NOT NULL,
    [Nota]                     INT            NOT NULL,
    [DataAvaliacao]            DATETIME       NOT NULL,
    [DataArquivacao]           DATETIME       DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([ArchivedAvaliacaoID] ASC),
    CHECK ([Nota]>=(1) AND [Nota]<=(5)),
    FOREIGN KEY ([UtilizadorID]) REFERENCES [dbo].[Utilizador] ([UtilizadorID]) ON DELETE NO ACTION -- Rater should exist
);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedAvaliacoes_OriginalEventoID]
    ON [dbo].[ArchivedAvaliacoes]([OriginalEventoID] ASC);
GO
CREATE NONCLUSTERED INDEX [IX_ArchivedAvaliacoes_UtilizadorID]
    ON [dbo].[ArchivedAvaliacoes]([UtilizadorID] ASC);
GO