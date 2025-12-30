package com.ecobank.core.repository;

import com.ecobank.core.entity.MerchantRule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface MerchantRuleRepository extends JpaRepository<MerchantRule, UUID> {

    /**
     * Find all active merchant rules ordered by priority (higher first)
     */
    List<MerchantRule> findByIsActiveTrueOrderByPriorityDesc();

    /**
     * Find matching rule for a merchant name
     */
    @Query("SELECT mr FROM MerchantRule mr WHERE mr.isActive = true " +
           "AND UPPER(:merchantName) LIKE UPPER(mr.merchantPattern) " +
           "ORDER BY mr.priority DESC")
    Optional<MerchantRule> findMatchingRule(@Param("merchantName") String merchantName);
}
