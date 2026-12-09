/*
	Inventory Management System database
	Target: SQL Server / SQL Server LocalDB

	Assumptions based on the surviving C# source:
	- The application uses tbCategory, tbCustomer, tbProduct, tborder, and tbUser.
	- INT identity keys are used for category, customer, product, and order IDs.
	- Product pcategory stores a category NAME, because the current ComboBox loads
	  tbCategory.catName and saves that text. A foreign key therefore references
	  the unique category name rather than a category ID.
	- Each tborder row represents one product line for one customer. The source
	  inserts product/customer IDs, quantity, unit price, and total directly into
	  tborder; no separate order-header/order-details table is evidenced.
	- Quantities, prices, and totals are INT because the source converts each to
	  Int32. Phone numbers are text to preserve leading zeroes and punctuation.
	- Field lengths and constraints not recoverable from source are selected as
	  reasonable limits. Required form values are NOT NULL; product description
	  may be an empty string but is not NULL.
	- Passward retains the source's misspelling for application compatibility;
	  the application stores PBKDF2-SHA256 password hashes in this column.
	  No user accounts or reusable credentials are included in the seed data.

	This script intentionally fails if the target database already exists. It
	does not drop, modify, or overwrite an existing database.
*/

USE [master];
GO

IF DB_ID(N'InventoryManagementSystem') IS NOT NULL
BEGIN
	RAISERROR('InventoryManagementSystem already exists. Script stopped to prevent overwrite.', 16, 1);
	RETURN;
END;
GO

CREATE DATABASE [InventoryManagementSystem];
GO

USE [InventoryManagementSystem];
GO

CREATE TABLE [dbo].[tbCategory]
(
	[catid]   INT IDENTITY(1,1) NOT NULL,
	[catname] NVARCHAR(100) NOT NULL,
	CONSTRAINT [PK_tbCategory] PRIMARY KEY CLUSTERED ([catid]),
	CONSTRAINT [UQ_tbCategory_catname] UNIQUE ([catname])
);
GO

CREATE TABLE [dbo].[tbCustomer]
(
	[cid]    INT IDENTITY(1,1) NOT NULL,
	[cname]  NVARCHAR(150) NOT NULL,
	[cphone] NVARCHAR(32) NOT NULL,
	CONSTRAINT [PK_tbCustomer] PRIMARY KEY CLUSTERED ([cid])
);
GO

CREATE TABLE [dbo].[tbProduct]
(
	[pid]          INT IDENTITY(1,1) NOT NULL,
	[pname]        NVARCHAR(200) NOT NULL,
	[pqty]         INT NOT NULL,
	[pprice]       INT NOT NULL,
	[pdescription] NVARCHAR(1000) NOT NULL,
	[pcategory]    NVARCHAR(100) NOT NULL,
	CONSTRAINT [PK_tbProduct] PRIMARY KEY CLUSTERED ([pid]),
	CONSTRAINT [CK_tbProduct_pqty_NonNegative] CHECK ([pqty] >= 0),
	CONSTRAINT [CK_tbProduct_pprice_NonNegative] CHECK ([pprice] >= 0),
	CONSTRAINT [FK_tbProduct_tbCategory_pcategory]
		FOREIGN KEY ([pcategory]) REFERENCES [dbo].[tbCategory] ([catname]) ON UPDATE CASCADE
);
GO

CREATE TABLE [dbo].[tborder]
(
	[orderid] INT IDENTITY(1,1) NOT NULL,
	[odate]   DATETIME NOT NULL CONSTRAINT [DF_tborder_odate] DEFAULT (GETDATE()),
	[pid]     INT NOT NULL,
	[cid]     INT NOT NULL,
	[qty]     INT NOT NULL,
	[price]   INT NOT NULL,
	[total]   INT NOT NULL,
	CONSTRAINT [PK_tborder] PRIMARY KEY CLUSTERED ([orderid]),
	CONSTRAINT [CK_tborder_qty_Positive] CHECK ([qty] > 0),
	CONSTRAINT [CK_tborder_price_NonNegative] CHECK ([price] >= 0),
	CONSTRAINT [CK_tborder_total_NonNegative] CHECK ([total] >= 0),
	CONSTRAINT [CK_tborder_total_MatchesQtyPrice] CHECK ([total] = [qty] * [price]),
	CONSTRAINT [FK_tborder_tbProduct]
		FOREIGN KEY ([pid]) REFERENCES [dbo].[tbProduct] ([pid]),
	CONSTRAINT [FK_tborder_tbCustomer]
		FOREIGN KEY ([cid]) REFERENCES [dbo].[tbCustomer] ([cid])
);
GO

CREATE TABLE [dbo].[tbUser]
(
	[UserName] NVARCHAR(50) NOT NULL,
	[FullName] NVARCHAR(150) NOT NULL,
	[Passward] NVARCHAR(255) NOT NULL,
	[Phone]    NVARCHAR(32) NOT NULL,
	CONSTRAINT [PK_tbUser] PRIMARY KEY CLUSTERED ([UserName])
);
GO

/* Indexes for foreign-key joins and common module lookups/searches. */
CREATE INDEX [IX_tbCustomer_cname] ON [dbo].[tbCustomer] ([cname]);
CREATE INDEX [IX_tbCustomer_cphone] ON [dbo].[tbCustomer] ([cphone]);
CREATE INDEX [IX_tbProduct_pname] ON [dbo].[tbProduct] ([pname]);
CREATE INDEX [IX_tbProduct_pcategory] ON [dbo].[tbProduct] ([pcategory]);
CREATE INDEX [IX_tborder_odate] ON [dbo].[tborder] ([odate]);
CREATE INDEX [IX_tborder_pid] ON [dbo].[tborder] ([pid]);
CREATE INDEX [IX_tborder_cid] ON [dbo].[tborder] ([cid]);
CREATE INDEX [IX_tbUser_Phone] ON [dbo].[tbUser] ([Phone]);
GO

/* Fictional demo records for Category, Customer, Product, and Order testing.
   Customer names are generic labels and phone values are non-contact placeholders. */
INSERT INTO [dbo].[tbCategory] ([catname])
VALUES (N'Demo Category A'), (N'Demo Category B');

INSERT INTO [dbo].[tbCustomer] ([cname], [cphone])
VALUES (N'Sample Customer One', N'N/A'), (N'Sample Customer Two', N'N/A');

INSERT INTO [dbo].[tbProduct] ([pname], [pqty], [pprice], [pdescription], [pcategory])
VALUES
	(N'Demo Product A', 40, 250, N'Fictional demo item A', N'Demo Category A'),
	(N'Demo Product B', 75, 120, N'Fictional demo item B', N'Demo Category B');

/* IDs 1 and 2 are generated by the preceding inserts in this new database. */
INSERT INTO [dbo].[tborder] ([odate], [pid], [cid], [qty], [price], [total])
VALUES
	('2026-01-15T10:00:00', 1, 1, 2, 250, 500),
	('2026-01-16T11:30:00', 2, 2, 3, 120, 360);

/* User accounts are intentionally not seeded. Create accounts through the application,
   which stores passwords using PBKDF2-SHA256; never publish shared/default credentials. */
GO
