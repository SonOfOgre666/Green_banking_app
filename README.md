# 🌱 Green Banking App

A comprehensive banking application that helps users track and reduce their carbon footprint based on their spending habits.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Running the Application](#running-the-application)
- [Admin Account Setup](#admin-account-setup)
- [Project Structure](#project-structure)
- [API Documentation](#api-documentation)
- [Contributing](#contributing)

## 🌟 Overview

Green Banking App is a full-stack application that combines traditional banking features with environmental consciousness. It calculates the carbon footprint of each transaction based on spending categories and provides users with insights and suggestions to reduce their environmental impact.

## ✨ Features

### User Features
- **Account Management**
  - User registration and authentication
  - Profile management with phone number support
  - Secure password change
  - Multiple bank accounts support

- **Transaction Tracking**
  - Create and manage transactions
  - Automatic categorization based on merchant rules
  - Carbon footprint calculation per transaction
  - Filter and search transactions

- **Carbon Footprint Analytics**
  - Real-time carbon emissions tracking
  - Monthly carbon reports
  - Category breakdown analysis
  - Carbon budget setting and monitoring
  - Historical trends visualization

- **Eco Suggestions**
  - Personalized recommendations to reduce carbon footprint
  - Category-specific suggestions
  - Mark suggestions as read

### Admin Features
- **User Management**
  - View all registered users
  - Monitor user activity

- **Transaction Monitoring**
  - View all transactions across all users
  - System-wide analytics

- **Emission Factors Management**
  - Update carbon emission factors per category
  - View and edit gCO2e/EUR ratios
  - Track effective dates and sources

- **Merchant Rules Management**
  - Create automatic categorization rules
  - Set merchant patterns (e.g., *CARREFOUR* → ALIMENTATION)
  - Manage rule priority and active status

## 🛠 Tech Stack

### Backend
- **Framework**: Spring Boot 3.4.13
- **Language**: Java 21
- **Database**: PostgreSQL 17.7 (Aiven Cloud)
- **API**: GraphQL (Spring for GraphQL)
- **Security**: JWT Authentication, Spring Security
- **ORM**: Hibernate/JPA

### Frontend
- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Provider
- **GraphQL Client**: graphql_flutter
- **Storage**: flutter_secure_storage

### Database
- **Primary**: PostgreSQL
- **Hosting**: Aiven Cloud
- **Features**: JSONB support, UUID primary keys

## 📦 Prerequisites

- **Java**: JDK 21 or higher
- **Maven**: 3.8 or higher
- **Flutter**: 3.0 or higher
- **Dart**: 3.0 or higher
- **PostgreSQL**: Access to database (credentials in application.properties)

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Green_banking_app
```

### 2. Backend Setup

```bash
cd backend
mvn clean install
```

The backend is pre-configured to connect to the Aiven PostgreSQL database. No additional database setup is required.

### 3. Frontend Setup

```bash
cd frontend
flutter pub get
```

## ▶️ Running the Application

### Start the Backend

```bash
cd backend
mvn spring-boot:run
```

The backend will start on `http://localhost:8081`

**Expected startup logs:**
```
Started CoreApplication in X seconds
Running database migrations...
'role' column already exists in users table
Database migrations completed successfully
```

### Start the Frontend

```bash
cd frontend
flutter run -d chrome
```

The Flutter app will open in Chrome.

## 👤 Admin Account Setup

### Create Admin Account

The first time you run the application, create an admin account:

```bash
curl -X POST http://localhost:8081/api/setup/create-admin \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@ecobank.fr",
    "password": "Admin123!",
    "firstName": "Admin",
    "lastName": "Système"
  }'
```

**Expected response:**
```json
{
  "success": true,
  "message": "Admin user created successfully",
  "email": "admin@ecobank.fr",
  "password": "Admin123!",
  "warning": "⚠️ Please change this password after first login!"
}
```

### Verify Admin Creation

```bash
curl http://localhost:8081/api/setup/check-admin
```

### Access Admin Panel

1. **Logout** from any current session in the Flutter app
2. **Login** with the admin credentials
3. Navigate to **Profile** (Profil) tab
4. You'll see an **"Administration"** menu item
5. Click it to access the admin dashboard

**Admin Dashboard includes:**
- User Management
- Transaction Monitoring
- Emission Factors Management
- Merchant Rules Management

## 📁 Project Structure

```
Green_banking_app/
├── backend/
│   ├── src/main/java/com/ecobank/core/
│   │   ├── config/          # Security, CORS, Database migrations
│   │   ├── controller/      # REST controllers (AdminSetup)
│   │   ├── entity/          # JPA entities
│   │   ├── repository/      # JPA repositories
│   │   ├── resolver/        # GraphQL resolvers (Query, Mutation, Field)
│   │   ├── security/        # JWT, Authentication
│   │   └── service/         # Business logic
│   └── src/main/resources/
│       ├── application.properties
│       └── graphql/schema.graphqls
├── frontend/
│   └── lib/
│       ├── core/
│       │   ├── api/         # GraphQL queries and mutations
│       │   ├── models/      # Data models
│       │   ├── providers/   # State management
│       │   └── theme/       # App theme
│       └── features/
│           ├── auth/        # Login, Register
│           ├── home/        # Dashboard, Navigation
│           ├── profile/     # User profile, Settings
│           ├── transactions/# Transaction management
│           ├── carbon/      # Carbon analytics
│           └── admin/       # Admin panel
└── database/
    ├── setup_database_enhanced.sql
    ├── add_role_column.sql
    └── create_admin_user.sql
```

## 📚 API Documentation

### GraphQL Endpoint

- **URL**: `http://localhost:8081/graphql`
- **GraphiQL**: `http://localhost:8081/graphiql` (interactive playground)

### Key Queries

```graphql
# Get current authenticated user
query {
  getCurrentUser {
    id
    email
    firstName
    lastName
    phoneNumber
    role
  }
}

# Get user transactions
query {
  getUserTransactions(userId: "uuid") {
    id
    amount
    date
    merchantName
    category
  }
}

# Get carbon stats
query {
  getCarbonStats(userId: "uuid") {
    totalCarbon
    monthlyCarbon
    carbonBudget
    carbonPercentage
    ecoScore
  }
}

# Admin: Get emission factors
query {
  getEmissionFactors {
    id
    category {
      name
      description
    }
    factorValue
    unit
    source
  }
}
```

### Key Mutations

```graphql
# Login
mutation {
  login(input: {
    email: "user@example.com"
    password: "password"
  }) {
    token
    user {
      id
      email
      role
    }
  }
}

# Create transaction
mutation {
  createTransaction(input: {
    accountId: "uuid"
    amount: 50.00
    date: "2025-12-30T10:00:00Z"
    merchantName: "Carrefour"
    category: "ALIMENTATION"
  }) {
    id
    amount
    carbonFootprint
  }
}

# Update profile
mutation {
  updateUserProfile(input: {
    firstName: "John"
    lastName: "Doe"
    phoneNumber: "+33 6 12 34 56 78"
  }) {
    id
    firstName
    lastName
    phoneNumber
  }
}

# Admin: Update emission factor
mutation {
  updateCarbonFactor(
    category: "TRANSPORT"
    newFactor: 2500.0
  ) {
    id
    factorValue
  }
}
```

## 🔐 Security

- **Authentication**: JWT tokens
- **Password**: BCrypt hashing
- **Token Storage**: Secure storage (flutter_secure_storage)
- **CORS**: Configured for localhost development
- **Authorization**: Role-based access control (USER, ADMIN)

## 🌍 Carbon Calculation

Emission factors (gCO2e/EUR) based on ADEME Base Carbone 2024:

| Category | Factor (gCO2e/€) |
|----------|------------------|
| TRANSPORT | 2100 |
| ALIMENTATION | 500 |
| ENERGIE | 1700 |
| TECH | 1200 |
| MODE | 1000 |
| ACHATS | 800 |
| LOISIRS | 600 |
| SERVICES | 300 |
| SANTE | 400 |
| HEBERGEMENT | 400 |
| EDUCATION | 200 |
| VERT | 100 |
| AUTRE | 500 |

**Formula**: `Carbon (gCO2e) = Transaction Amount (EUR) × Emission Factor`

## 📱 Default Categories

The application includes 13 pre-configured categories:
- 🚗 TRANSPORT - Transportation and fuel
- 🍽️ ALIMENTATION - Food and groceries
- 🏠 HEBERGEMENT - Housing and accommodation
- 🛍️ ACHATS - General shopping
- 🔧 SERVICES - Various services
- ⚡ ENERGIE - Electricity, gas, water
- 🏥 SANTE - Healthcare and pharmacy
- 🎮 LOISIRS - Entertainment and leisure
- 💻 TECH - Technology and electronics
- 👔 MODE - Fashion and clothing
- 📚 EDUCATION - Education and books
- 🌿 VERT - Eco-friendly products
- 📦 AUTRE - Other

## 🧪 Testing

### Backend Tests
```bash
cd backend
mvn test
```

### Frontend Tests
```bash
cd frontend
flutter test
```

## 🐛 Troubleshooting

### Backend won't start
- Check Java version: `java -version` (should be 21+)
- Check database connectivity (credentials in application.properties)
- Check port 8081 is not in use

### Frontend won't compile
- Run `flutter clean`
- Run `flutter pub get`
- Check Flutter version: `flutter --version`

### Admin menu not showing
- Verify you're logged in with admin account
- Check browser console for errors
- Verify role is "ADMIN" in network response

### Phone number not persisting
- Backend must be restarted after code changes
- Check GraphQL response includes phoneNumber

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License.

## 👥 Authors

- Haytam ELkarimi

## 🙏 Acknowledgments

- ADEME for carbon emission data
- Spring Boot and Flutter communities
- Aiven for database hosting

---

**Note**: This is a development version. For production deployment:
- Change JWT secret key
- Update CORS configuration
- Enable HTTPS
- Set up proper database backups
- Implement rate limiting
- Add comprehensive logging
