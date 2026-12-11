CREATE TABLE [Role]
(
    Id   INT           NOT NULL IDENTITY(1,1) CONSTRAINT PK_Role PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL CONSTRAINT UQ_Role_Name UNIQUE
);

CREATE TABLE dbo.[User]
(
    Id       INT            NOT NULL IDENTITY(1,1) CONSTRAINT PK_User PRIMARY KEY,
    RoleId   INT            NOT NULL,
    Login    NVARCHAR(100)  NOT NULL,
    Password NVARCHAR(255)  NOT NULL,

    CONSTRAINT UQ_User_Login UNIQUE (Login),
    CONSTRAINT FK_User_Role  FOREIGN KEY (RoleId)
        REFERENCES dbo.Role (Id)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);

INSERT INTO dbo.Role (Name) VALUES
    (N'администратор'),
    (N'билетер'),
    (N'посетитель');

INSERT INTO dbo.[User] (RoleId, Login, Password) VALUES
    (1,   N'admin1',    N'AdminPass123!'),
    (1,   N'admin2',    N'AdminPass456!'),
    (2,  N'ticket1',   N'TicketPass123!'),
    (2,  N'ticket2',   N'TicketPass456!'),
    (3, N'visitor1',  N'VisitorPass123!'),
    (3, N'visitor2',  N'VisitorPass456!');