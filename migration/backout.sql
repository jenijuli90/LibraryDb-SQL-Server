-- Backout Script (2026-03-26 15:53:03)

-- Unknown: backout
-- Unknown object type: Unknown

GO


-- Unknown: migration
-- Unknown object type: Unknown

GO


-- Tables: Users
DROP TABLE [Users];

GO


-- Tables: UserRoles
DROP TABLE [UserRoles];

GO


-- Tables: UserDetails
DROP TABLE [UserDetails];

GO


-- StoredProcedures: Users_Add
IF OBJECT_ID(N'dbo.Users_Add', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Add];

GO


-- StoredProcedures: UserDeatils_Update
IF OBJECT_ID(N'dbo.UserDeatils_Update', N'P') IS NOT NULL DROP PROCEDURE dbo.[UserDeatils_Update];

GO


-- StoredProcedures: Users_Read
IF OBJECT_ID(N'dbo.Users_Read', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Read];

GO


-- StoredProcedures: Users_Login
IF OBJECT_ID(N'dbo.Users_Login', N'P') IS NOT NULL DROP PROCEDURE dbo.[Users_Login];

GO

