package com.ecobank.core.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Simple database migration runner
 * Adds missing columns to existing tables
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DatabaseMigration implements CommandLineRunner {

    private final JdbcTemplate jdbcTemplate;

    @Override
    public void run(String... args) {
        log.info("Running database migrations...");

        try {
            addRoleColumnIfMissing();
            log.info("Database migrations completed successfully");
        } catch (Exception e) {
            log.error("Error running database migrations", e);
            // Don't throw exception to prevent app from crashing
            // The column might already exist
        }
    }

    private void addRoleColumnIfMissing() {
        try {
            // Check if role column exists
            String checkSql = "SELECT column_name FROM information_schema.columns " +
                             "WHERE table_name = 'users' AND column_name = 'role'";

            var result = jdbcTemplate.queryForList(checkSql, String.class);

            if (result.isEmpty()) {
                log.info("Adding 'role' column to users table...");

                // Add role column
                jdbcTemplate.execute("ALTER TABLE users ADD COLUMN role VARCHAR(20) DEFAULT 'USER'");

                // Update existing users
                jdbcTemplate.execute("UPDATE users SET role = 'USER' WHERE role IS NULL");

                // Create index
                jdbcTemplate.execute("CREATE INDEX IF NOT EXISTS idx_users_role ON users(role)");

                log.info("Successfully added 'role' column to users table");
            } else {
                log.info("'role' column already exists in users table");
            }
        } catch (Exception e) {
            log.warn("Could not add role column (it might already exist): {}", e.getMessage());
        }
    }
}
