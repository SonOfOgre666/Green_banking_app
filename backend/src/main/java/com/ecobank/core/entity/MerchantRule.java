package com.ecobank.core.entity;

import jakarta.persistence.*;
import lombok.*;

import java.util.UUID;

@Data
@Entity
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Table(name = "merchant_rules")
@EqualsAndHashCode(callSuper = true)
public class MerchantRule extends AuditModel {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(name = "merchant_pattern", nullable = false)
    private String merchantPattern;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;

    @Builder.Default
    private Integer priority = 0;

    @Builder.Default
    @Column(name = "is_active")
    private Boolean isActive = true;
}
