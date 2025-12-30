package com.ecobank.core.controller;

import com.ecobank.core.entity.Account;
import com.ecobank.core.entity.User;
import com.ecobank.core.entity.UserRole;
import com.ecobank.core.repository.AccountRepository;
import com.ecobank.core.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

/**
 * One-time admin setup controller
 * Use this to create the first admin user
 *
 * Call: POST http://localhost:8081/api/setup/create-admin
 * Body: {
 *   "email": "admin@ecobank.fr",
 *   "password": "Admin123!",
 *   "firstName": "Admin",
 *   "lastName": "Système"
 * }
 */
@RestController
@RequestMapping("/api/setup")
@RequiredArgsConstructor
@Slf4j
public class AdminSetupController {

    private final UserRepository userRepository;
    private final AccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;

    @PostMapping("/create-admin")
    public ResponseEntity<?> createAdminUser(@RequestBody Map<String, String> request) {
        try {
            String email = request.getOrDefault("email", "admin@ecobank.fr");
            String password = request.getOrDefault("password", "Admin123!");
            String firstName = request.getOrDefault("firstName", "Admin");
            String lastName = request.getOrDefault("lastName", "Système");

            // Check if admin already exists
            long adminCount = userRepository.findAll().stream()
                    .filter(u -> u.getRole() == UserRole.ADMIN)
                    .count();

            if (adminCount > 0) {
                log.warn("Admin user(s) already exist. Count: {}", adminCount);
                return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Admin user(s) already exist. Count: " + adminCount
                ));
            }

            // Check if email is already taken
            if (userRepository.findByEmail(email).isPresent()) {
                return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Email already exists. User might not be admin."
                ));
            }

            // Create admin user
            User admin = User.builder()
                    .email(email)
                    .passwordHash(passwordEncoder.encode(password))
                    .firstName(firstName)
                    .lastName(lastName)
                    .fullName(firstName + " " + lastName)
                    .phoneNumber("+33 1 00 00 00 00")
                    .role(UserRole.ADMIN)
                    .isActive(true)
                    .preferences(new HashMap<>())
                    .twoFactorEnabled(false)
                    .build();

            admin = userRepository.save(admin);

            // Create default account
            Account account = Account.builder()
                    .user(admin)
                    .name("Compte Admin")
                    .accountType("CHECKING")
                    .currency("EUR")
                    .balance(BigDecimal.ZERO)
                    .isActive(true)
                    .build();

            accountRepository.save(account);

            log.info("✅ Admin user created successfully: {}", email);

            return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Admin user created successfully",
                "email", email,
                "password", password,
                "warning", "⚠️ Please change this password after first login!"
            ));

        } catch (Exception e) {
            log.error("Error creating admin user", e);
            return ResponseEntity.internalServerError().body(Map.of(
                "success", false,
                "message", "Error: " + e.getMessage()
            ));
        }
    }

    @GetMapping("/check-admin")
    public ResponseEntity<?> checkAdminExists() {
        long adminCount = userRepository.findAll().stream()
                .filter(u -> u.getRole() == UserRole.ADMIN)
                .count();

        var admins = userRepository.findAll().stream()
                .filter(u -> u.getRole() == UserRole.ADMIN)
                .map(User::getEmail)
                .toList();

        return ResponseEntity.ok(Map.of(
            "adminCount", adminCount,
            "adminEmails", admins,
            "hasAdmin", adminCount > 0
        ));
    }
}
