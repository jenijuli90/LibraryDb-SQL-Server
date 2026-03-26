SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/**********************************************************************************************************************
Procedure : UserDetails_Update
Description : This stored procedure is responsible for updating user details such as name, address, phone number, 
              date of birth, library card number, secondary email, membership date, and expiration date.                 
              It also ensures that only Admin or Librarian roles can update critical fields like:
              - Library Card Number (in case of a lost card or new issue)
              - Expiration Date (to extend membership)
************************************************************************************************************************/
CREATE PROCEDURE [dbo].[UserDetails_Update]
(
	@userID INT                 -- User whose details are being updated
,	@firstName NVARCHAR(100)
,	@lastName NVARCHAR(100)
,	@address NVARCHAR(255)
,	@phoneNumber NVARCHAR(20)
,	@dateOfBirth DATE = NULL
,	@libraryCardNumber VARCHAR(50) = NULL
,	@secondaryEmail NVARCHAR(255) = NULL
,	@membershipDate DATE
,	@expirationDate DATE
,   @updatedByUserID NVARCHAR(50) -- The user who is making the update (Admin, Librarian, or the user themselves)
,   @replaceCard BIT = 0          -- Flag: generate new card number (admin only)
,	@extendMembership BIT = 0  
)
AS
BEGIN 
	SET NOCOUNT ON

	DECLARE  @procname VARCHAR(MAX)
		,	@userName NVARCHAR(50)
		,	@errorMsg VARCHAR(MAX)
		,   @role nvarchar(50)
		,	@currentDate DATE = GETDATE()

	SET @procname = OBJECT_NAME(@@PROCID)


	BEGIN TRY
		--Get UserName
		SELECT @userName = Username FROM Users WHERE Id  = @userID
    
		-- Get the role of the user performing the update (updatedByUserID)
		SELECT @role = r.Name
			FROM UserRoles ur
			INNER JOIN Roles r ON r.ID = ur.RoleID
		WHERE UserID = @updatedByUserID

		--Check if user exists.If yes update
		IF EXISTS(SELECT 1 FROM Users WHERE Id = @userID)
		BEGIN
			-- Handle restricted fields
			IF @replaceCard = 1
			BEGIN
				IF @role NOT IN ('Admin', 'Librarian')
				BEGIN
					RAISERROR('Only Admin or Librarian can issue new library card.', 16, 1)
				END
				SET @libraryCardNumber = CAST(NEXT VALUE FOR Generate_CardNumSeq AS VARCHAR(50))
			END

			IF @extendMembership = 1
			BEGIN
				IF @role NOT IN ('Admin', 'Librarian')
				BEGIN
					RAISERROR('Only Admin or Librarian can update membership expiration.', 16, 1)
				END
				SET @membershipDate = COALESCE(@membershipDate, @currentDate)
				SET @expirationDate = COALESCE(@expirationDate, DATEADD(YEAR, 3, @currentDate))
			END

			UPDATE UserDetails
				SET FirstName = @firstName
				,	LastName = @lastName
				,	Address = @address
				,	PhoneNumber = @phoneNumber
				,	DateOfBirth = @DateOfBirth
				,	LibraryCardNumber =  CASE WHEN @replaceCard = 1 THEN @libraryCardNumber ELSE LibraryCardNumber END
				,	SecondaryEmail = @secondaryEmail
				,	MembershipDate = CASE WHEN @extendMembership = 1 THEN @membershipDate ELSE MembershipDate END
				,	ExpirationDate = CASE WHEN @extendMembership = 1 THEN @expirationDate ELSE ExpirationDate END
				,	UpdatedBy = @userName
				,	UpdatedOn = GETDATE()				
			WHERE UserID = @userID
		END

		--Insert for New Users
		ELSE
		BEGIN

			SET @membershipDate = COALESCE(@membershipDate,@currentdate)
			SET @expirationDate = COALESCE(@expirationDate,DATEADD(YEAR, 3,@currentdate))
			SET @libraryCardNumber = CAST (NEXT VALUE FOR Generate_CardNumSeq AS VARCHAR(50))

			INSERT INTO UserDetails
			(
				FirstName
			,	LastName
			,	Address
			,	PhoneNumber
			,	DateOfBirth
			,	SecondaryEmail
			,	MembershipDate
			,	ExpirationDate
			,	LibraryCardNumber
			,	CreatedBy
			,	CreatedOn
			,	UpdatedBy
			,	UpdatedOn
			)
			VALUES
			(
				@firstName
			,	@lastName
			,	@address
			,	@phoneNumber
			,	@DateOfBirth
			,	@secondaryEmail
			,	@membershipDate	
			,	@expirationDate
			,	@libraryCardNumber
			,	@userName
			,	GETDATE()
			,	@userName
			,	GETDATE()
			)
		END
 
	END TRY


	BEGIN CATCH

		-- Log error and rethrow
        IF @@NESTLEVEL = 1
        BEGIN
            EXEC dbo.Error_Log @procname = @procname
        END
        EXEC dbo.Error_Throw @procname = @procname

	END CATCH

	
END
GO
