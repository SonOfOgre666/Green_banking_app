class GraphQLMutations {
  // Auth Mutations
  static const String register = r'''
    mutation Register($input: RegisterInput!) {
      register(input: $input) {
        token
        user {
          id
          email
          firstName
          lastName
          phoneNumber
          role
          createdAt
          updatedAt
        }
      }
    }
  ''';

  static const String login = r'''
    mutation Login($input: LoginInput!) {
      login(input: $input) {
        token
        user {
          id
          email
          firstName
          lastName
          phoneNumber
          role
          createdAt
          updatedAt
        }
      }
    }
  ''';

  // User Mutations
  static const String updateUserProfile = r'''
    mutation UpdateUserProfile($input: UpdateProfileInput!) {
      updateUserProfile(input: $input) {
        id
        email
        firstName
        lastName
        phoneNumber
        createdAt
        updatedAt
      }
    }
  ''';

  static const String changePassword = r'''
    mutation ChangePassword($oldPassword: String!, $newPassword: String!) {
      changePassword(oldPassword: $oldPassword, newPassword: $newPassword)
    }
  ''';

  // Transaction Mutations
  static const String createTransaction = r'''
    mutation CreateTransaction($input: TransactionInput!) {
      createTransaction(input: $input) {
        id
        amount
        currency
        category
        merchantName
        description
        carbonFootprint
        date
        createdAt
        updatedAt
        userId
      }
    }
  ''';

  static const String updateTransaction = r'''
    mutation UpdateTransaction($id: UUID!, $input: TransactionInput!) {
      updateTransaction(id: $id, input: $input) {
        id
        amount
        currency
        category
        merchantName
        description
        carbonFootprint
        date
        updatedAt
      }
    }
  ''';

  static const String deleteTransaction = r'''
    mutation DeleteTransaction($id: UUID!) {
      deleteTransaction(id: $id)
    }
  ''';

  // Carbon Report Mutations
  static const String generateMonthlyReport = r'''
    mutation GenerateMonthlyReport($userId: UUID!, $year: Int!, $month: Int!) {
      generateMonthlyReport(userId: $userId, year: $year, month: $month) {
        id
        userId
        reportMonth
        totalCarbonG
        year
        month
        totalCarbon
        totalAmount
        transactionCount
        topCategories {
          category
          amount
          carbon
        }
        recommendations
        createdAt
      }
    }
  ''';

  // Eco Suggestion Mutations
  static const String generateEcoSuggestions = r'''
    mutation GenerateEcoSuggestions($userId: UUID!) {
      generateEcoSuggestions(userId: $userId) {
        id
        suggestionType
        title
        description
        categoryName
        potentialSavingG
        priority
        isRead
        createdAt
      }
    }
  ''';

  static const String markSuggestionAsRead = r'''
    mutation MarkSuggestionAsRead($suggestionId: UUID!) {
      markSuggestionAsRead(suggestionId: $suggestionId) {
        id
        isRead
      }
    }
  ''';

  // Admin Mutations
  static const String updateCarbonFactor = r'''
    mutation UpdateCarbonFactor($category: String!, $factor: BigDecimal!) {
      updateCarbonFactor(category: $category, factor: $factor) {
        id
        category {
          id
          name
          nameFr
          description
          icon
          color
        }
        factorValue
        unit
        source
        effectiveDate
        endDate
        createdAt
        updatedAt
      }
    }
  ''';

  static const String createMerchantRule = r'''
    mutation CreateMerchantRule($merchantPattern: String!, $categoryName: String!, $priority: Int) {
      createMerchantRule(merchantPattern: $merchantPattern, categoryName: $categoryName, priority: $priority) {
        id
        merchantPattern
        categoryName
        priority
        isActive
        createdAt
        updatedAt
      }
    }
  ''';

  static const String updateMerchantRule = r'''
    mutation UpdateMerchantRule($id: UUID!, $isActive: Boolean!) {
      updateMerchantRule(id: $id, isActive: $isActive) {
        id
        merchantPattern
        categoryName
        priority
        isActive
        createdAt
        updatedAt
      }
    }
  ''';

  static const String deleteBulkImport = r'''
    mutation DeleteBulkImport($id: UUID!) {
      deleteBulkImport(id: $id)
    }
  ''';

  static const String createAccount = r'''
    mutation CreateAccount($input: CreateAccountInput!) {
      createAccount(input: $input) {
        id
        userId
        name
        accountType
        currency
        balance
        isActive
        createdAt
        updatedAt
      }
    }
  ''';

  // Additional Mutations
  static const String refreshToken = r'''
    mutation RefreshToken($token: String!) {
      refreshToken(token: $token) {
        token
        user {
          id
          email
          firstName
          lastName
          phoneNumber
          role
          createdAt
          updatedAt
        }
      }
    }
  ''';

  static const String updateCarbonBudget = r'''
    mutation UpdateCarbonBudget($budget: BigDecimal!) {
      updateCarbonBudget(budget: $budget) {
        id
        email
        firstName
        lastName
        phoneNumber
        createdAt
        updatedAt
      }
    }
  ''';
}
