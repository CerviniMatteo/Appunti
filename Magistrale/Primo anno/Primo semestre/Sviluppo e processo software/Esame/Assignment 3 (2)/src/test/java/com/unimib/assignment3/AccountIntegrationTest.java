package com.unimib.assignment3;

import com.unimib.assignment3.backend.POJO.Account;
import com.unimib.assignment3.backend.POJO.User;
import com.unimib.assignment3.backend.repository.AccountRepository;
import com.unimib.assignment3.backend.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.junit.jupiter.SpringExtension;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

@DataJpaTest
@ExtendWith(SpringExtension.class)
@ActiveProfiles("test")
class AccountIntegrationTest {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private AccountRepository accountRepository;

    @Test
    void testSaveAccountWithUser() {
        // Create and save a user
        User user = new User("Teo", "teo@example.com", "secret");
        user = userRepository.save(user);  // must reassign to get generated ID

        // Create and save an account for that user
        Account account = new Account(150.0, user);
        account = accountRepository.save(account); // persist account

        // Verify account ID is generated
        assertNotNull(user.getUserId());

        // Verify balance and userId
        assertEquals(150.0, account.getBalance());
        assertEquals(user.getUserId(), account.getUser().getUserId());

        System.out.println(account);
        System.out.println(accountRepository.save(new Account(0, userRepository.save(new User("test", "text@example.com", "test_psw")))));
    }
}
