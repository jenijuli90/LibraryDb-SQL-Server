-- Backout Script (20260326_152716)

-- Tables: UserRoles
DROP TABLE [UserRoles];

GO


-- Tables: UserDetails
DROP TABLE [UserDetails];

GO


-- Tables: Users
DROP TABLE [Users];

GO


-- StoredProcedures: Users_Add
IF OBJECT_ID(N'dbo.Users_Add', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Add];

GO


-- StoredProcedures: Users_Login
IF OBJECT_ID(N'dbo.Users_Login', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Login];

GO


-- StoredProcedures: Users_Read
IF OBJECT_ID(N'dbo.Users_Read', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Read];

GO

