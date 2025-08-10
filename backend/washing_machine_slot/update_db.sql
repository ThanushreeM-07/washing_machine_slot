-- Update existing database to add floor and machine_type columns
USE washing_machine_db;

-- Add new columns if they don't exist
ALTER TABLE slots 
ADD COLUMN IF NOT EXISTS floor INT DEFAULT 1,
ADD COLUMN IF NOT EXISTS machine_type ENUM('automatic', 'normal') DEFAULT 'normal';

-- Update existing records with default values
UPDATE slots SET floor = 1, machine_type = 'automatic' WHERE floor IS NULL;

-- Drop old unique constraint and add new one
ALTER TABLE slots DROP INDEX IF EXISTS unique_slot;
ALTER TABLE slots ADD UNIQUE KEY unique_slot (date, time, floor, machine_type);

-- Clear existing data and insert new floor-wise data
DELETE FROM slots;

-- Insert slots for automatic floors (1, 6, 13) and normal floors (2-5, 7-12, 14)
INSERT IGNORE INTO slots (date, time, floor, machine_type)
SELECT date_val, time_val, floor_val, machine_type_val FROM (
  SELECT CURDATE() as date_val UNION SELECT DATE_ADD(CURDATE(), INTERVAL 1 DAY)
) dates
CROSS JOIN (
  SELECT '00:00:00' as time_val UNION SELECT '01:00:00' UNION SELECT '02:00:00' UNION SELECT '03:00:00' UNION
  SELECT '04:00:00' UNION SELECT '05:00:00' UNION SELECT '06:00:00' UNION SELECT '07:00:00' UNION
  SELECT '08:00:00' UNION SELECT '09:00:00' UNION SELECT '10:00:00' UNION SELECT '11:00:00' UNION
  SELECT '12:00:00' UNION SELECT '13:00:00' UNION SELECT '14:00:00' UNION SELECT '15:00:00' UNION
  SELECT '16:00:00' UNION SELECT '17:00:00' UNION SELECT '18:00:00' UNION SELECT '19:00:00' UNION
  SELECT '20:00:00' UNION SELECT '21:00:00' UNION SELECT '22:00:00' UNION SELECT '23:00:00'
) times
CROSS JOIN (
  SELECT 1 as floor_val, 'automatic' as machine_type_val UNION
  SELECT 6, 'automatic' UNION SELECT 13, 'automatic' UNION
  SELECT 2, 'normal' UNION SELECT 3, 'normal' UNION SELECT 4, 'normal' UNION SELECT 5, 'normal' UNION
  SELECT 7, 'normal' UNION SELECT 8, 'normal' UNION SELECT 9, 'normal' UNION SELECT 10, 'normal' UNION
  SELECT 11, 'normal' UNION SELECT 12, 'normal' UNION SELECT 14, 'normal'
) floors;