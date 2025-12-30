package com.ecobank.core.service;

import com.ecobank.core.entity.Category;
import com.ecobank.core.entity.EcoSuggestion;
import com.ecobank.core.entity.Transaction;
import com.ecobank.core.entity.User;
import com.ecobank.core.repository.EcoSuggestionRepository;
import com.ecobank.core.repository.TransactionRepository;
import com.ecobank.core.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.OffsetDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class EcoSuggestionService {

    private final EcoSuggestionRepository ecoSuggestionRepository;
    private final TransactionRepository transactionRepository;
    private final UserRepository userRepository;

    /**
     * Generate eco suggestions based on user's highest carbon categories
     */
    public List<EcoSuggestion> generateSuggestions(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        // Get user's transactions from last 3 months
        OffsetDateTime threeMonthsAgo = OffsetDateTime.now().minusMonths(3);
        List<Transaction> recentTransactions = transactionRepository.findByUserIdAndDateAfter(userId, threeMonthsAgo);

        // Group by category and calculate carbon
        Map<Category, BigDecimal> categoryCarbon = new HashMap<>();
        for (Transaction t : recentTransactions) {
            Category category = t.getCategory();
            if (category != null) {
                BigDecimal carbon = categoryCarbon.getOrDefault(category, BigDecimal.ZERO);
                categoryCarbon.put(category, carbon.add(t.getCarbonFootprint()));
            }
        }

        // Sort categories by carbon desc
        List<Map.Entry<Category, BigDecimal>> sorted = new ArrayList<>(categoryCarbon.entrySet());
        sorted.sort((a, b) -> b.getValue().compareTo(a.getValue()));

        // Generate suggestions for top 3 categories
        List<EcoSuggestion> suggestions = new ArrayList<>();
        int priority = 100;

        for (int i = 0; i < Math.min(3, sorted.size()); i++) {
            Category category = sorted.get(i).getKey();
            BigDecimal carbonG = sorted.get(i).getValue();

            // Estimate 20% potential saving
            BigDecimal potentialSaving = carbonG.multiply(new BigDecimal("0.2"))
                    .setScale(2, RoundingMode.HALF_UP);

            String[] suggestion = getSuggestionForCategory(category.getName());

            EcoSuggestion eco = EcoSuggestion.builder()
                    .user(user)
                    .suggestionType("REDUCTION")
                    .title(suggestion[0])
                    .description(suggestion[1])
                    .category(category)
                    .potentialSavingG(potentialSaving)
                    .priority(priority--)
                    .isRead(false)
                    .build();

            suggestions.add(ecoSuggestionRepository.save(eco));
        }

        log.info("Generated {} eco suggestions for user {}", suggestions.size(), userId);
        return suggestions;
    }

    /**
     * Get all suggestions for a user
     */
    public List<EcoSuggestion> getUserSuggestions(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
        return ecoSuggestionRepository.findByUserOrderByPriorityDescCreatedAtDesc(user);
    }

    /**
     * Get unread suggestions
     */
    public List<EcoSuggestion> getUnreadSuggestions(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
        return ecoSuggestionRepository.findByUserAndIsReadFalseOrderByPriorityDescCreatedAtDesc(user);
    }

    /**
     * Mark suggestion as read
     */
    public EcoSuggestion markAsRead(UUID suggestionId) {
        EcoSuggestion suggestion = ecoSuggestionRepository.findById(suggestionId)
                .orElseThrow(() -> new IllegalArgumentException("Suggestion not found"));
        suggestion.setIsRead(true);
        return ecoSuggestionRepository.save(suggestion);
    }

    private String[] getSuggestionForCategory(String categoryName) {
        return switch (categoryName) {
            case "TRANSPORT" -> new String[]{
                "Réduisez votre empreinte transport",
                "Privilégiez les transports en commun, le vélo ou la marche pour vos déplacements quotidiens. " +
                "Envisagez le covoiturage pour les trajets plus longs."
            };
            case "ALIMENTATION" -> new String[]{
                "Adoptez une alimentation plus durable",
                "Choisissez des produits locaux et de saison. Réduisez votre consommation de viande et " +
                "privilégiez les produits bio et équitables."
            };
            case "ENERGIE" -> new String[]{
                "Optimisez votre consommation énergétique",
                "Éteignez les appareils en veille, utilisez des ampoules LED, et réglez votre thermostat " +
                "de manière économe. Envisagez de passer à un fournisseur d'énergie verte."
            };
            case "ACHATS" -> new String[]{
                "Consommez de manière plus responsable",
                "Privilégiez la qualité à la quantité, achetez d'occasion quand c'est possible, et " +
                "évitez les achats impulsifs. Réparez plutôt que de remplacer."
            };
            case "MODE" -> new String[]{
                "Adoptez une mode plus éthique",
                "Investissez dans des vêtements de qualité durables, achetez en seconde main, et " +
                "favorisez les marques éco-responsables."
            };
            case "TECH" -> new String[]{
                "Prolongez la vie de vos appareils",
                "Réparez vos appareils électroniques plutôt que de les remplacer. Achetez reconditionné " +
                "et recyclez correctement vos anciens appareils."
            };
            default -> new String[]{
                "Réduisez votre empreinte carbone",
                "Analysez vos dépenses dans cette catégorie pour identifier des opportunités de " +
                "réduction de votre impact environnemental."
            };
        };
    }
}
