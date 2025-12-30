package com.ecobank.core.repository;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.EmissionFactor;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface EmissionFactorRepository extends JpaRepository<EmissionFactor, UUID> {

    /**
     * Find the current active emission factor for a category
     * (where effective_date <= today and end_date is null or > today)
     */
    @Query("SELECT ef FROM EmissionFactor ef WHERE ef.category = :category " +
           "AND ef.effectiveDate <= :date " +
           "AND (ef.endDate IS NULL OR ef.endDate > :date)")
    Optional<EmissionFactor> findActiveFactorByCategory(
        @Param("category") Category category,
        @Param("date") LocalDate date
    );

    /**
     * Find current active emission factor for category (using today's date)
     */
    default Optional<EmissionFactor> findActiveFactorByCategory(Category category) {
        return findActiveFactorByCategory(category, LocalDate.now());
    }

    /**
     * Find all emission factors for a specific category
     */
    Optional<EmissionFactor> findByCategory(Category category);

    boolean existsByCategory(Category category);
}
