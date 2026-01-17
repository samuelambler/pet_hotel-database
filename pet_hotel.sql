CREATE DATABASE IF NOT EXISTS pet_hotel;
DROP TABLE IF EXISTS Services;
DROP TABLE IF EXISTS Bookings_Pets;
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS ServiceTypes_Locations;
DROP TABLE IF EXISTS ServiceTypes;
DROP TABLE IF EXISTS Kennels;
DROP TABLE IF EXISTS Locations;
DROP TABLE IF EXISTS Pets;
DROP TABLE IF EXISTS Vets;
DROP TABLE IF EXISTS Owners;

CREATE TABLE IF NOT EXISTS Owners (
	OwnerID INT NOT NULL AUTO_INCREMENT,
	OwnerFirstName VARCHAR(255),
	OwnerLastName VARCHAR(255) NOT NULL,
	OwnerPhone VARCHAR(10) NOT NULL,
	OwnerAddress VARCHAR(255),
	EmergencyFirstName VARCHAR(255),
	EmergencyLastName VARCHAR(255),
	EmergencyPhone VARCHAR(10),
	EmergencyRelation VARCHAR(255),
	PRIMARY KEY (OwnerID)
);

CREATE TABLE IF NOT EXISTS Vets (
	VetID INT NOT NULL AUTO_INCREMENT,
	VetClinicName VARCHAR(255),
	VetPhone VARCHAR(10),
	VetAddress VARCHAR(255),
	PRIMARY KEY (VetID)
);

CREATE TABLE IF NOT EXISTS Pets (
	PetID INT NOT NULL AUTO_INCREMENT,
	OwnerID INT NOT NULL,
	VetID INT NOT NULL,
	PetName VARCHAR(255) NOT NULL,
	PetSpecies ENUM("Dog", "Cat") NOT NULL,
	PetBreed VARCHAR(255),
	PetDOB DATE,
	LastVaccinationDate DATE NOT NULL,
	VaccinationType VARCHAR(255),
	PRIMARY KEY (PetID),
	FOREIGN KEY (OwnerID) REFERENCES Owners(OwnerID),
	FOREIGN KEY (VetID) REFERENCES Vets(VetID)
);

-- vaccination constraint to meet business rule about in date vaccinations 
DELIMITER //
CREATE TRIGGER validate_pet_vaccination_update
BEFORE UPDATE ON Pets
FOR EACH ROW
BEGIN
	IF NEW.LastVaccinationDate < (CURRENT_DATE - INTERVAL 2 YEAR) THEN
		SIGNAL SQLSTATE "45000"
		SET MESSAGE_TEXT = "Update Rejected: New vaccination date is older than 2 years.";
	END IF;
END //
DELIMITER;

CREATE TABLE IF NOT EXISTS Locations (
	LocationID INT NOT NULL AUTO_INCREMENT,
	LocationName VARCHAR(255),
	LocationAddress VARCHAR(255),
	LocationState VARCHAR(255),
	PRIMARY KEY (LocationID)
);

CREATE TABLE IF NOT EXISTS Kennels (
	KennelID INT NOT NULL,
	LocationID INT NOT NULL,
	KennelType VARCHAR(255),
	DailyPrice DECIMAL(6, 2),
	Species ENUM("Dog", "Cat"),
	PRIMARY KEY (KennelID, LocationID),
	FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);

CREATE TABLE IF NOT EXISTS ServiceTypes (
	ServiceTypeID INT NOT NULL AUTO_INCREMENT,
	ServiceType VARCHAR(255),
	PRIMARY KEY (ServiceTypeID)
);

CREATE TABLE IF NOT EXISTS ServiceTypes_Locations (
	ServiceTypeID INT NOT NULL,
	LocationID INT NOT NULL,
	ServicePrice DECIMAL(6, 2),
	PRIMARY KEY (ServiceTypeID, LocationID),
	FOREIGN KEY (ServiceTypeID) REFERENCES ServiceTypes(ServiceTypeID),
	FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);

CREATE TABLE IF NOT EXISTS Employees (
	EmployeeID INT NOT NULL AUTO_INCREMENT,
	LocationID INT NOT NULL,
	EmployeeFirstName VARCHAR(255),
	EmployeeLastName VARCHAR(255),
	EmployeePhone VARCHAR(10),
	EmployeeAddress VARCHAR(255),
	EmployeeType ENUM("Full Time", "Part Time", "Casual"),
	EmployeeManager INT,
	PRIMARY KEY (EmployeeID),
	FOREIGN KEY (EmployeeManager) REFERENCES Employees(EmployeeID),
	FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);

CREATE TABLE IF NOT EXISTS Bookings (
	BookingID INT NOT NULL AUTO_INCREMENT,
	OwnerID INT NOT NULL,
	KennelID INT,
	LocationID INT NOT NULL,
	EmployeeID INT,
	BookingStartDate DATE NOT NULL,
	BookingEndDate DATE NOT NULL,
	PRIMARY KEY (BookingID),
	FOREIGN KEY (OwnerID) REFERENCES Owners(OwnerID),
	FOREIGN KEY (KennelID, LocationID) REFERENCES Kennels(KennelID, LocationID),
	FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE IF NOT EXISTS Bookings_Pets (
	BookingID INT NOT NULL,
	PetID INT NOT NULL,
	PRIMARY KEY (BookingID, PetID),
	FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID),
	FOREIGN KEY (PetID) REFERENCES Pets(PetID)
);

