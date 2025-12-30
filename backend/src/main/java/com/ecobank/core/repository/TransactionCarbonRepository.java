package com.ecobank.core.repository;

import com.ecobank.core.entity.TransactionCarbon;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface TransactionCarbonRepository extends JpaRepository<TransactionCarbon, UUID> {

    @Query("SELECT tc FROM TransactionCarbon tc WHERE tc.transaction.id = :transactionId")
    Optional<TransactionCarbon> findByTransactionId(UUID transactionId);

    @Query("SELECT tc FROM TransactionCarbon tc WHERE tc.transaction.account.user.id = :userId")
    Iterable<TransactionCarbon> findByUserId(UUID userId);
}
