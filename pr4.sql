-- 1
EXEC sp_adduser 'login1', 'user1'
EXEC sp_adduser 'login2', 'user2'

CREATE USER [user3] FOR LOGIN [login3]
CREATE USER [user4] FOR LOGIN [login4]

CREATE LOGIN [ispp4103] 
WITH PASSWORD=N'lvT63l7CiV93mXm3D+qWE3m9XBrrh8+S/oP5viJ6Opk=',
DEFAULT_DATABASE=[ispp4103], 
DEFAULT_LANGUAGE=[русский], 
CHECK_EXPIRATION=OFF, 
CHECK_POLICY=OFF

EXEC sp_addlogin 'isppLogin032', 'Password!', 'ispp41033', 'русский'
EXEC sp_addsrvrolemember 'isppLogin032', 'securityadmin'

  
-- 2
EXEC sp_addrolemember 'db_owner', 'user1'
EXEC sp_addrolemember 'db_datareader', 'user2'
EXEC sp_addrolemember 'db_datawriter', 'user2'
EXEC sp_droprolemember 'db_datawriter', 'user2';


-- 3
GRANT INSERT, DELETE ON Ticket TO user3;
GRANT SELECT, UPDATE (Name, Email) ON Visitor TO user4;
DENY SELECT ON Visitor TO user2;
DENY UPDATE (Name) ON Visitor TO user4;

-- 4
DECLARE @count TINYINT;
SET @count = 1;

WHILE @count < 5
	BEGIN
		EXEC('CREATE USER [reader' + @count  + '] FOR LOGIN [reader' + @count + ']');
		EXEC('sp_addrolemember ''db_datareader'', ''reader' + @count +'''');

		SET @count = @count + 1; 
	END;

-- 5
CREATE TABLE dbo.PW4Users (
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Login NVARCHAR(100) NOT NULL,
    Password NVARCHAR(255) NOT NULL,
    EncryptedPassword BINARY(32) NULL   
);

INSERT INTO dbo.PW4Users (Login, Password, EncryptedPassword)
VALUES (
    N'Test',
    N'Password',
    HASHBYTES('SHA2_256', CAST(N'Password' AS NVARCHAR(255)))
);

DECLARE @login NVARCHAR(100) = N'Test';
DECLARE @pwd NVARCHAR(255) = N'Password';

SELECT Id, Login
FROM dbo.PW4Users
WHERE Login = @login
  AND EncryptedPassword = HASHBYTES('SHA2_256', CAST(@pwd AS NVARCHAR(255)));

CREATE TRIGGER trg_PW4Users_Hash
ON dbo.PW4Users
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET p.EncryptedPassword = 
            HASHBYTES('SHA2_256', CAST(i.Password AS NVARCHAR(255)))
    FROM dbo.PW4Users p
    INNER JOIN inserted i ON p.id = i.id
    WHERE i.Password IS NOT NULL
      AND (i.EncryptedPassword IS NULL
           OR i.EncryptedPassword <> HASHBYTES('SHA2_256', CAST(i.Password AS NVARCHAR(255))));
END;
