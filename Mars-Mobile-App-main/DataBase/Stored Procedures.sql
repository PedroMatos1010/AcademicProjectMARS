SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[sp_AdicionarNovoUtilizador] 
    @Nome NVARCHAR(250), 
    @Email NVARCHAR(255), 
    @Username NVARCHAR(50), 
    @Phone NVARCHAR(20) = NULL, 
    @NIF NVARCHAR(9), 
    @PasswordHash NVARCHAR(255), 
    @IsAdmin BIT = 0, 
    @Sexo NVARCHAR(1) = NULL 
AS 
BEGIN 
    SET NOCOUNT ON; 

    INSERT INTO dbo.Utilizador (Nome, Email, Username, Phone, NIF, PasswordHash, IsAdmin, Sexo) 
    VALUES (@Nome, @Email, @Username, @Phone, @NIF, @PasswordHash, @IsAdmin, @Sexo); 

    SELECT SCOPE_IDENTITY() AS UtilizadorID; -- Retorna o ID do novo utilizador 
END;
GO

-----------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[sp_AtualizarMediaAvaliacaoEvento]
    @EventoID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Media FLOAT;

    SELECT @Media = AVG(CAST(Nota AS FLOAT))
    FROM Avaliacao
    WHERE EventoID = @EventoID;

    UPDATE Evento
    SET MediaAvaliacoes = @Media
    WHERE EventoID = @EventoID;
END;
GO

---------------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[sp_CriarEvento] 
    @Nome NVARCHAR(255), 
    @Descricao NVARCHAR(MAX) = NULL, 
    @ImageUrl NVARCHAR(MAX) = NULL, 
    @DataEvento DATETIME, 
    @Duration NVARCHAR(50), 
    @Capacity INT, 
    @TipoEventoID INT = NULL, 
    @IsPastEvent BIT, 
    @SalaID INT = NULL, 
    @PoloID INT = NULL 
AS 
BEGIN 
    SET NOCOUNT ON; 
    INSERT INTO dbo.Evento (Nome, Descricao, ImageUrl, DataEvento, Duration, Capacity, TipoEventoID, SalaID, PoloID, CreatedAt, UpdatedAt) 
    VALUES (@Nome, @Descricao, @ImageUrl, @DataEvento, @Duration, @Capacity, @TipoEventoID, @SalaID, @PoloID, GETDATE(), GETDATE()); 
    SELECT SCOPE_IDENTITY() AS EventoID; -- Retorna o ID do novo evento 
END;
GO

-----------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[sp_EmitirBilhete]
    @InscricaoID INT,
    @DataEmissao DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Verificar se a inscrição existe e tem valor pago > 0
    IF NOT EXISTS (
        SELECT 1 FROM Inscricao
        WHERE InscricaoID = @InscricaoID
          AND ValorPago IS NOT NULL
          AND ValorPago > 0
    )
    BEGIN
        RAISERROR('A inscrição não existe ou ainda não foi paga.', 16, 1);
        RETURN;
    END;

    -- Verificar se já existe bilhete para esta inscrição
    IF EXISTS (
        SELECT 1 FROM Bilhete WHERE InscricaoID = @InscricaoID
    )
    BEGIN
        RAISERROR('Já existe bilhete emitido para esta inscrição.', 16, 1);
        RETURN;
    END;

    -- Definir data de emissão se não fornecida
    IF @DataEmissao IS NULL
        SET @DataEmissao = GETDATE();

    -- Inserir bilhete
    INSERT INTO Bilhete (InscricaoID, DataEmissao)
    VALUES (@InscricaoID, @DataEmissao);

    -- Retornar o ID do bilhete criado
    SELECT SCOPE_IDENTITY() AS BilheteID;
END;

GO

------------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[sp_RemoverUtilizador]
    @UtilizadorID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Verificar se o utilizador tem inscrições
    IF EXISTS (
        SELECT 1 FROM Inscricao WHERE UtilizadorID = @UtilizadorID
    )
    BEGIN
        RAISERROR('O utilizador tem inscrições associadas e não pode ser removido.', 16, 1);
        RETURN;
    END;

    -- Verificar se o utilizador tem pagamentos (via inscrições)
    IF EXISTS (
        SELECT 1
        FROM Pagamento P
        INNER JOIN Inscricao I ON P.InscricaoID = I.InscricaoID
        WHERE I.UtilizadorID = @UtilizadorID
    )
    BEGIN
        RAISERROR('O utilizador tem pagamentos associados e não pode ser removido.', 16, 1);
        RETURN;
    END;

    -- Eliminar o utilizador
    DELETE FROM Utilizador WHERE UtilizadorID = @UtilizadorID;
END;
GO
