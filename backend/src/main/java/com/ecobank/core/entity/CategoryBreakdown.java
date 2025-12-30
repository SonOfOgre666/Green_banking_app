package com.ecobank.core.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO for category breakdown data
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CategoryBreakdown {
    private String category;
    private BigDecimal totalCarbon;
    private BigDecimal totalAmount;
    private int transactionCount;
    private double percentage;
}