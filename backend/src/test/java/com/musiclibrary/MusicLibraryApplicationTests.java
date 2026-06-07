package com.musiclibrary;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.TestPropertySource;

@SpringBootTest
@TestPropertySource(properties = {
        "spring.datasource.url=jdbc:h2:mem:testdb",
        "spring.datasource.driver-class-name=org.h2.Driver",
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "app.storage.upload-dir=./test-uploads",
        "app.jwt.secret=test-secret-key-for-testing-only-32chars",
        "app.jwt.expiration-ms=3600000"
})
class MusicLibraryApplicationTests {

    @Test
    void contextLoads() {
    }
}
