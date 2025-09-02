/* ==========================================
   Database: ProductsDb Leonardo David Burbano
   Purpose : Backing store for Product CRUD
   Model   : Id, Name, Price, Quantity
   ========================================== */

IF DB_ID(N'ProductsDb') IS NULL
BEGIN
    CREATE DATABASE ProductsDb;
END
GO

USE ProductsDb;
GO

/* Drop & Recreate table (optional safety)
-- IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DROP TABLE dbo.Products;
*/

IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Products
    (
        ProductId   INT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_Products PRIMARY KEY,
        Name        NVARCHAR(100)     NOT NULL,
        Price       DECIMAL(10,2)     NOT NULL
            CONSTRAINT CK_Products_Price_NonNegative CHECK (Price >= 0),
        Quantity    INT               NOT NULL
            CONSTRAINT CK_Products_Quantity_NonNegative CHECK (Quantity >= 0),

        -- Optional metadata (useful for audits; keep in English)
        CreatedAt   DATETIME2         NOT NULL 
            CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSUTCDATETIME()),
        UpdatedAt   DATETIME2         NOT NULL 
            CONSTRAINT DF_Products_UpdatedAt DEFAULT (SYSUTCDATETIME()),
        RowVersion  ROWVERSION        NOT NULL
    );

    -- Helpful indexes
    CREATE UNIQUE INDEX UX_Products_Name ON dbo.Products(Name);
    CREATE INDEX IX_Products_Price    ON dbo.Products(Price);
    CREATE INDEX IX_Products_Quantity ON dbo.Products(Quantity);
END
GO

/* Trigger to keep UpdatedAt current on updates */
IF OBJECT_ID(N'dbo.TR_Products_SetUpdatedAt', N'TR') IS NOT NULL
    DROP TRIGGER dbo.TR_Products_SetUpdatedAt;
GO

CREATE TRIGGER dbo.TR_Products_SetUpdatedAt
ON dbo.Products
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE p
      SET UpdatedAt = SYSUTCDATETIME()
    FROM dbo.Products p
    INNER JOIN inserted i ON i.ProductId = p.ProductId;
END
GO

/* Seed data (optional) */
IF NOT EXISTS (SELECT 1 FROM dbo.Products)
BEGIN
    INSERT INTO dbo.Products (Name, Price, Quantity)
    VALUES
      (N'Cola Can 330ml', 2.00, 500),
      (N'Cola 2L',        5.00, 200),
      (N'Orange 1L',      4.50, 150),
      (N'Water 600ml',    1.50, 800),
      (N'Tonic 1L',       3.80, 120);
END
GO

/* Quick checks
-- SELECT * FROM dbo.Products;
-- UPDATE dbo.Products SET Quantity = Quantity - 5 WHERE Name = N'Cola 2L';
-- SELECT ProductId, Name, Quantity, UpdatedAt FROM dbo.Products;
*/
