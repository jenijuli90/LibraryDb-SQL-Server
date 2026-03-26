SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/********************************************************************************************************************
Procedure : Users_Login
Author:		Juliya
Description:
This stored procedure is responsible for handling the user login process. It is invoked during 
the login attempt by a user to validate their credentials. The procedure checks the stored password 
hash, account status, and other relevant user information such as failed login attempts, verification status, 
and whether the account is locked or active.

***********************************************************************************************************************/
CREATE PROCEDURE [dbo].[Users_Login]
(
    @userName VARCHAR(50),
    @password VARCHAR(255) OUTPUT,  
    @isActive BIT OUTPUT,
    @failedAttempts INT OUTPUT,
    @isVerified BIT OUTPUT,
    @isLocked BIT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON

	DECLARE @procname VARCHAR(MAX)
	
	SET @procname = OBJECT_ID(@@PROCID)

	BEGIN TRY
		SELECT 
			@password = Password,
			@isActive = IsActive,
			@failedAttempts = FailedLoginAttempts,
			@isVerified = IsVerified,
			@isLocked = IsLocked
		FROM Users
		WHERE UserName = @userName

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
