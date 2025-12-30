package com.ecobank.core.service;

import com.ecobank.core.entity.*;
import com.ecobank.core.repository.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;

@Service
public class BulkImportService {

    private static final Logger logger = LoggerFactory.getLogger(BulkImportService.class);

    @Autowired
    private BulkImportRepository bulkImportRepository;

    @Autowired
    private AccountRepository accountRepository;

    @Autowired
    private TransactionRepository transactionRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private CarbonFactorService carbonFactorService;

    @Autowired
    private CarbonCalculatorService carbonCalculatorService;

    @Autowired
    private MerchantRuleService merchantRuleService;

    @Autowired
    private CategoryRepository categoryRepository;

    @Autowired
    private EmissionFactorRepository emissionFactorRepository;

    @Autowired
    private TransactionCarbonRepository transactionCarbonRepository;

    private final ObjectMapper objectMapper = new ObjectMapper();

    // Common date formats to try
    private static final List<DateTimeFormatter> DATE_FORMATTERS = Arrays.asList(
            DateTimeFormatter.ofPattern("yyyy-MM-dd"),
            DateTimeFormatter.ofPattern("dd/MM/yyyy"),
            DateTimeFormatter.ofPattern("MM/dd/yyyy"),
            DateTimeFormatter.ofPattern("dd-MM-yyyy"),
            DateTimeFormatter.ofPattern("yyyy/MM/dd")
    );

    /**
     * Process a CSV file upload and import transactions
     */
    @Transactional
    public BulkImport processCsvImport(UUID userId, UUID accountId, MultipartFile file) throws Exception {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("User not found"));

        Account account = accountRepository.findById(accountId)
                .orElseThrow(() -> new RuntimeException("Account not found"));

        if (!account.getUser().getId().equals(userId)) {
            throw new RuntimeException("Account does not belong to user");
        }

        // Create bulk import record
        BulkImport bulkImport = new BulkImport(user, account, file.getOriginalFilename(), "CSV");
        bulkImport.setStatus("PROCESSING");
        bulkImport = bulkImportRepository.save(bulkImport);

        ArrayNode errorLog = objectMapper.createArrayNode();
        int totalRows = 0;
        int successfulRows = 0;
        int failedRows = 0;

