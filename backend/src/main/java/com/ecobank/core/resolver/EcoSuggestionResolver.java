package com.ecobank.core.resolver;

import com.ecobank.core.entity.EcoSuggestion;
import lombok.RequiredArgsConstructor;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

@Controller
@RequiredArgsConstructor
public class EcoSuggestionResolver {

    @SchemaMapping(typeName = "EcoSuggestion", field = "categoryName")
    public String resolveCategoryName(EcoSuggestion suggestion) {
        return suggestion.getCategory() != null ? suggestion.getCategory().getName() : null;
    }
}
