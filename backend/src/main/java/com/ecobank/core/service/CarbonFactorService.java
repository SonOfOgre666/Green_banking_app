package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.EmissionFactor;
import com.ecobank.core.repository.CategoryRepository;
import com.ecobank.core.repository.EmissionFactorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.lang.NonNull;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Transactional
public class CarbonFactorService {

    private final EmissionFactorRepository emissionFactorRepository;
    private final CategoryRepository categoryRepository;

    @PreAuthorize("hasRole('ADMIN')")
    @SuppressWarnings("null")
    public @NonNull EmissionFactor updateCarbonFactor(String categoryName, BigDecimal factor) {
        // Find or create category
        Category category = categoryRepository.findByName(categoryName.toUpperCase())
                .orElseThrow(() -> new IllegalArgumentException("Category not found: " + categoryName));

        // Find existing active emission factor
        Optional<EmissionFactor> existingFactor = emissionFactorRepository.findActiveFactorByCategory(category);

        EmissionFactor emissionFactor;
        if (existingFactor.isPresent()) {
            // End the current factor and create a new one for versioning
            EmissionFactor currentFactor = existingFactor.get();
            currentFactor.setEndDate(LocalDate.now());
            emissionFactorRepository.save(currentFactor);

            // Create new version
            emissionFactor = EmissionFactor.builder()
                    .category(category)
                    .factorValue(factor)
                    .unit("gCO2e/EUR")
                    .source("Admin Update")
                    .effectiveDate(LocalDate.now())
                    .build();
        } else {
            // Create new emission factor
            emissionFactor = EmissionFactor.builder()
                    .category(category)
                    .factorValue(factor)
                    .unit("gCO2e/EUR")
                    .source("Admin Created")
                    .effectiveDate(LocalDate.now())
                    .build();
        }

        return emissionFactorRepository.save(emissionFactor);
    }
}
