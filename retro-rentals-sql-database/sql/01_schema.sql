-- 1. MovieCustomers 
CREATE TABLE MovieCustomers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    CustomerAge INT NOT NULL,
    JoinDate DATE NOT NULL DEFAULT GETDATE(),
    
);


-- 2. Genres 
CREATE TABLE Genres (
    GenreID INT IDENTITY(1,1) PRIMARY KEY,
    GenreName VARCHAR(50) NOT NULL UNIQUE
);


-- 3. Movies 
CREATE TABLE Movies (
    MovieID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    ReleaseYear INT NOT NULL,
    Director VARCHAR(100) NULL,
    LicenseExpirationDate DATE NULL, --Ensures we know when our streaming rights expire per movie
    
);


-- 4. MovieGenres (Bridge) 
CREATE TABLE MovieGenres (
    MovieGenreID INT IDENTITY(1,1) PRIMARY KEY,
    MovieID INT NOT NULL FOREIGN KEY REFERENCES Movies(MovieID),
    GenreID INT NOT NULL FOREIGN KEY REFERENCES Genres(GenreID),
    CONSTRAINT UQ_Movie_Genre UNIQUE (MovieID, GenreID)
);


-- 5. SubscriptionPlans 
CREATE TABLE SubscriptionPlans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName VARCHAR(50) NOT NULL UNIQUE, --  'Free Trial', 'Standard Monthly'
    Cost DECIMAL(5, 2) NOT NULL,          --  0.00, 9.99
    DurationDays INT NOT NULL             --  7, 30, 365
);


--- 6. Subscriptions ---
CREATE TABLE Subscriptions (
    SubscriptionID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL FOREIGN KEY REFERENCES MovieCustomers(CustomerID),
    PlanID INT NOT NULL FOREIGN KEY REFERENCES SubscriptionPlans(PlanID), 
    StartDate DATE NOT NULL,
    EndDate DATE NULL, 
    Status VARCHAR(20) NOT NULL,
    CONSTRAINT CHK_SubStatus CHECK (Status IN ('Active', 'Canceled', 'Expired'))
);


-- 7. StreamHistory 
CREATE TABLE StreamHistory (
    StreamID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL FOREIGN KEY REFERENCES MovieCustomers(CustomerID),
    MovieID INT NOT NULL FOREIGN KEY REFERENCES Movies(MovieID),
    StreamDate DATETIME NOT NULL DEFAULT GETDATE(),
    UserRating INT NULL,
    CONSTRAINT CHK_Rating CHECK (UserRating IS NULL OR (UserRating >= 1 AND UserRating <= 5))
);


-- Populate Genres
INSERT INTO Genres (GenreName) VALUES
('Action'), ('Adventure'), ('Animation'), ('Biography'), ('Comedy'),
('Crime'), ('Documentary'), ('Drama'), ('Family'), ('Fantasy'),
('History'), ('Horror'), ('Music'), ('Musical'), ('Mystery'),
('Romance'), ('Sci-Fi'), ('Sport'), ('Thriller'), ('War'), ('Western');


-- Populate Subscription Plans (THE TIERS)
INSERT INTO SubscriptionPlans (PlanName, Cost, DurationDays) VALUES
('Free Trial (7 Days)', 0.00, 7),        -- PlanID 1
('Basic (Ads)', 4.99, 30),               -- PlanID 2
('Standard (No Ads)', 9.99, 30),         -- PlanID 3
('Premium Annual', 99.99, 365);          -- PlanID 4




