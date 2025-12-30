package com.ecobank.core.service;

import com.ecobank.core.entity.Account;
import com.ecobank.core.entity.User;
import com.ecobank.core.repository.AccountRepository;
import com.ecobank.core.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Service
public class AccountService {

    @Autowired
    private AccountRepository accountRepository;

    @Autowired
    private UserRepository userRepository;

    /**
     * Create a new account for a user
     */
    @Transactional
    public Account createAccount(UUID userId, String name, String accountType, String currency, BigDecimal initialBalance) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("User not found"));

        Account account = new Account();
        account.setUser(user);
        account.setName(name);
        account.setAccountType(accountType);
        account.setCurrency(currency != null ? currency : "EUR");
        account.setBalance(initialBalance != null ? initialBalance : BigDecimal.ZERO);
        account.setIsActive(true);

        return accountRepository.save(account);
    }

    /**
     * Get all accounts for a user
     */
    public List<Account> getUserAccounts(UUID userId) {
        return accountRepository.findByUserId(userId);
    }

    /**
     * Get account by ID
     */
    public Account getAccountById(UUID accountId) {
        return accountRepository.findById(accountId)
                .orElseThrow(() -> new RuntimeException("Account not found"));
    }

    /**
     * Update account balance
     */
    @Transactional
    public Account updateBalance(UUID accountId, BigDecimal newBalance) {
        Account account = getAccountById(accountId);
        account.setBalance(newBalance);
        return accountRepository.save(account);
    }

    /**
     * Deactivate an account
     */
    @Transactional
    public Account deactivateAccount(UUID accountId) {
        Account account = getAccountById(accountId);
        account.setIsActive(false);
        return accountRepository.save(account);
    }

    /**
     * Activate an account
     */
    @Transactional
    public Account activateAccount(UUID accountId) {
        Account account = getAccountById(accountId);
        account.setIsActive(true);
        return accountRepository.save(account);
    }
}
