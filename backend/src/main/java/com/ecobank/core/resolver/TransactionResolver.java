package com.ecobank.core.resolver;

import com.ecobank.core.entity.Transaction;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

import java.util.UUID;

/**
 * Resolver for Transaction type field mappings
 */
@Controller
@RequiredArgsConstructor
@Slf4j
public class TransactionResolver {

    @SchemaMapping(typeName = "Transaction", field = "userId")
    public UUID getUserId(Transaction transaction) {
        // Transaction -> Account -> User -> Id
        if (transaction.getAccount() != null && transaction.getAccount().getUser() != null) {
            return transaction.getAccount().getUser().getId();
        }
        return null;
    }

    @SchemaMapping(typeName = "Transaction", field = "category")
    public String getCategory(Transaction transaction) {
        // Transaction -> Category -> name
        if (transaction.getCategory() != null) {
            return transaction.getCategory().getName();
        }
        return "AUTRE";
    }
}
