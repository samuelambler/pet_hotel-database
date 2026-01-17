-- query using inner join and order by --
-- list all pets and the employees who are responsible for them, 
-- then order by location and employee name
-- WHY: this could be an emergency list that is printed each
-- day so that if there are any medical issues the vet can 
-- be contacted immediately

SELECT 
    p.PetName, 
    p.PetSpecies, 
    p.PetBreed, 
    CONCAT(o.OwnerFirstName, ' ', o.OwnerLastName) AS OwnerFullName,
    o.OwnerPhone,
    v.VetClinicName,
    v.VetPhone
FROM Pets p
INNER JOIN Owners o ON p.OwnerID = o.OwnerID
INNER JOIN Vets v ON p.VetID = v.VetID
ORDER BY p.PetSpecies ASC, p.PetName ASC;

-- query using where and in --
-- this query (and subquery) retrieves the pet and owner
-- details of any owner with more than one pet in the database.
-- WHY: this could be used to offer a "family discount" for boarding
-- during upcoming holiday periods or for grooming services.

SELECT 
    p.PetName,
    p.PetSpecies,
		p.PetBreed,
    CONCAT(o.OwnerFirstName, ' ', o.OwnerLastName) AS OwnerFullName,
    o.OwnerPhone
FROM Pets p
INNER JOIN Owners o ON p.OwnerID = o.OwnerID
WHERE o.OwnerID IN (
	SELECT OwnerID
	FROM Pets
	GROUP BY OwnerID
	HAVING COUNT(PetID) > 1
) ORDER BY o.OwnerLastName ASC;

-- query that uses at least one date function --
-- this query calculates the revenue for each month
-- and orders the results in descending order.
-- bookings are assumed to fall within the month they begin,
-- usually payment is required upfront for hotel stays!

-- get revenue for each month for kennels
-- attributed to start of booking due to payment at drop off
SELECT 
	DATE_FORMAT(b.BookingStartDate, "%Y-%m") AS RevenueMonth,
	SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * DailyPrice) AS MonthTotal
FROM Bookings b
INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
GROUP BY RevenueMonth;

--get revenue for each month for services
SELECT 
	DATE_FORMAT(s.ServiceDate, "%Y-%m") AS RevenueMonth,
	SUM(sl.ServicePrice) AS MonthTotal
FROM Services s
INNER JOIN ServiceTypes_Locations sl ON s.ServiceTypeID = sl.ServiceTypeID AND s.LocationID = sl.LocationID
GROUP BY RevenueMonth;

-- pull together, group by month
SELECT RevenueMonth, SUM(MonthTotal)
FROM (
	SELECT 
		DATE_FORMAT(b.BookingStartDate, "%Y-%m") AS RevenueMonth,
		SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS MonthTotal
	FROM Bookings b
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY RevenueMonth

	UNION ALL

	SELECT 
		DATE_FORMAT(s.ServiceDate, "%Y-%m") AS RevenueMonth,
		SUM(sl.ServicePrice) AS MonthTotal
	FROM Services s
	INNER JOIN ServiceTypes_Locations sl ON s.ServiceTypeID = sl.ServiceTypeID AND s.LocationID = sl.LocationID
	GROUP BY RevenueMonth
) AS TotalMonthlyRevenue
GROUP BY RevenueMonth
ORDER BY RevenueMonth ASC;

