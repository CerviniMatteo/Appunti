package com.unimib.assignment3.backend.POJO;

import jakarta.persistence.*;

@Entity
@Table(name="BANK_ACCOUNT")
public class Account {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name="account_id")
    private Long accountId;

    private double balance;

    @ManyToOne
    @JoinColumn(name = "user_id") // the actual column in the ACCOUNT table
    private User user;


    // No-args constructor
    public Account() {}

    public Account(double balance, User user) {
        this.balance = balance;
        this.user = user;
    }

    public Account(User user) {
        this(0.0, user);
    }

    // Getters and Setters
    public Long getAccountId() { return accountId; }
    public void setAccountId(Long accountId) { this.accountId = accountId; }

    public double getBalance() { return balance; }
    public void setBalance(double balance) { this.balance = balance; }

    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }

    @Override
    public String toString() {
        return "Account{" +
                "accountId=" + accountId +
                ", balance=" + balance +
                user +
                '}';
    }
}
