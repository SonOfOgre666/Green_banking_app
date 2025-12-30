package com.ecobank.core.resolver;

import com.ecobank.core.entity.*;
import com.ecobank.core.service.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import java.math.BigDecimal;
import java.util.*;

@Controller
@RequiredArgsConstructor
@Slf4j
public class MutationResolver {

    private final AuthService authService;
    private final TransactionService transactionService;
    private final UserService userService;
    private final CarbonFactorService carbonFactorService;
    private final CarbonReportService carbonReportService;
    private final EcoSuggestionService ecoSuggestionService;
    private final MerchantRuleService merchantRuleService;
    private final BulkImportService bulkImportService;
    private final AccountService accountService;

    @MutationMapping
    public Map<String, Object> register(@Argument Map<String, Object> input) {
        String email = (String) input.get("email");
        String password = (String) input.get("password");
        String firstName = (String) input.get("firstName");
        String lastName = (String) input.get("lastName");
        
        return authService.register(email, password, firstName, lastName);
    }

    @MutationMapping
    public Map<String, Object> login(@Argument Map<String, Object> input) {
        String email = (String) input.get("email");
        String password = (String) input.get("password");
        
        return authService.login(email, password);
    }

    @MutationMapping
    public Transaction createTransaction(@Argument Map<String, Object> input) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String email = auth.getName();

        UUID userId = userService.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"))
                .getId();

        // Validate required field for creation
        if (!input.containsKey("amount") || input.get("amount") == null) {
            throw new RuntimeException("Amount is required for creating a transaction");
        }

        BigDecimal amount = new BigDecimal(input.get("amount").toString());
        String category = (String) input.get("category");
        String merchant = (String) input.get("merchant");
        String description = (String) input.getOrDefault("description", "");
        String currency = (String) input.getOrDefault("currency", "EUR");

        Transaction transaction = transactionService.createTransaction(
                userId, amount, category, merchant, description, currency);

        return transaction;
    }

    @MutationMapping
    @PreAuthorize("hasRole('ADMIN')")
    public EmissionFactor updateCarbonFactor(
            @Argument String category,
            @Argument BigDecimal factor) {
        return carbonFactorService.updateCarbonFactor(category, factor);
    }

    // ========== CARBON REPORT MUTATIONS ==========

    @MutationMapping
    public CarbonReport generateMonthlyReport(
            @Argument UUID userId,
            @Argument int year,
            @Argument int month) {
        return carbonReportService.generateMonthlyReport(userId, year, month);
    }

    // ========== ECO SUGGESTION MUTATIONS ==========

    @MutationMapping
    public List<EcoSuggestion> generateEcoSuggestions(@Argument UUID userId) {
        return ecoSuggestionService.generateSuggestions(userId);
    }

    @MutationMapping
    public EcoSuggestion markSuggestionAsRead(@Argument UUID suggestionId) {
        return ecoSuggestionService.markAsRead(suggestionId);
    }

    // ========== MERCHANT RULE MUTATIONS ==========

    @MutationMapping
    @PreAuthorize("hasRole('ADMIN')")
    public MerchantRule createMerchantRule(
            @Argument String merchantPattern,
            @Argument String categoryName,
            @Argument Integer priority) {
        Category category = userService.findCategoryByName(categoryName)
                .orElseThrow(() -> new IllegalArgumentException("Category not found: " + categoryName));
        return merchantRuleService.createRule(merchantPattern, category, priority);
    }

    @MutationMapping
    @PreAuthorize("hasRole('ADMIN')")
    public MerchantRule updateMerchantRule(
            @Argument UUID id,
            @Argument Boolean isActive) {
        MerchantRule rule = merchantRuleService.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Merchant rule not found"));
        rule.setIsActive(isActive);
        return merchantRuleService.updateRule(rule);
    }

    // ========== TRANSACTION MUTATIONS (UPDATE/DELETE) ==========

    @MutationMapping
    public Transaction updateTransaction(
            @Argument UUID id,
            @Argument Map<String, Object> input) {
        return transactionService.updateTransaction(id, input);
    }

    @MutationMapping
    public Boolean deleteTransaction(@Argument UUID id) {
        return transactionService.deleteTransaction(id);
    }

    // ========== USER MANAGEMENT MUTATIONS ==========

    @MutationMapping
    public User updateUserProfile(@Argument Map<String, Object> input) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String email = auth.getName();

        User user = userService.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return userService.updateProfile(user.getId(), input);
    }

    @MutationMapping
    public Boolean changePassword(
            @Argument String oldPassword,
            @Argument String newPassword) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String email = auth.getName();

        return userService.changePassword(email, oldPassword, newPassword);
    }

    @MutationMapping
    public User updateCarbonBudget(@Argument BigDecimal budget) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        String email = auth.getName();

        User user = userService.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));

        return userService.updateCarbonBudget(user.getId(), budget);
    }

    @MutationMapping
    public Map<String, Object> refreshToken(@Argument String token) {
        return authService.refreshToken(token);
    }

    // ========== HELPER METHODS ==========

    @MutationMapping
    public Boolean deleteBulkImport(@Argument UUID id) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        User currentUser = userService.findByEmail(auth.getName())
                .orElseThrow(() -> new RuntimeException("User not found"));
        bulkImportService.deleteImport(id, currentUser.getId());
        return true;
    }

    @MutationMapping
    public Account createAccount(@Argument Map<String, Object> input) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        User currentUser = userService.findByEmail(auth.getName())
                .orElseThrow(() -> new RuntimeException("User not found"));

        String name = (String) input.get("name");
        String accountType = (String) input.get("accountType");
        String currency = input.containsKey("currency") ? (String) input.get("currency") : "EUR";
        BigDecimal initialBalance = input.containsKey("initialBalance") ?
            new BigDecimal(input.get("initialBalance").toString()) : BigDecimal.ZERO;

        return accountService.createAccount(currentUser.getId(), name, accountType, currency, initialBalance);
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
