package com.ecobank.core.repository;

import com.ecobank.core.entity.EcoSuggestion;
import com.ecobank.core.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface EcoSuggestionRepository extends JpaRepository<EcoSuggestion, UUID> {

    List<EcoSuggestion> findByUserOrderByPriorityDescCreatedAtDesc(User user);

    List<EcoSuggestion> findByUserAndIsReadFalseOrderByPriorityDescCreatedAtDesc(User user);

    List<EcoSuggestion> findByUser_IdOrderByPriorityDescCreatedAtDesc(UUID userId);
}
