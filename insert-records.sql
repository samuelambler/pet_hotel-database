-- Record insertion into pet_hotel tables --

INSERT INTO Owners (
	OwnerFirstName,
	OwnerLastName,
	OwnerPhone,
	OwnerAddress,
	EmergencyFirstName,
	EmergencyLastName,
	EmergencyPhone,
	EmergencyRelation
) VALUES
	("John", "Smith", "0412345678", "123 Maple St", "Jane", "Smith", "0412345679", "Spouse"),
	("Alice", "Brown", "0422345678", "456 Oak Ave", "Robert", "Brown", "0422345670", "Parent"),
	("Michael", "Davis", "0432345678", "789 Pine Rd", "Sarah", "Davis", "0432345671", "Sibling"),
	("Emily", "Wilson", "0442345678", "101 Cedar Ln", "David", "Wilson", "0442345672", "Spouse"),
	("Chris", "Miller", "0452345678", "202 Birch Dr", "Karen", "James", "0452345673", "Friend"),
	("Jessica", "Taylor", "0462345678", "303 Elm St", "Thomas", "Taylor", "0462345674", "Parent"),
	("Matthew", "Anderson", "0472345678", "404 Spruce Ct", "Laura", "Anderson", "0472345675", "Spouse"),
	("Olivia", "Thomas", "0482345678", "505 Willow Way", "James", "Thomas", "0482345676", "Sibling"),
	("Daniel", "Jackson", "0492345678", "606 Ash Blvd", "Mary", "Tellerson", "0492345677", "Friend"),
	("Sophia", "White", "0402345678", "707 Poplar Ter", "William", "White", "0402345679", "Parent");

INSERT INTO Vets (VetClinicName, VetPhone, VetAddress) VALUES
	("Lort Smith", "0399887766", "24 Villiers St North Melbourne VIC 3051"),
	("Port Melbourne Vet", "0399887755", "109 Bay St Port Melbourne VIC 3207"),
	("Advanced Vetcare", "0399887744", "26 Robertson St Kensington VIC 3031"),
	("Moorabbin Veterinary Hospital", "0399887733", "328 South Road Hampton East VIC 3188"),
	("Kensington Veterinary Clinic", "0399887722", "45 Epsom Rd Kensington VIC 3031"),
	("Melbourne Animal Physiotherapy", "0399887711", "26 Robertson St Kensington VIC 3031"),
	("Hobsons Bay Veterinary Clinic", "0399887700", "318 Melbourne Rd Newport VIC 3015");

INSERT INTO Pets (
	OwnerID,
	VetID,
	PetName,
	PetSpecies,
	PetBreed,
	PetDOB,
	LastVaccinationDate,
	VaccinationType
) VALUES
	(1, 1, "Chuck", "Dog", "Dachshund", "2020-05-15", "2025-06-01", "C5"),
	(2, 2, "Daisy", "Cat", "Siamese", "2021-02-10", "2025-01-20", "F3"),
	(3, 3, "Echo", "Dog", "Beagle", "2019-11-22", "2025-08-15", "C5"),
	(3, 3, "Dave", "Dog", "Labrador", "2021-11-30", "2025-08-11", "C5"),
	(4, 4, "Kelly", "Cat", "Maine Coon", "2022-08-30", "2025-03-10", "F4"),
	(5, 5, "Geordie", "Dog", "Poodle", "2018-04-05", "2025-09-12", "C4"),
	(6, 5, "Eddie", "Dog", "Dachshund", "2023-01-12", "2025-02-14", "C5"),
	(7, 5, "Barry", "Dog", "German Shepherd", "2017-07-19", "2025-10-05", "C5"),
	(8, 6, "Max", "Dog", "Corgi", "2020-12-01", "2025-05-20", "C5"),
	(9, 7, "David", "Cat", "Lop", "2022-03-25", "2025-07-30", "F4"),
	(10, 7, "Alan", "Dog", "Golden Retriever", "2021-06-14", "2025-11-01", "C5");

INSERT INTO Locations (LocationName, LocationAddress, LocationState) VALUES
	("North Melbourne", "101 North St North Melbourne VIC 3051", "VIC"),
	("Port Melbourne", "202 South Rd Port Melbourne VIC 3207", "VIC"),
	("Caulfield", "303 East Blvd Caulfield VIC 3162", "VIC"),
	("Manly", "404 West Ave Manly NSW 2095", "NSW"),
	("Morningside", "505 City Ln Morningside QLD 4170", "QLD");

INSERT INTO Kennels (KennelID, LocationID, KennelType, DailyPrice, Species) VALUES
	(1, 1, "Small", 35.00, "Dog"),
	(2, 1, "Large", 55.00, "Dog"),
	(1, 2, "Luxury Suite", 95.00, "Cat"),
	(2, 2, "Standard", 45.00, "Dog"),
	(1, 3, "Small", 30.00, "Dog"),
	(2, 3, "Large", 50.00, "Dog"),
	(1, 4, "Standard", 48.00, "Dog"),
	(2, 4, "Luxury Suite", 110.00, "Cat"),
	(1, 5, "Small", 32.00, "Dog"),
	(2, 5, "Large", 52.00, "Cat");

