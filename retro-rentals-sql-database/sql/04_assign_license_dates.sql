-- Randomly assign license expiration dates
-- This simulates contracts expiring over the next 3 years
UPDATE Movies
SET LicenseExpirationDate = DATEADD(day, ABS(CHECKSUM(NEWID()) % 1000), '2025-01-01');