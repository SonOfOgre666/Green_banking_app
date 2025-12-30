package com.ecobank.core.resolver;

import com.ecobank.core.entity.CarbonReport;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

import java.math.BigDecimal;
import java.util.*;

/**
 * Resolver for CarbonReport type field mappings
 */
@Controller
@RequiredArgsConstructor
@Slf4j
public class CarbonReportResolver {

    private final ObjectMapper objectMapper;

    @SchemaMapping(typeName = "CarbonReport", field = "userId")
    public UUID getUserId(CarbonReport report) {
        return report.getUser() != null ? report.getUser().getId() : null;
    }

    @SchemaMapping(typeName = "CarbonReport", field = "year")
    public int getYear(CarbonReport report) {
        return report.getReportMonth().getYear();
    }

    @SchemaMapping(typeName = "CarbonReport", field = "month")
    public int getMonth(CarbonReport report) {
        return report.getReportMonth().getMonthValue();
    }

    @SchemaMapping(typeName = "CarbonReport", field = "totalCarbon")
    public BigDecimal getTotalCarbon(CarbonReport report) {
        // Convert from grams to kilograms
        return report.getTotalCarbonG().divide(BigDecimal.valueOf(1000), 2, java.math.RoundingMode.HALF_UP);
    }

    @SchemaMapping(typeName = "CarbonReport", field = "totalAmount")
    public BigDecimal getTotalAmount(CarbonReport report) {
        Map<String, Object> breakdown = report.getCategoryBreakdown();
        if (breakdown == null) {
            return BigDecimal.ZERO;
        }

        // Extract total amount from category breakdown
        @SuppressWarnings("unchecked")
        Map<String, Map<String, Object>> categories = 
            (Map<String, Map<String, Object>>) breakdown.get("categories");
        
        if (categories == null) {
            return BigDecimal.ZERO;
        }

        BigDecimal total = BigDecimal.ZERO;
        for (Map<String, Object> catData : categories.values()) {
            Object amountObj = catData.get("totalAmount");
            if (amountObj instanceof BigDecimal) {
                total = total.add((BigDecimal) amountObj);
            } else if (amountObj instanceof Number) {
                total = total.add(BigDecimal.valueOf(((Number) amountObj).doubleValue()));
            }
        }
        return total;
    }

    @SchemaMapping(typeName = "CarbonReport", field = "transactionCount")
    public int getTransactionCount(CarbonReport report) {
        Map<String, Object> breakdown = report.getCategoryBreakdown();
        if (breakdown == null) {
            return 0;
        }

        @SuppressWarnings("unchecked")
        Map<String, Map<String, Object>> categories = 
            (Map<String, Map<String, Object>>) breakdown.get("categories");
        
        if (categories == null) {
            return 0;
        }

        int total = 0;
        for (Map<String, Object> catData : categories.values()) {
            Object countObj = catData.get("transactionCount");
            if (countObj instanceof Integer) {
                total += (Integer) countObj;
            } else if (countObj instanceof Number) {
                total += ((Number) countObj).intValue();
            }
        }
        return total;
    }

    @SchemaMapping(typeName = "CarbonReport", field = "topCategories")
    public List<Map<String, Object>> getTopCategories(CarbonReport report) {
        Map<String, Object> breakdown = report.getCategoryBreakdown();
        if (breakdown == null) {
            return Collections.emptyList();
        }

        @SuppressWarnings("unchecked")
        Map<String, Map<String, Object>> categories = 
            (Map<String, Map<String, Object>>) breakdown.get("categories");
        
        if (categories == null) {
            return Collections.emptyList();
        }

        // Convert to list and sort by carbon
        List<Map<String, Object>> result = new ArrayList<>();
        for (Map.Entry<String, Map<String, Object>> entry : categories.entrySet()) {
            Map<String, Object> catData = entry.getValue();
            Map<String, Object> topCat = new HashMap<>();
            topCat.put("category", entry.getKey());
            
            // Get totalAmount
            Object amountObj = catData.get("totalAmount");
            BigDecimal amount = BigDecimal.ZERO;
            if (amountObj instanceof BigDecimal) {
                amount = (BigDecimal) amountObj;
            } else if (amountObj instanceof Number) {
                amount = BigDecimal.valueOf(((Number) amountObj).doubleValue());
            }
            topCat.put("amount", amount);
            
            // Get totalCarbon (in grams, convert to kg)
            Object carbonObj = catData.get("totalCarbon");
            BigDecimal carbon = BigDecimal.ZERO;
            if (carbonObj instanceof BigDecimal) {
                carbon = ((BigDecimal) carbonObj).divide(BigDecimal.valueOf(1000), 2, java.math.RoundingMode.HALF_UP);
            } else if (carbonObj instanceof Number) {
                carbon = BigDecimal.valueOf(((Number) carbonObj).doubleValue() / 1000.0);
            }
            topCat.put("carbon", carbon);
            
            result.add(topCat);
        }

        // Sort by carbon (descending)
        result.sort((a, b) -> {
            BigDecimal carbonA = (BigDecimal) a.get("carbon");
            BigDecimal carbonB = (BigDecimal) b.get("carbon");
            return carbonB.compareTo(carbonA);
        });

        return result;
    }

    @SchemaMapping(typeName = "CarbonReport", field = "generatedAt")
    public String getGeneratedAt(CarbonReport report) {
        return report.getCreatedAt().toString();
    }
}
