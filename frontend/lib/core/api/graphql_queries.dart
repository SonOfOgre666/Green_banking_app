class GraphQLQueries {
  // User Queries
  static const String getCurrentUser = r'''
    query GetCurrentUser {
      getCurrentUser {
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
  ''';

  // Transaction Queries
  static const String getUserTransactions = r'''
    query GetUserTransactions($userId: UUID!) {
      getUserTransactions(userId: $userId) {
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

  static const String getTransaction = r'''
    query GetTransaction($id: UUID!) {
      getTransaction(id: $id) {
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

  // Carbon Stats Queries
  static const String getCarbonStats = r'''
    query GetCarbonStats($userId: UUID!) {
      getCarbonStats(userId: $userId) {
        userId
        totalCarbon
        monthlyCarbon
        carbonBudget
        carbonPercentage
        ecoScore
      }
    }
  ''';

  static const String getCategoryBreakdown = r'''
    query GetCategoryBreakdown($userId: UUID!) {
      getCategoryBreakdown(userId: $userId) {
        category
        totalCarbon
        totalAmount
        transactionCount
        percentage
      }
    }
  ''';

  static const String getMonthlyHistoricalCarbon = r'''
    query GetMonthlyHistoricalCarbon($userId: UUID!) {
      getMonthlyHistoricalCarbon(userId: $userId)
    }
  ''';

  static const String getMonthlySummary = r'''
    query GetMonthlySummary($userId: UUID!, $year: Int!, $month: Int!) {
      getMonthlySummary(userId: $userId, year: $year, month: $month) {
        userId
        year
        month
        totalCarbon
        totalAmount
        transactionCount
        averageCarbonPerTransaction
      }
    }
  ''';

  // Carbon Reports
  static const String getAllCarbonReports = r'''
    query GetAllCarbonReports($userId: UUID!) {
      getAllCarbonReports(userId: $userId) {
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

  static const String getCarbonReport = r'''
    query GetCarbonReport($userId: UUID!, $year: Int!, $month: Int!) {
      getCarbonReport(userId: $userId, year: $year, month: $month) {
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

  // Eco Suggestions
  static const String getEcoSuggestions = r'''
    query GetEcoSuggestions($userId: UUID!) {
      getEcoSuggestions(userId: $userId) {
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

  static const String getUnreadSuggestions = r'''
    query GetUnreadSuggestions($userId: UUID!) {
      getUnreadSuggestions(userId: $userId) {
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

  // Categories
  static const String getAllCategories = r'''
    query GetAllCategories {
      getAllCategories {
        id
        name
        nameFr
        description
        icon
        color
        createdAt
      }
    }
  ''';

  // Admin Queries
  static const String getAllUsers = r'''
    query GetAllUsers {
      getAllUsers {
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
  ''';

  static const String getAllTransactions = r'''
    query GetAllTransactions {
      getAllTransactions {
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

  static const String getEmissionFactors = r'''
    query GetEmissionFactors {
      getEmissionFactors {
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

  static const String getMerchantRules = r'''
    query GetMerchantRules {
      getMerchantRules {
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

  static const String getTransactionsByCategory = r'''
    query GetTransactionsByCategory($category: String!) {
      getTransactionsByCategory(category: $category) {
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

  static const String getUser = r'''
    query GetUser($id: UUID!) {
      getUser(id: $id) {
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
  ''';

  static const String getUserBulkImports = r'''
    query GetUserBulkImports($userId: UUID!) {
      getUserBulkImports(userId: $userId) {
        id
        userId
        accountId
        fileName
        fileFormat
        totalRows
        successfulRows
        failedRows
        status
        errorLog
        importDetails
        createdAt
        completedAt
      }
    }
  ''';

  static const String getBulkImport = r'''
    query GetBulkImport($id: UUID!) {
      getBulkImport(id: $id) {
        id
        userId
        accountId
        fileName
        fileFormat
        totalRows
        successfulRows
        failedRows
        status
        errorLog
        importDetails
        createdAt
        completedAt
      }
    }
  ''';

  static const String getUserAccounts = r'''
    query GetUserAccounts($userId: UUID!) {
      getUserAccounts(userId: $userId) {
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

}
