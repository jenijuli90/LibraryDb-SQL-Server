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
