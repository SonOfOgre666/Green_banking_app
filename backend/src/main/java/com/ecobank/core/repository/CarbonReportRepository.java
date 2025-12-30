package com.ecobank.core.repository;

import com.ecobank.core.entity.CarbonReport;
import com.ecobank.core.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface CarbonReportRepository extends JpaRepository<CarbonReport, UUID> {

    Optional<CarbonReport> findByUserAndReportMonth(User user, LocalDate reportMonth);

    List<CarbonReport> findByUserOrderByReportMonthDesc(User user);

    List<CarbonReport> findByUser_IdOrderByReportMonthDesc(UUID userId);
}
