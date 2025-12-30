package com.ecobank.core.resolver;

import com.ecobank.core.entity.Account;
import lombok.RequiredArgsConstructor;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

import java.util.UUID;

/**
 * Resolver for Account type field mappings
 */
@Controller
@RequiredArgsConstructor
public class AccountResolver {

    @SchemaMapping(typeName = "Account", field = "userId")
    public UUID getUserId(Account account) {
        return account.getUser() != null ? account.getUser().getId() : null;
    }
}
