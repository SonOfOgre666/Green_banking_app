package com.ecobank.core.resolver;

import com.ecobank.core.entity.BulkImport;
import lombok.RequiredArgsConstructor;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

import java.util.UUID;

/**
 * Resolver for BulkImport type field mappings
 */
@Controller
@RequiredArgsConstructor
public class BulkImportResolver {

    @SchemaMapping(typeName = "BulkImport", field = "userId")
    public UUID getUserId(BulkImport bulkImport) {
        return bulkImport.getUser() != null ? bulkImport.getUser().getId() : null;
    }

    @SchemaMapping(typeName = "BulkImport", field = "accountId")
    public UUID getAccountId(BulkImport bulkImport) {
        return bulkImport.getAccount() != null ? bulkImport.getAccount().getId() : null;
    }
}
