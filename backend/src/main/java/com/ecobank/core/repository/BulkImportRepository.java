package com.ecobank.core.repository;

import com.ecobank.core.entity.BulkImport;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface BulkImportRepository extends JpaRepository<BulkImport, UUID> {

    List<BulkImport> findByUserIdOrderByCreatedAtDesc(UUID userId);

    List<BulkImport> findByUserIdAndStatusOrderByCreatedAtDesc(UUID userId, String status);

    List<BulkImport> findByStatusOrderByCreatedAtAsc(String status);
}