-- second constraint as trigger for vaccination checking expiry 
-- similar to previous vaccination constraint but both required.
-- first ensures pets without recent vaccination record cannot stay,
-- this one ensures no booking can be made for an existing pet in system.
DELIMITER //
CREATE TRIGGER validate_booking_vaccination
BEFORE INSERT ON Bookings_Pets
FOR EACH ROW
BEGIN
	DECLARE vaccine_date DATE;
	DECLARE booking_end DATE;
	
	-- restricting this to a max of one year 11 months, for simplicity
	SELECT LastVaccinationDate INTO vaccine_date 
	FROM Pets 
	WHERE PetID = NEW.PetID;

	SELECT BookingEndDate INTO booking_end 
	FROM Bookings 
	WHERE BookingID = NEW.BookingID;

	IF (vaccine_date + INTERVAL 23 MONTH) < booking_end THEN
		SIGNAL SQLSTATE "45000"
		SET MESSAGE_TEXT = "Booking Rejected: Vaccination expires before or within 1 month of the stay.";
	END IF;
END //
DELIMITER ;

CREATE TABLE IF NOT EXISTS Services (
	ServiceID INT NOT NULL AUTO_INCREMENT,
	PetID INT,
	LocationID INT,
	ServiceTypeID INT NOT NULL,
	EmployeeID INT NOT NULL,
	BookingID INT,
	ServiceDate DATE NOT NULL,
	PRIMARY KEY (ServiceID),
	CONSTRAINT check_bookingid 
    CHECK (
      (BookingID IS NOT NULL AND PetID IS NULL AND LocationID IS NULL) OR 
      (BookingID IS NULL AND PetID IS NOT NULL AND LocationID IS NOT NULL)
    ),
	FOREIGN KEY (PetID) REFERENCES Pets(PetID),
	FOREIGN KEY (ServiceTypeID) REFERENCES ServiceTypes(ServiceTypeID),
	FOREIGN KEY (LocationID) REFERENCES Locations(LocationID),
	FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
	FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID)
);

-- additional constraints to meet business rules written later in assignment

-- ridiculous and annoying complex constraint to not 
-- allow more than two pets into a kennel at a time.
DELIMITER //
CREATE TRIGGER limit_pets_per_kennel_total
BEFORE INSERT ON Bookings_Pets
FOR EACH ROW
BEGIN
	DECLARE current_pet_count INT;
	DECLARE new_start_date DATE;
	DECLARE new_end_date DATE;
	DECLARE new_kennel_id INT;
	DECLARE new_loc_id INT;

	SELECT BookingStartDate, BookingEndDate, KennelID, LocationID 
	INTO new_start_date, new_end_date, new_kennel_id, new_loc_id
	FROM Bookings 
	WHERE BookingID = NEW.BookingID;

	SELECT COUNT(bp.PetID) INTO current_pet_count
	FROM Bookings_Pets bp
	JOIN Bookings b ON bp.BookingID = b.BookingID
	WHERE b.KennelID = new_kennel_id 
		AND b.LocationID = new_loc_id
		AND (new_start_date < b.BookingEndDate AND new_end_date > b.BookingStartDate);

	IF current_pet_count >= 2 THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Booking Rejected: Kennel is at maximum capacity (2 pets).';
	END IF;
END //
DELIMITER ;

-- pretty simple check for PetSpecies
-- kennels reserved for either cats or dogs
DELIMITER //
CREATE TRIGGER validate_kennel_species
BEFORE INSERT ON Bookings_Pets
FOR EACH ROW
BEGIN
	DECLARE pet_species VARCHAR(3);
	DECLARE kennel_species VARCHAR(3);

	SELECT PetSpecies INTO pet_species
	FROM Pets
	WHERE PetID = NEW.PetID;

	SELECT k.Species INTO kennel_species
	FROM Bookings b
	JOIN Kennels k ON b.KennelID = k.KennelID AND b.LocationID = k.LocationID
	WHERE b.BookingID = NEW.BookingID;

	IF pet_species <> kennel_species THEN
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Booking Rejected: Pet species does not match kennel species requirement.';
	END IF;
END //
DELIMITER ;

-- trigger to automatically write a standard grooming on
-- the last day of any kennel stay.
DELIMITER //
CREATE TRIGGER last_day_grooming_service
BEFORE INSERT ON Bookings_Pets
FOR EACH ROW
BEGIN
	DECLARE employee INT;
	DECLARE last_day_of_booking DATE;

	SELECT EmployeeID, BookingEndDate INTO employee, last_day_of_booking
	FROM Bookings
	WHERE BookingID = NEW.BookingID;

	INSERT INTO Services (ServiceTypeID, EmployeeID, BookingID, ServiceDate)	
	VALUES (6, employee, NEW.BookingID, last_day_of_booking);
END //
DELIMITER ;