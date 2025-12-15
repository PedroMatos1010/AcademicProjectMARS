CREATE FUNCTION fn_ContarEventosPorTipo (@TipoEventoID INT) 

RETURNS INT 

AS 

BEGIN 

    DECLARE @TotalEventos INT; 

  

    SELECT @TotalEventos = COUNT(EventoID) 

    FROM dbo.Evento 

    WHERE TipoEventoID = @TipoEventoID; 

  

    RETURN ISNULL(@TotalEventos, 0); 

END; 

-------------

CREATE FUNCTION fn_ContarEventosPorTipo (@TipoEventoID INT) 

RETURNS INT 

AS 

BEGIN 

    DECLARE @TotalEventos INT; 

  

    SELECT @TotalEventos = COUNT(EventoID) 

    FROM dbo.Evento 

    WHERE TipoEventoID = @TipoEventoID; 

  

    RETURN ISNULL(@TotalEventos, 0); 

END; 