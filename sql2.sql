//5.1
CREATE FUNCTION dbo.GetVisitorBonus (@VisitorId INT)
RETURNS INT
AS
BEGIN
    DECLARE @TotalMinutes INT;

    SELECT @TotalMinutes = ISNULL(SUM(dbo.Film.Duration), 0)
    FROM dbo.Ticket
    JOIN dbo.Session ON dbo.Ticket.SessionId = dbo.Session.Id
    JOIN dbo.Film ON dbo.Session.FilmId   = dbo.Film.Id
    WHERE dbo.Ticket.VisitorId = @VisitorId;

    RETURN @TotalMinutes;
END;

SELECT 
    dbo.Visitor.Id AS [Код],
    dbo.Visitor.Name AS [Имя],
    dbo.Visitor.Phone AS [Телефон],
    dbo.GetVisitorBonus(dbo.Visitor.Id) AS [Баллы (мин)]
FROM dbo.Visitor;

//5.2
CREATE FUNCTION dbo.GetFilmsByGenre (@GenreName NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        dbo.Film.Id AS [Код фильма],
        dbo.Film.Name AS [Название фильма],
        STRING_AGG(dbo.Genre.Name, N', ') AS [Список жанров]
    FROM dbo.Film
    JOIN dbo.FilmGenre ON dbo.Film.Id = dbo.FilmGenre.FilmId
    JOIN dbo.Genre ON dbo.FilmGenre.GenreId = dbo.Genre.Id
    WHERE dbo.Film.Id IN (
        SELECT fg.FilmId
        FROM dbo.FilmGenre fg
        JOIN dbo.Genre g ON fg.GenreId = g.Id
        WHERE g.Name = @GenreName
    )
    GROUP BY dbo.Film.Id, dbo.Film.Name
);

SELECT * FROM dbo.GetFilmsByGenre(N'Фантастика');

//5.3
CREATE PROCEDURE dbo.AddTicket
    @Phone CHAR(15),
    @SessionId INT,
    @Row TINYINT,
    @Seat TINYINT,
    @TicketId INT OUTPUT
AS
BEGIN
    DECLARE @VisitorId INT;

    SELECT @VisitorId = dbo.Visitor.Id
    FROM dbo.Visitor
    WHERE dbo.Visitor.Phone = @Phone;

    INSERT INTO dbo.Ticket (VisitorId, SessionId, [Row], Seat)
    VALUES (@VisitorId, @SessionId, @Row, @Seat);

    SET @TicketId = SCOPE_IDENTITY();
END;

DECLARE @NewTicketId INT;
EXEC dbo.AddTicket 
    @Phone = '79991234567',
    @SessionId = 3,
    @Row = 7,
    @Seat = 12,
    @TicketId = @NewTicketId OUTPUT;

SELECT @NewTicketId AS [Номер нового билета];

//5.4 
CREATE PROCEDURE dbo.AddOrUpdateHall
    @Cinema NVARCHAR(50) = N'Титан-Арена',
    @Number TINYINT,
    @RowsCount TINYINT,
    @SeatsCount TINYINT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM dbo.Hall 
               WHERE dbo.Hall.Cinema = @Cinema 
                 AND dbo.Hall.Number = @Number)
    BEGIN
        UPDATE dbo.Hall
        SET RowsCount  = @RowsCount,
            SeatsCount = @SeatsCount
        WHERE dbo.Hall.Cinema = @Cinema 
          AND dbo.Hall.Number = @Number;
        PRINT 'Зал обновлён';
    END
    ELSE
    BEGIN
        INSERT INTO dbo.Hall (Cinema, Number, RowsCount, SeatsCount)
        VALUES (@Cinema, @Number, @RowsCount, @SeatsCount);
        PRINT 'Зал добавлен';
    END
END;

EXEC dbo.AddOrUpdateHall 
    @Cinema = N'Титан-Арена', 
    @Number = 1, 
    @RowsCount = 10, 
    @SeatsCount = 15;

//5.5
CREATE FUNCTION dbo.GetTodaySessionsByCinema (@CinemaName NVARCHAR(50))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        dbo.Film.Id AS [Код фильма],
        dbo.Film.Name AS [Название],
        FORMAT(dbo.Session.StartDate, 'HH:mm') AS [Время начала],
        dbo.Hall.Number AS [Номер зала]
    FROM dbo.Session
    JOIN dbo.Film ON dbo.Session.FilmId = dbo.Film.Id
    JOIN dbo.Hall ON dbo.Session.HallId = dbo.Hall.Id
    WHERE dbo.Hall.Cinema = @CinemaName
      AND CAST(dbo.Session.StartDate AS date) = CAST(GETDATE() AS date)
);

SELECT * FROM dbo.GetTodaySessionsByCinema(N'Макси');
