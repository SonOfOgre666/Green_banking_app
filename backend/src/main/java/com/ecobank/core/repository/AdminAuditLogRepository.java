package com.ecobank.core.repository;

import com.ecobank.core.entity.AdminAuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Repository
public interface AdminAuditLogRepository extends JpaRepository<AdminAuditLog, UUID> {

    @Query("SELECT a FROM AdminAuditLog a WHERE a.user.id = :userId ORDER BY a.createdAt DESC")
    List<AdminAuditLog> findByUserId(UUID userId);

    @Query("SELECT a FROM AdminAuditLog a WHERE a.action = :action ORDER BY a.createdAt DESC")
    List<AdminAuditLog> findByAction(String action);

    @Query("SELECT a FROM AdminAuditLog a WHERE a.entityType = :entityType AND a.entityId = :entityId ORDER BY a.createdAt DESC")
    List<AdminAuditLog> findByEntity(String entityType, UUID entityId);

    @Query("SELECT a FROM AdminAuditLog a WHERE a.createdAt >= :startDate AND a.createdAt < :endDate ORDER BY a.createdAt DESC")
    List<AdminAuditLog> findByDateRange(OffsetDateTime startDate, OffsetDateTime endDate);
}
