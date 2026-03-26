-- Migration Script (20260326_152716)

-- Tables: UserRoles
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UserRoles](
	[UserId] [int] NOT NULL,
	[RoleId] [int] NOT NULL,
	[CreatedAt] [datetime] NULL,
	[UpdatedAt] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[UserRoles] ADD  CONSTRAINT [PK__UserRole__AF27604FA140AFFC] PRIMARY KEY CLUSTERED 
(
	[UserId] ASC,
	[RoleId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[UserRoles] ADD  CONSTRAINT [DF__UserRoles__Creat__10566F31]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[UserRoles]  WITH CHECK ADD  CONSTRAINT [FK_UserRoles_RoleId] FOREIGN KEY([RoleId])
REFERENCES [dbo].[Roles] ([Id])
GO
ALTER TABLE [dbo].[UserRoles] CHECK CONSTRAINT [FK_UserRoles_RoleId]
GO
ALTER TABLE [dbo].[UserRoles]  WITH CHECK ADD  CONSTRAINT [FK_UserRoles_UserId] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[UserRoles] CHECK CONSTRAINT [FK_UserRoles_UserId]
GO


GO


-- Tables: UserDetails
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UserDetails](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserId] [int] NOT NULL,
	[FirstName] [nvarchar](100) NOT NULL,
	[LastName] [nvarchar](100) NOT NULL,
	[DisplayName] [nvarchar](100) NULL,
	[PhoneNumber] [varchar](15) NOT NULL,
	[Address] [nvarchar](255) NOT NULL,
	[DateOfBirth] [date] NULL,
	[SecondaryEmail] [nvarchar](255) NULL,
	[MembershipDate] [date] NULL,
	[ExpirationDate] [date] NULL,
	[LibraryCardNumber] [varchar](50) NULL,
	[CreatedBy] [nvarchar](50) NOT NULL,
	[CreatedOn] [datetime] NOT NULL,
	[UpdatedBy] [nvarchar](50) NOT NULL,
	[UpdatedOn] [datetime] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[UserDetails] ADD  CONSTRAINT [PK__UserDetails__UserDetailID] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[UserDetails] ADD  CONSTRAINT [DF__UserDetai__Membe__41EDCAC5]  DEFAULT (getdate()) FOR [MembershipDate]
GO
ALTER TABLE [dbo].[UserDetails] ADD  CONSTRAINT [DF__UserDetai__Creat__42E1EEFE]  DEFAULT (getdate()) FOR [CreatedOn]
GO
ALTER TABLE [dbo].[UserDetails]  WITH CHECK ADD  CONSTRAINT [FK_UserDetails_UserId] FOREIGN KEY([UserId])
REFERENCES [dbo].[Users] ([Id])
GO
ALTER TABLE [dbo].[UserDetails] CHECK CONSTRAINT [FK_UserDetails_UserId]
GO


GO


-- Tables: Users
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserName] [nvarchar](50) NOT NULL,
	[Email] [nvarchar](100) NOT NULL,
	[Password] [nvarchar](256) NOT NULL,
	[Salt] [nvarchar](50) NOT NULL,
	[FailedLoginAttempts] [int] NULL,
	[LastLoginAt] [datetime] NULL,
	[Token] [nvarchar](100) NULL,
	[TokenExpiry] [datetime] NULL,
	[SecurityStamp] [uniqueidentifier] NULL,
	[IsVerified] [bit] NULL,
	[IsActive] [bit] NULL,
	[IsLocked] [bit] NULL,
	[IsDeleted] [bit] NULL,
	[CreatedAt] [datetime] NULL,
	[UpdatedAt] [datetime] NULL,
	[CreatedBy] [varchar](50) NULL,
	[UpdatedBy] [varchar](50) NULL,
	[DeletedAt] [datetime] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [PK_Users_Id] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [UQ_Users_Email] UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [UQ_Users_Username] UNIQUE NONCLUSTERED 
(
	[UserName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF__Users__FailedLog__04E4BC85]  DEFAULT ((0)) FOR [FailedLoginAttempts]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF__Users__SecurityS__05D8E0BE]  DEFAULT (newid()) FOR [SecurityStamp]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF_Users_IsVerified]  DEFAULT ((0)) FOR [IsVerified]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF__Users__IsActive__03F0984C]  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF__Users__CreatedAt__06CD04F7]  DEFAULT (getdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF__Users__UpdatedAt__07C12930]  DEFAULT (getdate()) FOR [UpdatedAt]
GO


GO


-- StoredProcedures: Users_Add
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


GO


-- StoredProcedures: Users_Login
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


GO


-- StoredProcedures: Users_Read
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


GO

