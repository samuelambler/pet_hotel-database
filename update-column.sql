-- update default value based on value in another column --
UPDATE Pets
SET PreviousIssues = "Owner always picks up late."
WHERE OwnerID = (
	SELECT OwnerID
	FROM Owners
	WHERE OwnerFirstName = "Michael" AND OwnerLastName = "Davis"
);
SELECT * FROM Pets;