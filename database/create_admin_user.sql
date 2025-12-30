-- Create Admin User for Green Banking App
-- This script checks if an admin user exists, and creates one if not
-- Default credentials:
--   Email: admin@ecobank.fr
--   Password: Admin123!

DO $$
DECLARE
    admin_count INTEGER;
    new_user_id UUID;
BEGIN
    -- Check if any admin user exists
    SELECT COUNT(*) INTO admin_count
    FROM users
    WHERE role = 'ADMIN';

    IF admin_count = 0 THEN
        -- No admin exists, create one
        RAISE NOTICE 'No admin user found. Creating admin account...';

        -- Insert admin user
        -- Password hash for "Admin123!" using BCrypt
        INSERT INTO users (
            email,
            password_hash,
            first_name,
            last_name,
            full_name,
            phone_number,
            role,
            is_active,
            preferences
        ) VALUES (
            'admin@ecobank.fr',
            '$2a$10$YourActualBcryptHashHere', -- This will be replaced by backend
            'Admin',
            'Système',
            'Admin Système',
            '+33 1 00 00 00 00',
            'ADMIN',
            true,
            '{"carbonBudget": 200000}'::jsonb
        )
        RETURNING id INTO new_user_id;

        -- Create default account for admin
        INSERT INTO accounts (
            user_id,
            name,
            account_type,
            currency,
            balance,
            is_active
        ) VALUES (
            new_user_id,
            'Compte Admin',
            'CHECKING',
            'EUR',
            0.00,
            true
        );

        RAISE NOTICE '✅ Admin user created successfully!';
        RAISE NOTICE 'Email: admin@ecobank.fr';
        RAISE NOTICE 'Password: Admin123!';
        RAISE NOTICE '⚠️  IMPORTANT: Change this password after first login!';
    ELSE
        RAISE NOTICE 'Admin user(s) already exist. Count: %', admin_count;

        -- Show existing admin emails
        FOR admin_email IN
            SELECT email FROM users WHERE role = 'ADMIN'
        LOOP
            RAISE NOTICE '  - %', admin_email;
        END LOOP;
    END IF;
END $$;