INSERT INTO ServiceTypes (ServiceType) VALUES
	("Ear Cleaning"),
	("Nail Trimming"),
	("Teeth Brushing"),
	("Hydrobath"),
	("De-shedding Treatment"),
	("Standard Grooming"),
	("Dog Walking"),
	("Full Clip & Style"),
	("Basic Training Session"),
	("Puppy Daycare");

-- very quick and dirty insert of data, tired of writing these out
-- fun use of cross join
INSERT INTO ServiceTypes_Locations (ServiceTypeID, LocationID, ServicePrice)
	SELECT 
		s.ServiceTypeID, 
		l.LocationID,
		(10.00 + (s.ServiceTypeID * 5.50) + (l.LocationID * 2.25)) 
	FROM ServiceTypes s
	CROSS JOIN Locations l;

INSERT INTO Employees (
	EmployeeFirstName,
	EmployeeLastName,
	EmployeePhone,
	EmployeeAddress,
	EmployeeType,
	EmployeeManager,
	LocationID
) VALUES
	("Sam", "Ambler", "0411111111", "1 Manager Ln, Melbourne VIC 3000", "Full Time", NULL, 1),
	("Melanie", "Lee", "0422222222", "2 Staff Rd, North Melbourne VIC 3051", "Full Time", 1, 1),
	("Paul", "Ryan", "0433333333", "3 Work Way, Port Melbourne VIC 3207", "Part Time", 1, 2),
	("Anna", "Lee", "0444444444", "4 Labour St, Caulfield VIC 3162", "Casual", 2, 3),
	("Sam", "Kent", "0455555555", "5 Job Blvd, Manly NSW 2095", "Full Time", 1, 4),
	("Jake", "Vance", "0466666666", "6 Task Cir, Morningside QLD 4170", "Part Time", 2, 5),
	("Amy", "Hills", "0477777777", "7 Duty Ter, South Melbourne VIC 3205", "Casual", 5, 2),
	("Rick", "Potts", "0488888888", "8 Walker St, Richmond VIC 3121", "Full Time", 1, 3),
	("Grace", "Greene", "0499999999", "9 Farm Rd, Werribee VIC 3030", "Part Time", 8, 1),
	("Daryl", "McAllister", "0410101010", "10 Woods Ln, Eltham VIC 3095", "Casual", 8, 3);

INSERT INTO Bookings (
	OwnerID,
	LocationID,
	KennelID,
	EmployeeID,
	BookingStartDate,
	BookingEndDate
) VALUES
	(1, 1, 2, 2, '2026-02-01', '2026-02-05'),
	(2, 2, 1, 3, '2026-02-02', '2026-02-06'),
	(3, 3, 1, 4, '2026-02-10', '2026-02-12'),
	(4, 4, 2, 5, '2026-03-01', '2026-03-03'),
	(5, 1, 1, 2, '2026-03-05', '2026-03-07'),
	(6, 4, 1, 5, '2026-03-10', '2026-03-15'),
	(7, 2, 2, 3, '2026-03-20', '2026-03-25'),
	(8, 3, 1, 4, '2026-04-01', '2026-04-05'),
	(9, 5, 2, 6, '2026-04-10', '2026-04-12'),
	(10, 5, 1, 6, '2026-04-15', '2026-04-20');

INSERT INTO Bookings_Pets (BookingID, PetID) VALUES
	(1, 1),
	(2, 2),
	(3, 3),
	(3, 4),
	(4, 5),
	(5, 6),
	(6, 7),
	(7, 8),
	(8, 9),
	(9, 10),
	(10, 11);

INSERT INTO Services (
	PetID,
	LocationID,
	ServiceTypeID,
	EmployeeID,
	BookingID,
	ServiceDate
) VALUES
	(NULL, NULL, 6, 2, 1, '2026-02-02'), -- grooming for Chuck
	(NULL, NULL, 6, 2, 1, '2026-02-05'), -- grooming for Chuck
	(NULL, NULL, 2, 3, 2, '2026-02-03'), -- nails for Daisy
	(NULL, NULL, 6, 4, 3, '2026-02-11'), -- grooming for Echo
	(NULL, NULL, 4, 5, 5, '2026-03-02'), -- hydrobath for Kelly
	(NULL, NULL, 1, 7, 7, '2026-03-11'), -- Ear Cleaning for Eddie
	(NULL, NULL, 7, 3, 8, '2026-03-21'), -- Walking for Barry
	(9, 3, 10, 4, NULL, '2026-04-07'), -- daycare for Max (no booking)
	(NULL, NULL, 8, 6, 10, '2026-04-11'), -- teeth for David
	(11, 5, 9, 6, NULL, '2026-04-15'), -- de-shedding for Alan (no booking)
	(NULL, NULL, 8, 2, 6, '2026-03-07'); -- full Clip for Geordie