SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*******************************************************************************************************
Procedure : Users_Add
Description: This stored procedure is responsible for adding a new user to the system. 
			It performs the following operations:
                 - Checks if the provided username already exists.
                 - If the username is not available, the procedure inserts a new user into the 'Users' table.
                 - After the user is created, an email verification token is generated and stored in the
				 'EmailVerifications' table.
                 - A verification link is created using the token and sent via a Service Broker message 
				for email delivery.
  This ensures that each new user must verify their email before gaining full access to the system.
********************************************************************************************************/
CREATE PROCEDURE [dbo].[Users_Add]
(
	@username NVARCHAR(50)
,	@email NVARCHAR(100)
,	@password NVARCHAR(256)
,	@salt NVARCHAR(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @procname VARCHAR(100)
		,	@errorMsg VARCHAR(MAX)
		,	@user_id INT
		,   @verificationtoken UNIQUEIDENTIFIER = NEWID()	
		,	@expiresat DATETIME = DATEADD(HOUR,24,GETDATE())
		,   @VerificationUrl NVARCHAR(255)

	-- Construct the verification URL
	SET @VerificationUrl = 'https://yourdomain.com/verify?token=' + CAST(@verificationtoken AS NVARCHAR(50))

	-- Get the procedure name for logging errors
	SET @procname = OBJECT_ID(@@PROCID)
	
	BEGIN TRY
 
		-- start transaction
		BEGIN TRANSACTION tran_Users_Add

		-- Check if the username already exists in the database
		IF EXISTS(SELECT 1 FROM Users where UserName = @username)
		BEGIN
			-- Username already exists, set the error message
			SET @errorMsg = 'The username is already taken. Please choose a different one.'
			RAISERROR (@errorMsg, 16, 1)
		END
		
		ELSE
		BEGIN
			-- Insert the new user into the Users table
			INSERT INTO USERS
			(
				UserName
			,	Email
			,	[Password]
			,	Salt
			,	CreatedAt
			,	UpdatedAt
			)
			VALUES
			(
				@username
			,	@email
			,	@password
			,	@salt
			,	GETDATE()
			,	GETDATE()
			)

			-- Get the user ID for the newly inserted user
			SELECT @user_id = SCOPE_IDENTITY()

			-- Insert the email verification record
			INSERT INTO EmailVerifications 
			(
				UserID
			,   VerificationToken
			,   ExpiresAt
			,   CreatedAt
			,   UpdatedAt)
			VALUES 
			(
				@user_id
			,   @verificationtoken
			,   @expiresat
			,   GETDATE()
			,   GETDATE()
			)

			-- Create the XML message to send to Service Broker
			DECLARE @XmlMessage XML = 
				N'<EmailValidation>' +
				N'  <UserId>' + CAST(@user_id AS NVARCHAR) + N'</UserId>' +
				N'  <VerificationLink>' + @VerificationUrl + N'</VerificationLink>' +
					N'</EmailValidation>'

			-- Declare a variable for the conversation handle
			DECLARE @ConversationHandle UNIQUEIDENTIFIER

			-- Begin the conversation
			BEGIN DIALOG CONVERSATION @ConversationHandle
				FROM SERVICE EmailVerificationService
				TO SERVICE 'EmailVerificationService'
				ON CONTRACT EmailVerificationContract
				WITH ENCRYPTION = OFF;

			-- Send the message to the queue
			SEND ON CONVERSATION @ConversationHandle
				MESSAGE TYPE EmailMessageType (@XmlMessage)

			-- End the conversation after the message is sent
			END CONVERSATION @ConversationHandle
		END

		-- Commit transaction if everything is successful
		COMMIT TRANSACTION tran_Users_Add
		
	END TRY

	BEGIN CATCH
		-- If an error occurs, roll back the transaction
		IF @@TRANCOUNT > 0
		BEGIN
			ROLLBACK TRANSACTION tran_Users_Add
		END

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
