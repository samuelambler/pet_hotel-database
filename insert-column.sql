-- Insert new column on a table with default value --
ALTER TABLE Pets ADD PreviousIssues VARCHAR(255) DEFAULT "None";
SELECT * FROM Pets;