package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.EmissionFactor;
import com.ecobank.core.repository.CategoryRepository;
import com.ecobank.core.repository.EmissionFactorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.HashMap;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class CarbonCalculatorService {

    private final EmissionFactorRepository emissionFactorRepository;
    private final CategoryRepository categoryRepository;

    // Default emission factors if not in database (gCO2e/EUR as per enhanced schema)
    private static final Map<String, BigDecimal> DEFAULT_FACTORS = new HashMap<>();

    static {
        DEFAULT_FACTORS.put("ALIMENTATION", new BigDecimal("500"));
        DEFAULT_FACTORS.put("TRANSPORT", new BigDecimal("2100"));
        DEFAULT_FACTORS.put("ACHATS", new BigDecimal("800"));
        DEFAULT_FACTORS.put("ENERGIE", new BigDecimal("1700"));
        DEFAULT_FACTORS.put("SERVICES", new BigDecimal("300"));
        DEFAULT_FACTORS.put("AUTRE", new BigDecimal("500"));
    }

    public BigDecimal calculateCarbonFootprint(BigDecimal amount, String categoryName) {
        BigDecimal emissionFactor = getEmissionFactor(categoryName);

        // Calculate: amount * emission_factor (gCO2e)
        return amount.multiply(emissionFactor)
                .setScale(2, RoundingMode.HALF_UP);
    }

    public BigDecimal getEmissionFactor(String categoryName) {
        return categoryRepository.findByName(categoryName.toUpperCase())
                .flatMap(category -> emissionFactorRepository.findActiveFactorByCategory(category))
                .map(EmissionFactor::getFactorValue)
                .orElseGet(() -> DEFAULT_FACTORS.getOrDefault(
                    categoryName.toUpperCase(),
                    new BigDecimal("500") // Default factor in gCO2e/EUR
                ));
    }
}