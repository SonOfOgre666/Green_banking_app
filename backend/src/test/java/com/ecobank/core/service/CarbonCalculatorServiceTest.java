package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.EmissionFactor;
import com.ecobank.core.repository.CategoryRepository;
import com.ecobank.core.repository.EmissionFactorRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class CarbonCalculatorServiceTest {

    @Mock
    private EmissionFactorRepository emissionFactorRepository;

    @Mock
    private CategoryRepository categoryRepository;

    @InjectMocks
    private CarbonCalculatorService carbonCalculatorService;

    private Category alimentationCategory;
    private Category transportCategory;
    private EmissionFactor alimentationFactor;
    private EmissionFactor transportFactor;

    @BeforeEach
    void setUp() {
        // Setup categories
        alimentationCategory = Category.builder()
                .name("ALIMENTATION")
                .nameFr("Alimentation")
                .description("Food and groceries")
                .build();

        transportCategory = Category.builder()
                .name("TRANSPORT")
                .nameFr("Transport")
                .description("Transportation")
                .build();

        // Setup emission factors (gCO2e/EUR)
        alimentationFactor = EmissionFactor.builder()
                .category(alimentationCategory)
                .factorValue(new BigDecimal("500"))
                .unit("gCO2e/EUR")
                .effectiveDate(LocalDate.now())
                .build();

        transportFactor = EmissionFactor.builder()
                .category(transportCategory)
                .factorValue(new BigDecimal("2100"))
                .unit("gCO2e/EUR")
                .effectiveDate(LocalDate.now())
                .build();
    }

    @Test
    void testCalculateCarbonFootprint_WithDatabaseFactor() {
        // Arrange
        BigDecimal amount = new BigDecimal("100.00");
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "ALIMENTATION");

        // Assert
        assertEquals(new BigDecimal("50000.00"), result); // 100 * 500 = 50000 gCO2e
        verify(categoryRepository, times(1)).findByName("ALIMENTATION");
    }

    @Test
    void testCalculateCarbonFootprint_WithDefaultFactor() {
        // Arrange
        BigDecimal amount = new BigDecimal("100.00");
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.empty());

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "ALIMENTATION");

        // Assert
        assertEquals(new BigDecimal("50000.00"), result); // Default factor is 500 gCO2e/EUR
        verify(categoryRepository, times(1)).findByName("ALIMENTATION");
    }

    @Test
    void testCalculateCarbonFootprint_HighEmissionCategory() {
        // Arrange
        BigDecimal amount = new BigDecimal("50.00");
        when(categoryRepository.findByName("TRANSPORT"))
                .thenReturn(Optional.of(transportCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(transportCategory))
                .thenReturn(Optional.of(transportFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "TRANSPORT");

        // Assert
        assertEquals(new BigDecimal("105000.00"), result); // 50 * 2100 = 105000 gCO2e
    }

    @Test
    void testCalculateCarbonFootprint_SmallAmount() {
        // Arrange
        BigDecimal amount = new BigDecimal("5.50");
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "ALIMENTATION");

        // Assert
        assertEquals(new BigDecimal("2750.00"), result); // 5.50 * 500 = 2750 gCO2e
    }

    @Test
    void testGetEmissionFactor_ExistingCategory() {
        // Arrange
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal factor = carbonCalculatorService.getEmissionFactor("ALIMENTATION");

        // Assert
        assertEquals(new BigDecimal("500"), factor);
    }

    @Test
    void testGetEmissionFactor_NonExistingCategory() {
        // Arrange
        when(categoryRepository.findByName("UNKNOWN"))
                .thenReturn(Optional.empty());

        // Act
        BigDecimal factor = carbonCalculatorService.getEmissionFactor("UNKNOWN");

        // Assert
        assertEquals(new BigDecimal("500"), factor); // Default factor 500 gCO2e/EUR
    }

    @Test
    void testCalculateCarbonFootprint_CaseInsensitive() {
        // Arrange
        BigDecimal amount = new BigDecimal("100.00");
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "alimentation");

        // Assert
        assertEquals(new BigDecimal("50000.00"), result);
        verify(categoryRepository, times(1)).findByName("ALIMENTATION");
    }

    @Test
    void testCalculateCarbonFootprint_ZeroAmount() {
        // Arrange
        BigDecimal amount = BigDecimal.ZERO;
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "ALIMENTATION");

        // Assert
        assertEquals(BigDecimal.ZERO.setScale(2), result);
    }

    @Test
    void testCalculateCarbonFootprint_Precision() {
        // Arrange
        BigDecimal amount = new BigDecimal("33.33");
        when(categoryRepository.findByName("ALIMENTATION"))
                .thenReturn(Optional.of(alimentationCategory));
        when(emissionFactorRepository.findActiveFactorByCategory(alimentationCategory))
                .thenReturn(Optional.of(alimentationFactor));

        // Act
        BigDecimal result = carbonCalculatorService.calculateCarbonFootprint(amount, "ALIMENTATION");

        // Assert
        assertEquals(2, result.scale()); // Should have 2 decimal places
        assertEquals(new BigDecimal("16665.00"), result); // 33.33 * 500 = 16665
    }
}
