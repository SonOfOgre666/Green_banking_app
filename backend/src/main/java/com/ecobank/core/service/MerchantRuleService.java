package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.MerchantRule;
import com.ecobank.core.repository.MerchantRuleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class MerchantRuleService {

    private final MerchantRuleRepository merchantRuleRepository;

    /**
     * Auto-categorize a transaction based on merchant name
     * Returns the matched category or empty if no rule matches
     */
    public Optional<Category> categorizeMerchant(String merchantName) {
        if (merchantName == null || merchantName.isBlank()) {
            return Optional.empty();
        }

        return merchantRuleRepository.findMatchingRule(merchantName)
                .map(MerchantRule::getCategory);
    }

    /**
     * Create a new merchant rule
     */
    public MerchantRule createRule(String merchantPattern, Category category, Integer priority) {
        MerchantRule rule = MerchantRule.builder()
                .merchantPattern(merchantPattern)
                .category(category)
                .priority(priority != null ? priority : 0)
                .isActive(true)
                .build();

        log.info("Created merchant rule: {} -> {}", merchantPattern, category.getName());
        return merchantRuleRepository.save(rule);
    }

    /**
     * Update merchant rule
     */
    public MerchantRule updateRule(MerchantRule rule) {
        return merchantRuleRepository.save(rule);
    }

    /**
     * Find merchant rule by ID
     */
    public Optional<MerchantRule> findById(UUID id) {
        return merchantRuleRepository.findById(id);
    }
}
