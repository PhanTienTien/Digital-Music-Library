package com.musiclibrary.auth;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);

    Optional<User> findByUsername(String username);
    boolean existsByUsername(String username);

    // Accepts either email or username — used by login and JWT filter
    @Query("SELECT u FROM User u WHERE u.email = :val OR u.username = :val")
    Optional<User> findByLoginIdentifier(@Param("val") String val);
}
