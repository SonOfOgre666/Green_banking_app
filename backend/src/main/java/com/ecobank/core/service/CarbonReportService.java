package com.ecobank.core.service;

import com.ecobank.core.entity.CarbonReport;
import com.ecobank.core.entity.Transaction;
import com.ecobank.core.entity.User;
import com.ecobank.core.repository.CarbonReportRepository;
import com.ecobank.core.repository.TransactionRepository;
import com.ecobank.core.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.YearMonth;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class CarbonReportService {

    private final CarbonReportRepository carbonReportRepository;
    private final TransactionRepository transactionRepository;
    private final UserRepository userRepository;

    /**
     * Generate or update monthly carbon report for a user
     */
    public CarbonReport generateMonthlyReport(UUID userId, int year, int month) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        LocalDate reportMonth = YearMonth.of(year, month).atDay(1);
        OffsetDateTime startDate = reportMonth.atStartOfDay().atOffset(OffsetDateTime.now().getOffset());
        OffsetDateTime endDate = reportMonth.plusMonths(1).atStartOfDay().atOffset(OffsetDateTime.now().getOffset());

        // Get transactions for the month
        List<Transaction> transactions = transactionRepository.findByUserIdAndDateRange(
                userId, startDate, endDate);

        // Calculate total carbon
        BigDecimal totalCarbonG = transactions.stream()
                .map(Transaction::getCarbonFootprint)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // Build category breakdown
        Map<String, Object> categoryBreakdown = buildCategoryBreakdown(transactions);

        // Generate recommendations
        Map<String, Object> recommendations = generateRecommendations(categoryBreakdown, totalCarbonG);

        // Check if report already exists
        Optional<CarbonReport> existingReport = carbonReportRepository.findByUserAndReportMonth(user, reportMonth);

        CarbonReport report;
        if (existingReport.isPresent()) {
            report = existingReport.get();
            report.setTotalCarbonG(totalCarbonG);
            report.setCategoryBreakdown(categoryBreakdown);
            report.setRecommendations(recommendations);
        } else {
            report = CarbonReport.builder()
                    .user(user)
                    .reportMonth(reportMonth)
                    .totalCarbonG(totalCarbonG)
                    .categoryBreakdown(categoryBreakdown)
                    .recommendations(recommendations)
                    .build();
        }

        CarbonReport saved = carbonReportRepository.save(report);
        log.info("Generated carbon report for user {} - month {}/{}: {} gCO2e",
                 userId, year, month, totalCarbonG);
        return saved;
    }

    /**
     * Get monthly report for a specific month
     */
    public Optional<CarbonReport> getMonthlyReport(UUID userId, int year, int month) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        LocalDate reportMonth = YearMonth.of(year, month).atDay(1);
        return carbonReportRepository.findByUserAndReportMonth(user, reportMonth);
    }

    /**
     * Get all reports for a user
     */
    public List<CarbonReport> getAllReports(UUID userId) {
        return carbonReportRepository.findByUser_IdOrderByReportMonthDesc(userId);
    }

    private Map<String, Object> buildCategoryBreakdown(List<Transaction> transactions) {
        Map<String, Map<String, Object>> categoryMap = new HashMap<>();
        BigDecimal grandTotal = BigDecimal.ZERO;

        for (Transaction t : transactions) {
            String categoryName = t.getCategory() != null ? t.getCategory().getName() : "AUTRE";
            BigDecimal carbon = t.getCarbonFootprint();
            grandTotal = grandTotal.add(carbon);

            categoryMap.computeIfAbsent(categoryName, k -> {
                Map<String, Object> catData = new HashMap<>();
                catData.put("totalCarbon", BigDecimal.ZERO);
                catData.put("totalAmount", BigDecimal.ZERO);
                catData.put("transactionCount", 0);
                return catData;
            });

            Map<String, Object> catData = categoryMap.get(categoryName);
            catData.put("totalCarbon", ((BigDecimal) catData.get("totalCarbon")).add(carbon));
            catData.put("totalAmount", ((BigDecimal) catData.get("totalAmount")).add(t.getAmount()));
            catData.put("transactionCount", (Integer) catData.get("transactionCount") + 1);
        }

        // Calculate percentages
        for (Map<String, Object> catData : categoryMap.values()) {
            BigDecimal catCarbon = (BigDecimal) catData.get("totalCarbon");
            double percentage = grandTotal.compareTo(BigDecimal.ZERO) > 0
                    ? catCarbon.divide(grandTotal, 4, RoundingMode.HALF_UP)
                            .multiply(BigDecimal.valueOf(100)).doubleValue()
                    : 0.0;
            catData.put("percentage", percentage);
        }

        Map<String, Object> result = new HashMap<>();
        result.put("categories", categoryMap);
        result.put("totalCarbon", grandTotal);
        return result;
    }

    private Map<String, Object> generateRecommendations(Map<String, Object> breakdown, BigDecimal totalCarbon) {
        Map<String, Object> recommendations = new HashMap<>();
        List<String> tips = new ArrayList<>();

        @SuppressWarnings("unchecked")
        Map<String, Map<String, Object>> categories =
                (Map<String, Map<String, Object>>) breakdown.get("categories");

        // Find highest carbon categories
        List<Map.Entry<String, Map<String, Object>>> sortedCategories = new ArrayList<>(categories.entrySet());
        sortedCategories.sort((a, b) -> {
            BigDecimal carbonA = (BigDecimal) a.getValue().get("totalCarbon");
            BigDecimal carbonB = (BigDecimal) b.getValue().get("totalCarbon");
            return carbonB.compareTo(carbonA);
        });

        // Generate tips for top 3 categories
        int count = 0;
        for (Map.Entry<String, Map<String, Object>> entry : sortedCategories) {
            if (count++ >= 3) break;

            String category = entry.getKey();
            tips.add(generateTipForCategory(category));
        }

        recommendations.put("tips", tips);
        recommendations.put("totalCarbonKg", totalCarbon.divide(BigDecimal.valueOf(1000), 2, RoundingMode.HALF_UP));
        return recommendations;
    }

    private String generateTipForCategory(String category) {
        return switch (category) {
            case "TRANSPORT" -> "Privilégiez les transports en commun ou le vélo pour réduire votre empreinte transport.";
            case "ALIMENTATION" -> "Choisissez des produits locaux et de saison pour réduire l'impact de votre alimentation.";
            case "ENERGIE" -> "Optimisez votre consommation énergétique en éteignant les appareils non utilisés.";
            case "ACHATS" -> "Favorisez les achats d'occasion et les produits durables.";
            case "MODE" -> "Optez pour des vêtements éco-responsables et privilégiez la qualité à la quantité.";
            case "TECH" -> "Prolongez la durée de vie de vos appareils électroniques.";
            default -> "Analysez vos dépenses pour identifier des opportunités de réduction d'empreinte carbone.";
        };
    }
}
