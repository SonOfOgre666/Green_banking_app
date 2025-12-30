package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.User;
import com.ecobank.core.repository.CategoryRepository;
import com.ecobank.core.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.lang.NonNull;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserService {

    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final PasswordEncoder passwordEncoder;

    public @NonNull User createUser(@NonNull User user) {
        @SuppressWarnings("null")
        User saved = userRepository.save(user);
        return saved;
    }

    public Optional<User> findByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    public @NonNull User getUserById(@NonNull UUID userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }

    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    public @NonNull User updateUser(@NonNull UUID userId, @NonNull User userDetails) {
        User user = getUserById(userId);
        if (userDetails.getFirstName() != null) user.setFirstName(userDetails.getFirstName());
        if (userDetails.getLastName() != null) user.setLastName(userDetails.getLastName());
        if (userDetails.getPhoneNumber() != null) user.setPhoneNumber(userDetails.getPhoneNumber());
        @SuppressWarnings("null")
        User updated = userRepository.save(user);
        return updated;
    }

    public void deleteUser(@NonNull UUID userId) {
        userRepository.deleteById(userId);
    }

    public User updateProfile(UUID userId, Map<String, Object> input) {
        User user = getUserById(userId);

        if (input.containsKey("firstName")) {
            user.setFirstName((String) input.get("firstName"));
        }
        if (input.containsKey("lastName")) {
            user.setLastName((String) input.get("lastName"));
        }
        if (input.containsKey("phoneNumber")) {
            user.setPhoneNumber((String) input.get("phoneNumber"));
        }

        User saved = userRepository.save(user);
        log.info("Updated profile for user {}", userId);
        return saved;
    }

    public Boolean changePassword(String email, String oldPassword, String newPassword) {
        User user = findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        // Verify old password
        if (!passwordEncoder.matches(oldPassword, user.getPasswordHash())) {
            throw new RuntimeException("Invalid old password");
        }

        // Update password
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        log.info("Password changed for user {}", email);
        return true;
    }

    public User updateCarbonBudget(UUID userId, BigDecimal budget) {
        User user = getUserById(userId);

        // Store carbon budget in preferences
        Map<String, Object> preferences = user.getPreferences();
        preferences.put("carbonBudget", budget);
        user.setPreferences(preferences);

        User saved = userRepository.save(user);
        log.info("Updated carbon budget for user {} to {} gCO2e", userId, budget);
        return saved;
    }

    public Optional<Category> findCategoryByName(String name) {
        return categoryRepository.findByName(name.toUpperCase());
    }
}
