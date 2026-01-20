package com.unimib.assignment3.backend.repository;

import com.unimib.assignment3.backend.POJO.Account;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AccountRepository extends JpaRepository<Account, Long> {
}
