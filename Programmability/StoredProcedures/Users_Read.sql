SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*************************************************************************************************************************
Procedure : Users_Read
Author:     Juliya
Description:
This stored procedure retrieves user information from the 'Users' table. It can be used by admins to read user details. 
The procedure accepts an optional parameter, @userName, which 
allows filtering by the username. If no username is provided (i.e., @userName is NULL), it returns details 
for all users.

EXEC [dbo].[Users_Read]
@userName = N'jeni'
**************************************************************************************************************************/

CREATE PROCEDURE [dbo].[Users_Read]
(
	@userName VARCHAR(50) = NULL
)
AS
BEGIN 

	SET NOCOUNT ON

	DECLARE @procname VARCHAR(MAX)
	
	SET @procname = OBJECT_ID(@@PROCID)
	
	BEGIN TRY
		SELECT  Id
			,	UserName
			,	Email
			,	FailedLoginAttempts
			,	LastLoginAt
			,	Token
			,	TokenExpiry
			,	IsVerified
			,	IsActive
			,	IsLocked
			,	IsDeleted			
		FROM users
		WHERE ( UserName = @userName OR @userName IS NULL)
	END TRY

	BEGIN CATCH
		IF @@NESTLEVEL = 1
		--LogError
		BEGIN
			EXEC dbo.Error_Log @procname = @procname
		END

		--ThrowError
		EXEC dbo.Error_Throw @procname = @procname
	END CATCH
END
GO
