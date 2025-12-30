package com.ecobank.core.service;

import com.ecobank.core.entity.*;
import com.ecobank.core.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.lang.NonNull;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class TransactionService {

    private final TransactionRepository transactionRepository;
    private final AccountRepository accountRepository;
    private final CategoryRepository categoryRepository;
    private final CarbonCalculatorService carbonCalculatorService;
    private final MerchantRuleService merchantRuleService;
    private final EmissionFactorRepository emissionFactorRepository;

    @SuppressWarnings("null")
    public @NonNull Transaction createTransaction(UUID userId, BigDecimal amount, String categoryName,
                                        String merchant, String description, String currency) {
        // Get user's first account
        List<Account> accounts = accountRepository.findByUserId(userId);
        if (accounts.isEmpty()) {
            throw new RuntimeException("No account found for user");
        }
        Account account = accounts.get(0);

        // Auto-categorize using merchant rules if category not provided
        Category category = null;
        if (categoryName != null && !categoryName.isBlank()) {
            category = categoryRepository.findByName(categoryName.toUpperCase()).orElse(null);
        }

        // If no category provided or found, try merchant rules
        if (category == null && merchant != null) {
            category = merchantRuleService.categorizeMerchant(merchant).orElse(null);
            log.info("Auto-categorized merchant '{}' to category '{}'",
                     merchant, category != null ? category.getName() : "none");
        }

        // Fallback to AUTRE if still no category
        if (category == null) {
            category = categoryRepository.findByName("AUTRE")
                    .orElseThrow(() -> new RuntimeException("Default category AUTRE not found"));
        }

        // Create transaction
        Transaction transaction = Transaction.builder()
                .account(account)
                .date(OffsetDateTime.now())
                .merchantName(merchant)
                .amount(amount)
                .currency(currency != null && !currency.isBlank() ? currency : "EUR")
                .category(category)
                .paymentMethod("CARD")
                .description(description)
                .build();

        transaction = transactionRepository.save(transaction);

        // Calculate carbon footprint using CarbonCalculatorService
        BigDecimal carbonValue = carbonCalculatorService.calculateCarbonFootprint(amount, category.getName());

        // Get the emission factor used
        EmissionFactor factor = emissionFactorRepository.findActiveFactorByCategory(category).orElse(null);

        // Create carbon tracking record
        Map<String, Object> details = new HashMap<>();
        details.put("amount", amount);
        details.put("category", category.getName());
        details.put("factor_value", factor != null ? factor.getFactorValue() : "default");

        TransactionCarbon carbon = TransactionCarbon.builder()
                .transaction(transaction)
                .carbonValueG(carbonValue)
                .factor(factor)
                .calculationMethod("FACTOR_BASED")
                .detailsJson(details)
                .computedAt(OffsetDateTime.now())
                .build();

        transaction.setTransactionCarbon(carbon);

        @SuppressWarnings("null")
        Transaction saved = transactionRepository.save(transaction);

        log.info("Created transaction: €{} at {} → {} gCO2e", amount, merchant, carbonValue);
        return saved;
    }

    public List<Transaction> getUserTransactions(UUID userId) {
        return transactionRepository.findByUserId(userId);
    }

    public Map<String, Object> getCarbonStats(UUID userId) {
        OffsetDateTime startDate = OffsetDateTime.now().withDayOfMonth(1)
                .withHour(0).withMinute(0).withSecond(0).withNano(0);
        OffsetDateTime endDate = startDate.plusMonths(1);
        
        BigDecimal monthlyCarbon = transactionRepository.getMonthlyCarbonByUserId(userId, startDate, endDate);
        BigDecimal totalCarbon = transactionRepository.getTotalCarbonByUserId(userId);
        
        if (monthlyCarbon == null) monthlyCarbon = BigDecimal.ZERO;
        if (totalCarbon == null) totalCarbon = BigDecimal.ZERO;
        
        BigDecimal budget = new BigDecimal("100000"); // 100kg in grams
        double percentage = monthlyCarbon.divide(budget, 4, RoundingMode.HALF_UP).doubleValue();
        
        int ecoScore = 100;
        if (percentage > 1.25) ecoScore = 0;
        else if (percentage > 1.0) ecoScore = 25;
        else if (percentage > 0.75) ecoScore = 50;
        else if (percentage > 0.5) ecoScore = 75;
        
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalCarbon", totalCarbon.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
        stats.put("monthlyCarbon", monthlyCarbon.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
        stats.put("carbonBudget", budget.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
        stats.put("carbonPercentage", percentage);
        stats.put("ecoScore", ecoScore);
        
        return stats;
    }

    public List<CategoryBreakdown> getCategoryBreakdown(UUID userId) {
        List<Transaction> transactions = transactionRepository.findByUserId(userId);

        // Group by category
        Map<String, List<Transaction>> categoryGroups = new HashMap<>();
        for (Transaction t : transactions) {
            String catName = t.getCategory() != null ? t.getCategory().getName() : "AUTRE";
            categoryGroups.computeIfAbsent(catName, k -> new ArrayList<>()).add(t);
        }

        // Calculate totals
        BigDecimal grandTotalCarbon = BigDecimal.ZERO;
        for (Transaction t : transactions) {
            grandTotalCarbon = grandTotalCarbon.add(t.getCarbonFootprint());
        }

        // Build breakdown
        List<CategoryBreakdown> breakdown = new ArrayList<>();
        for (Map.Entry<String, List<Transaction>> entry : categoryGroups.entrySet()) {
            BigDecimal totalCarbon = BigDecimal.ZERO;
            BigDecimal totalAmount = BigDecimal.ZERO;

            for (Transaction t : entry.getValue()) {
                totalCarbon = totalCarbon.add(t.getCarbonFootprint());
                totalAmount = totalAmount.add(t.getAmount());
            }

            double percentage = grandTotalCarbon.compareTo(BigDecimal.ZERO) > 0
                ? totalCarbon.divide(grandTotalCarbon, 4, RoundingMode.HALF_UP).multiply(BigDecimal.valueOf(100)).doubleValue()
                : 0.0;

            CategoryBreakdown item = new CategoryBreakdown();
            item.setCategory(entry.getKey());
            item.setTotalCarbon(totalCarbon.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
            item.setTotalAmount(totalAmount);
            item.setTransactionCount(entry.getValue().size());
            item.setPercentage(percentage);
            breakdown.add(item);
        }

        return breakdown;
    }

    public Transaction updateTransaction(UUID id, Map<String, Object> input) {
        Transaction transaction = transactionRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Transaction not found"));

        // Update fields if provided
        if (input.containsKey("amount")) {
            transaction.setAmount(new BigDecimal(input.get("amount").toString()));
        }
        if (input.containsKey("merchant")) {
            transaction.setMerchantName((String) input.get("merchant"));
        }
        if (input.containsKey("currency")) {
            transaction.setCurrency((String) input.get("currency"));
        }
        if (input.containsKey("category")) {
            String categoryName = (String) input.get("category");
            Category category = categoryRepository.findByName(categoryName.toUpperCase())
                    .orElseGet(() -> categoryRepository.findByName("AUTRE")
                            .orElseThrow(() -> new RuntimeException("Default category not found")));
            transaction.setCategory(category);
        }

        // Recalculate carbon if amount or category changed
        if (input.containsKey("amount") || input.containsKey("category")) {
            BigDecimal carbonValue = carbonCalculatorService.calculateCarbonFootprint(
                    transaction.getAmount(),
                    transaction.getCategory().getName()
            );

            EmissionFactor factor = emissionFactorRepository
                    .findActiveFactorByCategory(transaction.getCategory()).orElse(null);

            if (transaction.getTransactionCarbon() != null) {
                transaction.getTransactionCarbon().setCarbonValueG(carbonValue);
                transaction.getTransactionCarbon().setFactor(factor);
                transaction.getTransactionCarbon().setComputedAt(OffsetDateTime.now());
            }
        }

        Transaction saved = transactionRepository.save(transaction);
        log.info("Updated transaction {}: €{} → {} gCO2e", id, saved.getAmount(), saved.getCarbonFootprint());
        return saved;
    }

    public Boolean deleteTransaction(UUID id) {
        if (!transactionRepository.existsById(id)) {
            throw new RuntimeException("Transaction not found");
        }
        transactionRepository.deleteById(id);
        log.info("Deleted transaction {}", id);
        return true;
    }

    public Optional<Transaction> getTransactionById(UUID id) {
        return transactionRepository.findById(id);
    }

    public List<Transaction> getAllTransactions() {
        return transactionRepository.findAll();
    }

    public List<Transaction> getTransactionsByCategory(String categoryName) {
        Category category = categoryRepository.findByName(categoryName.toUpperCase())
                .orElseThrow(() -> new RuntimeException("Category not found: " + categoryName));

        return transactionRepository.findAll().stream()
                .filter(t -> t.getCategory() != null && t.getCategory().equals(category))
                .toList();
    }

    public List<BigDecimal> getMonthlyHistoricalCarbon(UUID userId) {
        // Get transactions for the last 12 months
        OffsetDateTime now = OffsetDateTime.now();
        List<BigDecimal> monthlyCarbon = new ArrayList<>();

        for (int i = 11; i >= 0; i--) {
            OffsetDateTime startOfMonth = now.minusMonths(i).withDayOfMonth(1)
                    .withHour(0).withMinute(0).withSecond(0).withNano(0);
            OffsetDateTime endOfMonth = startOfMonth.plusMonths(1);

            BigDecimal monthCarbon = transactionRepository.getMonthlyCarbonByUserId(
                    userId, startOfMonth, endOfMonth);
            // Convert from grams to kilograms
            monthlyCarbon.add(monthCarbon.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
        }

        return monthlyCarbon;
    }

    public Map<String, Object> getMonthlySummary(UUID userId, int year, int month) {
        // Calculate start and end of month
        OffsetDateTime startOfMonth = OffsetDateTime.of(year, month, 1, 0, 0, 0, 0,
                OffsetDateTime.now().getOffset());
        OffsetDateTime endOfMonth = startOfMonth.plusMonths(1);

        // Get transactions for the month
        List<Transaction> transactions = transactionRepository.findByUserIdAndDateRange(
                userId, startOfMonth, endOfMonth);

        // Calculate totals
        BigDecimal totalCarbon = BigDecimal.ZERO;
        BigDecimal totalAmount = BigDecimal.ZERO;
        int transactionCount = transactions.size();

        for (Transaction t : transactions) {
            totalCarbon = totalCarbon.add(t.getCarbonFootprint());
            totalAmount = totalAmount.add(t.getAmount());
        }

        BigDecimal avgCarbonPerTransaction = transactionCount > 0
                ? totalCarbon.divide(BigDecimal.valueOf(transactionCount), 2, RoundingMode.HALF_UP)
                : BigDecimal.ZERO;

        Map<String, Object> summary = new HashMap<>();
        summary.put("userId", userId.toString());
        summary.put("year", year);
        summary.put("month", month);
        summary.put("totalCarbon", totalCarbon);
        summary.put("totalAmount", totalAmount);
        summary.put("transactionCount", transactionCount);
        summary.put("averageCarbonPerTransaction", avgCarbonPerTransaction);

        return summary;
    }
}