        try (BufferedReader reader = new BufferedReader(new InputStreamReader(file.getInputStream()))) {
            String headerLine = reader.readLine();
            if (headerLine == null) {
                throw new RuntimeException("CSV file is empty");
            }

            // Parse header to determine column indices
            Map<String, Integer> columnMap = parseHeader(headerLine);

            String line;
            int lineNumber = 1;
            while ((line = reader.readLine()) != null) {
                lineNumber++;
                totalRows++;

                try {
                    Transaction transaction = parseCsvLine(line, columnMap, account);
                    if (transaction != null) {
                        transaction = transactionRepository.save(transaction);

                        // Calculate carbon footprint
                        Category category = transaction.getCategory();
                        BigDecimal carbonValue = carbonCalculatorService.calculateCarbonFootprint(
                                transaction.getAmount(), category.getName());

                        // Get the emission factor used
                        EmissionFactor factor = emissionFactorRepository.findActiveFactorByCategory(category).orElse(null);

                        // Create carbon tracking record
                        Map<String, Object> carbonDetails = new HashMap<>();
                        carbonDetails.put("amount", transaction.getAmount());
                        carbonDetails.put("category", category.getName());
                        carbonDetails.put("factor_value", factor != null ? factor.getFactorValue() : "default");

                        TransactionCarbon carbon = TransactionCarbon.builder()
                                .transaction(transaction)
                                .carbonValueG(carbonValue)
                                .factor(factor)
                                .calculationMethod("FACTOR_BASED")
                                .detailsJson(carbonDetails)
                                .computedAt(OffsetDateTime.now())
                                .build();

                        transactionCarbonRepository.save(carbon);
                        transaction.setTransactionCarbon(carbon);

                        successfulRows++;
                    }
                } catch (Exception e) {
                    failedRows++;
                    ObjectNode error = objectMapper.createObjectNode();
                    error.put("line", lineNumber);
                    error.put("content", line);
                    error.put("error", e.getMessage());
                    errorLog.add(error);
                    logger.warn("Failed to import line {}: {}", lineNumber, e.getMessage());
                }
            }

            // Update bulk import record
            bulkImport.setTotalRows(totalRows);
            bulkImport.setSuccessfulRows(successfulRows);
            bulkImport.setFailedRows(failedRows);
            bulkImport.setStatus(failedRows == totalRows ? "FAILED" : "COMPLETED");
            bulkImport.setCompletedAt(OffsetDateTime.now());

            if (errorLog.size() > 0) {
                bulkImport.setErrorLog(objectMapper.writeValueAsString(errorLog));
            }

            ObjectNode details = objectMapper.createObjectNode();
            details.put("totalRows", totalRows);
            details.put("successfulRows", successfulRows);
            details.put("failedRows", failedRows);
            details.put("accountId", accountId.toString());
            details.put("accountName", account.getName());
            bulkImport.setImportDetails(objectMapper.writeValueAsString(details));

            return bulkImportRepository.save(bulkImport);

        } catch (Exception e) {
            bulkImport.setStatus("FAILED");
            bulkImport.setCompletedAt(OffsetDateTime.now());
            ObjectNode error = objectMapper.createObjectNode();
            error.put("error", "Processing failed: " + e.getMessage());
            bulkImport.setErrorLog(objectMapper.writeValueAsString(error));
            bulkImportRepository.save(bulkImport);
            throw e;
        }
    }

    /**
     * Parse CSV header to determine column positions
     */
    private Map<String, Integer> parseHeader(String headerLine) {
        Map<String, Integer> columnMap = new HashMap<>();
        String[] headers = headerLine.split(",");

        for (int i = 0; i < headers.length; i++) {
            String header = headers[i].trim().toLowerCase().replace("\"", "");

            // Map common column names
            if (header.contains("date") || header.equals("d") || header.equals("datum")) {
                columnMap.put("date", i);
            } else if (header.contains("merchant") || header.contains("description") ||
                       header.contains("libelle") || header.contains("libellé")) {
                columnMap.put("merchant", i);
            } else if (header.contains("amount") || header.contains("montant") ||
                       header.equals("m") || header.contains("debit")) {
                columnMap.put("amount", i);
            } else if (header.contains("category") || header.contains("categorie") ||
                       header.contains("catégorie")) {
                columnMap.put("category", i);
            } else if (header.contains("payment") || header.contains("method") ||
                       header.contains("mode")) {
                columnMap.put("paymentMethod", i);
            }
        }

        // Validate required columns
        if (!columnMap.containsKey("date") || !columnMap.containsKey("merchant") ||
            !columnMap.containsKey("amount")) {
            throw new RuntimeException("CSV must contain date, merchant, and amount columns");
        }

        return columnMap;
    }

    /**
     * Parse a single CSV line into a Transaction
     */
    private Transaction parseCsvLine(String line, Map<String, Integer> columnMap, Account account)
            throws Exception {
        String[] columns = line.split(",(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)"); // Split by comma, respecting quotes

        // Clean up quoted values
        for (int i = 0; i < columns.length; i++) {
            columns[i] = columns[i].trim().replace("\"", "");
        }

        // Extract required fields
        String dateStr = columns[columnMap.get("date")];
        String merchantName = columns[columnMap.get("merchant")];
        String amountStr = columns[columnMap.get("amount")];

        // Parse date
        OffsetDateTime date = parseDate(dateStr);

        // Parse amount
        BigDecimal amount = parseAmount(amountStr);
        if (amount.compareTo(BigDecimal.ZERO) == 0) {
            return null; // Skip zero amount transactions
        }

        // Auto-categorize using merchant rules
        Category category = merchantRuleService.categorizeMerchant(merchantName).orElse(null);

        // If no category from rules, try to get from CSV column
        if (category == null && columnMap.containsKey("category") && columns.length > columnMap.get("category")) {
            String categoryStr = columns[columnMap.get("category")];
            if (categoryStr != null && !categoryStr.isEmpty()) {
                category = categoryRepository.findByName(categoryStr.toUpperCase()).orElse(null);
            }
        }

        // Fallback to AUTRE if still no category
        if (category == null) {
            category = categoryRepository.findByName("AUTRE")
                    .orElseThrow(() -> new RuntimeException("Default category AUTRE not found"));
        }

        // Create transaction
        Transaction transaction = new Transaction();
        transaction.setAccount(account);
        transaction.setDate(date);
        transaction.setMerchantName(merchantName);
        transaction.setAmount(amount);
        transaction.setCurrency(account.getCurrency());
        transaction.setCategory(category);

        // Optional: payment method
        if (columnMap.containsKey("paymentMethod") && columns.length > columnMap.get("paymentMethod")) {
            String paymentMethod = columns[columnMap.get("paymentMethod")];
            if (paymentMethod != null && !paymentMethod.isEmpty()) {
                transaction.setPaymentMethod(paymentMethod.toUpperCase());
            }
        } else {
            transaction.setPaymentMethod("CARD"); // Default payment method
        }

        return transaction;
    }

    /**
     * Parse date from various formats
     */
    private OffsetDateTime parseDate(String dateStr) {
        for (DateTimeFormatter formatter : DATE_FORMATTERS) {
            try {
                LocalDate date = LocalDate.parse(dateStr, formatter);
                return date.atStartOfDay().atOffset(ZoneOffset.UTC);
            } catch (DateTimeParseException e) {
                // Try next format
            }
        }
        throw new RuntimeException("Unable to parse date: " + dateStr);
    }

    /**
     * Parse amount, handling various formats
     */
    private BigDecimal parseAmount(String amountStr) {
        try {
            // Remove currency symbols, spaces, and convert comma to dot
            String cleaned = amountStr.replaceAll("[^0-9.,-]", "")
                                     .replace(",", ".")
                                     .trim();

            return new BigDecimal(cleaned).abs(); // Always use absolute value
        } catch (Exception e) {
            throw new RuntimeException("Unable to parse amount: " + amountStr);
        }
    }

    /**
     * Get all imports for a user
     */
    public List<BulkImport> getUserImports(UUID userId) {
        return bulkImportRepository.findByUserIdOrderByCreatedAtDesc(userId);
    }

    /**
     * Get import by ID
     */
    public BulkImport getImportById(UUID importId) {
        return bulkImportRepository.findById(importId)
                .orElseThrow(() -> new RuntimeException("Import not found"));
    }

    /**
     * Delete an import record
     */
    @Transactional
    public void deleteImport(UUID importId, UUID userId) {
        BulkImport bulkImport = getImportById(importId);

        if (!bulkImport.getUser().getId().equals(userId)) {
            throw new RuntimeException("Import does not belong to user");
        }

        bulkImportRepository.delete(bulkImport);
    }
}
