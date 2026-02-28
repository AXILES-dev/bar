-- JOB
INSERT IGNORE INTO jobs (name, label) VALUES ('pearl', 'Pearl');

-- GRADES
INSERT IGNORE INTO job_grades (job_name, grade, name, label, salary) VALUES
('pearl', 0, 'recruit', 'Serveur', 250),
('pearl', 1, 'barman', 'Barman', 350),
('pearl', 2, 'manager', 'Manager', 500),
('pearl', 3, 'boss', 'Patron', 750);

-- SOCIETY (esx_society)
INSERT IGNORE INTO addon_account (name, label, shared) VALUES ('society_pearl', 'Pearl', 1);
INSERT IGNORE INTO addon_inventory (name, label, shared) VALUES ('society_pearl', 'Pearl', 1);
INSERT IGNORE INTO datastore (name, label, shared) VALUES ('society_pearl', 'Pearl', 1);


