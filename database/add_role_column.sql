-- Add role column to users table
-- This migration adds the role field that was missing from the original schema

-- Add role column if it doesn't exist
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_name = 'users'
        AND column_name = 'role'
    ) THEN
        ALTER TABLE users ADD COLUMN role VARCHAR(20) DEFAULT 'USER';

        -- Update existing users to have USER role
        UPDATE users SET role = 'USER' WHERE role IS NULL;

        RAISE NOTICE 'Role column added successfully';
    ELSE
        RAISE NOTICE 'Role column already exists';
    END IF;
END $$;

-- Optionally create an index on role for performance
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

-- Verify the change
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'users' AND column_name = 'role';
