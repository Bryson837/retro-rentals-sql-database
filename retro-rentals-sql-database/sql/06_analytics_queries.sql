--Demo Query 1
--Our investors want to know which subscription plan brings the most revenue
--TECHNICAL: Uses Aggregation (SUM/COUNT) and FORMAT() for professional display.

SELECT 
    sp.PlanName,
    
    -- Total users in this tier
    COUNT(s.CustomerID) AS ActiveSubscribers,

    
    -- If the plan is Annual (365 days), we divide the cost by 12 to get the Monthly value.
    -- If it's Monthly, we just take the full cost.
    FORMAT(
        SUM(
            CASE 
                WHEN sp.DurationDays = 365 THEN sp.Cost / 12 
                ELSE sp.Cost 
            END
        ), 
     -- 'C' = Currency, 'en-US' = Adds the Dollar Sign ($)
    'C', 'en-US') AS TrueMonthlyRevenue,
    
    -- Subquery will Calculates the Revenue Share %
    -- We apply the same division logic here to get the total percentage.
    FORMAT(
        SUM(CASE WHEN sp.DurationDays = 365 THEN sp.Cost / 12 ELSE sp.Cost END) 
        / 
        (SELECT SUM(CASE WHEN sp2.DurationDays = 365 THEN sp2.Cost / 12 ELSE sp2.Cost END) 
         FROM Subscriptions s2 
         JOIN SubscriptionPlans sp2 ON s2.PlanID = sp2.PlanID 
         WHERE s2.Status = 'Active'), 
    'P') AS RevenueShare

FROM Subscriptions s
JOIN SubscriptionPlans sp ON s.PlanID = sp.PlanID
WHERE s.Status = 'Active' -- Only count active subscriptions
GROUP BY sp.PlanName
ORDER BY TrueMonthlyRevenue DESC; -- Rank by highest monthly value


--Demo Query 2
--We lease these movies. If a license expires and we don't take it down, we get sued.
SELECT 
    m.Title,
    m.LicenseExpirationDate,

    -- (Expiration Date - Today's Date) = Days Remaining
    DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) AS DaysUntilExpiration,
    
    -- CASE Statement: Translates math into Human Language
    -- Helps the legal team prioritize what to renew first
    CASE 
        WHEN DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) < 30 THEN 'CRITICAL - RENEW NOW'
        WHEN DATEDIFF(day, GETDATE(), m.LicenseExpirationDate) < 60 THEN 'High Priority'
        ELSE 'Review Soon'
    END AS Status

FROM Movies m
-- Filter: Only show problems happening in the next 3 months (90 days)
WHERE m.LicenseExpirationDate BETWEEN GETDATE() AND DATEADD(day, 90, GETDATE())
ORDER BY DaysUntilExpiration ASC;


--Demo Query 3
--Finding out the most popular genres within age groups allows us to make targeted advertising efforts

SELECT TOP 100
    
    CASE 
        WHEN c.CustomerAge < 18 THEN '(Under 18)'
        WHEN c.CustomerAge BETWEEN 18 AND 34 THEN '(18-34)'
        WHEN c.CustomerAge BETWEEN 35 AND 54 THEN '(35-54)'
        ELSE '(55+)'
    END AS AgeGroup,

    g.GenreName,

    -- How many times did this specific Age Group watch this Genre?
    COUNT(sh.StreamID) AS StreamCount,

    -- What did they rate it on average?
    -- 'N1' formats it to 1 decimal place
    FORMAT(AVG(CAST(sh.UserRating AS DECIMAL(10,2))), 'N1') AS AvgRating

FROM MovieCustomers AS c
JOIN StreamHistory sh ON c.CustomerID = sh.CustomerID
JOIN Movies AS m ON sh.MovieID = m.MovieID
JOIN MovieGenres mg ON m.MovieID = mg.MovieID
JOIN Genres AS g ON mg.GenreID = g.GenreID

GROUP BY 
    -- We have to repeat the CASE statement in the GROUP BY
    CASE 
        WHEN c.CustomerAge < 18 THEN '(Under 18)'
        WHEN c.CustomerAge BETWEEN 18 AND 34 THEN '(18-34)'
        WHEN c.CustomerAge BETWEEN 35 AND 54 THEN '(35-54)'
        ELSE '(55+)'
    END,
    g.GenreName

ORDER BY AgeGroup, StreamCount DESC;