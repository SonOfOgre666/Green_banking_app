package com.ecobank.core.resolver;

import com.ecobank.core.entity.*;
import com.ecobank.core.repository.AccountRepository;
import com.ecobank.core.repository.CategoryRepository;
import com.ecobank.core.repository.EmissionFactorRepository;
import com.ecobank.core.repository.MerchantRuleRepository;
import com.ecobank.core.service.AuthService;
import com.ecobank.core.service.BulkImportService;
import com.ecobank.core.service.CarbonReportService;
import com.ecobank.core.service.EcoSuggestionService;
import com.ecobank.core.service.TransactionService;
import com.ecobank.core.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

@Controller
@RequiredArgsConstructor
@Slf4j
public class QueryResolver {

    private final AuthService authService;
    private final TransactionService transactionService;
    private final UserService userService;
    private final CarbonReportService carbonReportService;
    private final EcoSuggestionService ecoSuggestionService;
    private final BulkImportService bulkImportService;
    private final CategoryRepository categoryRepository;
    private final EmissionFactorRepository emissionFactorRepository;
    private final MerchantRuleRepository merchantRuleRepository;
    private final AccountRepository accountRepository;

    @QueryMapping(name = "getCurrentUser")
    public Map<String, Object> currentUser() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return authService.getCurrentUser(auth.getName());
    }

    @QueryMapping
    public User getUser(@Argument UUID id) {
        return userService.getUserById(id);
    }

    @QueryMapping
    @PreAuthorize("hasRole('ADMIN')")
    public List<User> getAllUsers() {
        return userService.getAllUsers();
    }

    @QueryMapping
    public Transaction getTransaction(@Argument UUID id) {
        return transactionService.getTransactionById(id)
                .orElseThrow(() -> new RuntimeException("Transaction not found"));
    }

    @QueryMapping
    public List<Transaction> getUserTransactions(@Argument UUID userId) {
        return transactionService.getUserTransactions(userId);
    }

    @QueryMapping
    @PreAuthorize("hasRole('ADMIN')")
    public List<Transaction> getAllTransactions() {
        return transactionService.getAllTransactions();
    }

    @QueryMapping
    public List<Transaction> getTransactionsByCategory(@Argument String category) {
        return transactionService.getTransactionsByCategory(category);
    }

    @QueryMapping
    public Map<String, Object> getCarbonStats(@Argument UUID userId) {
        return transactionService.getCarbonStats(userId);
    }

    @QueryMapping
    public List<CategoryBreakdown> getCategoryBreakdown(@Argument UUID userId) {
        return transactionService.getCategoryBreakdown(userId);
    }

    @QueryMapping
    public Map<String, Object> getMonthlySummary(
            @Argument UUID userId,
            @Argument int year,
            @Argument int month) {
        return transactionService.getMonthlySummary(userId, year, month);
    }

    @QueryMapping
    public List<BigDecimal> getMonthlyHistoricalCarbon(@Argument UUID userId) {
        return transactionService.getMonthlyHistoricalCarbon(userId);
    }

    // ========== CARBON REPORTS QUERIES ==========

    @QueryMapping
    public CarbonReport getCarbonReport(
            @Argument UUID userId,
            @Argument int year,
            @Argument int month) {
        return carbonReportService.getMonthlyReport(userId, year, month).orElse(null);
    }

    @QueryMapping
    public List<CarbonReport> getAllCarbonReports(@Argument UUID userId) {
        return carbonReportService.getAllReports(userId);
    }

    // ========== ECO SUGGESTIONS QUERIES ==========

    @QueryMapping
    public List<EcoSuggestion> getEcoSuggestions(@Argument UUID userId) {
        return ecoSuggestionService.getUserSuggestions(userId);
    }

    @QueryMapping
    public List<EcoSuggestion> getUnreadSuggestions(@Argument UUID userId) {
        return ecoSuggestionService.getUnreadSuggestions(userId);
    }

    // ========== CATEGORIES & FACTORS QUERIES ==========

    @QueryMapping
    public List<Category> getAllCategories() {
        return categoryRepository.findAll();
    }

    @QueryMapping
    @PreAuthorize("hasRole('ADMIN')")
    public List<EmissionFactor> getEmissionFactors() {
        return emissionFactorRepository.findAll();
    }

    // ========== MERCHANT RULES QUERIES ==========

    @QueryMapping
    @PreAuthorize("hasRole('ADMIN')")
    public List<MerchantRule> getMerchantRules() {
        return merchantRuleRepository.findByIsActiveTrueOrderByPriorityDesc();
    }

    @QueryMapping
    public List<BulkImport> getUserBulkImports(@Argument UUID userId) {
        return bulkImportService.getUserImports(userId);
    }

    @QueryMapping
    public BulkImport getBulkImport(@Argument UUID id) {
        return bulkImportService.getImportById(id);
    }

    @QueryMapping
    public List<Account> getUserAccounts(@Argument UUID userId) {
        return accountRepository.findByUserId(userId);
    }

    private Map<String, Object> convertTransactionToMap(Transaction t) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", t.getId().toString());
        map.put("amount", t.getAmount());
        map.put("currency", t.getCurrency());
        map.put("category", t.getCategory() != null ? t.getCategory().getName() : "AUTRE");
        map.put("merchantName", t.getMerchantName());
        map.put("description", t.getDescription());
        map.put("carbonFootprint", t.getCarbonFootprint());
        map.put("date", t.getDate());
        map.put("userId", t.getAccount().getUser().getId().toString());
        map.put("createdAt", t.getCreatedAt());
        map.put("updatedAt", t.getUpdatedAt());
        return map;
    }
}