-- late change to fix the services table means above no longer works, 
-- need to also join to bookings table to get location for services :(
-- took ages, damn left join AND inner join

SELECT RevenueMonth, SUM(MonthTotal) AS TotalRevenue
FROM (
	SELECT 
		DATE_FORMAT(b.BookingStartDate, "%Y-%m") AS RevenueMonth,
		SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS MonthTotal
	FROM Bookings b
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY RevenueMonth

	UNION ALL

	SELECT 
		DATE_FORMAT(s.ServiceDate, "%Y-%m") AS RevenueMonth,
		SUM(sl.ServicePrice) AS MonthTotal
	FROM Services s
	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	INNER JOIN ServiceTypes_Locations sl ON s.ServiceTypeID = sl.ServiceTypeID 
		AND sl.LocationID = COALESCE(s.LocationID, b.LocationID)
	GROUP BY RevenueMonth
) AS TotalMonthlyRevenue
GROUP BY RevenueMonth
ORDER BY RevenueMonth ASC;

-- below does not work as the bookings are not entered in for every single day
-- when filtering for a single day outside the subquery, only services are shown

SELECT RevenueDate, SUM(DailyTotal) AS TotalRevenue
FROM (
  SELECT 
    l.LocationName,
    DATE_FORMAT(b.BookingStartDate, "%Y-%m-%d") AS RevenueDate,
    SUM(k.DailyPrice) AS DailyTotal
  FROM Bookings b
  INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
  INNER JOIN Locations l ON b.LocationID = l.LocationID
  GROUP BY l.LocationName, RevenueDate

  UNION ALL
  
  SELECT
    l.LocationName,
    DATE_FORMAT(s.ServiceDate, "%Y-%m-%d") AS RevenueDate,
    SUM(sl.ServicePrice) AS DailyTotal
  FROM Services s
  INNER JOIN ServiceTypes_Locations sl ON s.ServiceTypeID = sl.ServiceTypeID AND s.LocationID = sl.LocationID
  INNER JOIN Locations l ON s.LocationID = l.LocationID
  GROUP BY l.LocationName, RevenueDate
) AS DailyRevenue
WHERE RevenueDate = DATE("2026-02-05")
GROUP BY RevenueDate
ORDER BY RevenueDate ASC, TotalRevenue DESC;

-- have to move the date filtering inside subquery and 
-- use advanced filtering for kennel bookings
SELECT 
	DATE("2026-02-05") AS RevenueDate, 
	SUM(DailyTotal) AS TotalRevenue
FROM (
	SELECT 
		SUM(k.DailyPrice) AS DailyTotal
	FROM Bookings b
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	WHERE DATE("2026-02-05") >= b.BookingStartDate 
		AND DATE("2026-02-05") < b.BookingEndDate

	UNION ALL
	
	SELECT
		SUM(sl.ServicePrice) AS DailyTotal
	FROM Services s
	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	INNER JOIN ServiceTypes_Locations sl ON s.ServiceTypeID = sl.ServiceTypeID 
		AND sl.LocationID = COALESCE(s.LocationID, b.LocationID)
	WHERE s.ServiceDate = DATE("2026-02-05")
) AS DailyRevenue;

-- create a view then output that view -- 
-- i created a view to tally up the total spend of each owner 
-- this one was from before I fixed the issue with duplicate data in Services

CREATE OR REPLACE VIEW RevenueByOwner AS
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress,
	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o
LEFT JOIN (
	SELECT p.OwnerID, SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
	FROM Bookings b
	INNER JOIN Bookings_Pets bp on bp.BookingID = b.BookingID
	INNER JOIN Pets p ON bp.PetID = p.PetID
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY p.OwnerID
) AS KennelCosts ON o.OwnerID = KennelCosts.OwnerID
LEFT JOIN (
	SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
	FROM Services s
	INNER JOIN Pets p ON s.PetID = p.PetID
	INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID AND s.LocationID = stl.LocationID
	GROUP BY p.OwnerID
	) AS ServiceCosts ON o.OwnerID = ServiceCosts.OwnerID;

-- first attempt at a fix, got the non-kennel service bookings over?

CREATE OR REPLACE VIEW RevenueByOwner AS
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress,
	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o
LEFT JOIN (
	SELECT p.OwnerID, SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
	FROM Bookings b
	INNER JOIN Bookings_Pets bp on bp.BookingID = b.BookingID
	INNER JOIN Pets p ON bp.PetID = p.PetID
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY p.OwnerID
) AS KennelCosts ON o.OwnerID = KennelCosts.OwnerID
LEFT JOIN (
	SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
	FROM Services s
	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	INNER JOIN Pets p ON s.PetID = p.PetID
	INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID AND s.LocationID = stl.LocationID
	GROUP BY p.OwnerID
	) AS ServiceCosts ON o.OwnerID = ServiceCosts.OwnerID;

-- still not working? need to chunk it up

CREATE OR REPLACE VIEW RevenueByOwner AS
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress,
	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o

LEFT JOIN (
	SELECT p.OwnerID, SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
	FROM Bookings b
	INNER JOIN Bookings_Pets bp on bp.BookingID = b.BookingID
	INNER JOIN Pets p ON bp.PetID = p.PetID
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY p.OwnerID
) AS KennelCosts ON o.OwnerID = KennelCosts.OwnerID

LEFT JOIN (
	SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
	FROM Services s
	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	LEFT JOIN Bookings_Pets bp ON b.BookingID = bp.BookingID
	INNER JOIN Pets p ON s.PetID = p.PetID
	INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID AND s.LocationID = stl.LocationID
	GROUP BY p.OwnerID
	) AS ServiceCosts ON o.OwnerID = ServiceCosts.OwnerID;

SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
FROM Services s
LEFT JOIN Bookings b ON s.BookingID = b.BookingID
LEFT JOIN Bookings_Pets bp ON b.BookingID = bp.BookingID
INNER JOIN Pets p ON p.PetID = COALESCE(s.PetID, bp.PetID)
INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID 
	AND stl.LocationID = COALESCE(s.LocationID, b.LocationID)
GROUP BY p.OwnerID;

-- okay finally got it? - coalesce is tricky.
-- point of it is to return the first non-null value of the 
-- function inputs, either PetID from Services table, or if NULL,
-- get it from the booking_pets table, then same for LocationID.

CREATE OR REPLACE VIEW RevenueByOwner AS
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress,
	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o

LEFT JOIN (
	SELECT p.OwnerID, SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
	FROM Bookings b
	INNER JOIN Bookings_Pets bp on bp.BookingID = b.BookingID
	INNER JOIN Pets p ON bp.PetID = p.PetID
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY p.OwnerID
) AS KennelCosts ON o.OwnerID = KennelCosts.OwnerID

LEFT JOIN (
	SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
	FROM Services s

	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	LEFT JOIN Bookings_Pets bp ON b.BookingID = bp.BookingID
	INNER JOIN Pets p ON p.PetID = COALESCE(s.PetID, bp.PetID)
	INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID 
		AND stl.LocationID = COALESCE(s.LocationID, b.LocationID)
	GROUP BY p.OwnerID
	) AS ServiceCosts ON o.OwnerID = ServiceCosts.OwnerID;

-- the above ended up breaking after some structure changes
-- to meet business rules had to break it apart and figure
-- out why total revenue went above $3000 as monthly revenue
-- did not exceed that amount.
-- actually wasn't that, it was never right in the first place,
-- the doubled up kennel was being counted twice as bookings_pets
-- is being used in joins in second subquery.

-- no issue with first part just retrieving Owner data
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress
--	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o;

-- this section was joined to 
SELECT SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
FROM Bookings b
INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
-- GROUP BY b.OwnerID;

-- this query was an issue, cannot involve bookings_pets
-- otherwise price gets double counted for shared kennel.
-- must left join bookings and pets onto ALL services provided,
-- then inner join to pricing table on the composite primary key,
-- BUT LocationID lives across services and bookings so need
-- coalesce to provide it for determining ServicePrice.
SELECT 
	COALESCE(b.OwnerID, p.OwnerID) AS OwnerID, 
	SUM(stl.ServicePrice) AS Total
FROM Services s
LEFT JOIN Bookings b ON s.BookingID = b.BookingID
LEFT JOIN Pets p ON s.PetID = p.PetID
INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID 
	AND stl.LocationID = COALESCE(s.LocationID, b.LocationID)
GROUP BY OwnerID;

-- I arrived at this after I submitted the assessment, I think it's actually correct?
CREATE OR REPLACE VIEW RevenueByOwner AS
SELECT 
	o.OwnerFirstName,
	o.OwnerLastName,
	o.OwnerPhone,
	o.OwnerAddress,
	COALESCE(KennelCosts.Total, 0) + COALESCE(ServiceCosts.Total, 0) AS TotalRevenue
FROM Owners o

LEFT JOIN (
	SELECT b.OwnerID, SUM(DATEDIFF(b.BookingEndDate, b.BookingStartDate) * k.DailyPrice) AS Total
	FROM Bookings b
	INNER JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	GROUP BY b.OwnerID
) AS KennelCosts ON o.OwnerID = KennelCosts.OwnerID

LEFT JOIN (
	SELECT p.OwnerID, SUM(stl.ServicePrice) AS Total
	FROM Services s
	LEFT JOIN Bookings b ON s.BookingID = b.BookingID
	LEFT JOIN Bookings_Pets bp ON b.BookingID = bp.BookingID
	INNER JOIN Pets p ON p.PetID = COALESCE(s.PetID, bp.PetID)
	INNER JOIN ServiceTypes_Locations stl ON s.ServiceTypeID = stl.ServiceTypeID 
		AND stl.LocationID = COALESCE(s.LocationID, b.LocationID)
	GROUP BY p.OwnerID
) AS ServiceCosts ON o.OwnerID = ServiceCosts.OwnerID;

SELECT * FROM RevenueByOwner
ORDER BY TotalRevenue DESC;

SELECT SUM(TotalRevenue) FROM RevenueByOwner;