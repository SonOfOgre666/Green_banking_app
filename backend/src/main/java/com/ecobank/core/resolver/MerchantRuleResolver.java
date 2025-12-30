package com.ecobank.core.resolver;

import com.ecobank.core.entity.MerchantRule;
import lombok.RequiredArgsConstructor;
import org.springframework.graphql.data.method.annotation.SchemaMapping;
import org.springframework.stereotype.Controller;

@Controller
@RequiredArgsConstructor
public class MerchantRuleResolver {

    @SchemaMapping(typeName = "MerchantRule", field = "categoryName")
    public String resolveCategoryName(MerchantRule rule) {
        return rule.getCategory() != null ? rule.getCategory().getName() : null;
    }
}
