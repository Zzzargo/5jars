package com.zargo.fivejars.spring_server.configs;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.boot.test.context.ConfigDataApplicationContextInitializer;
import org.springframework.boot.test.context.runner.WebApplicationContextRunner;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

@DisplayName("Security Config Test: CORS Origins")
class SecurityConfigTest {
    // Reads the real application*.yml files, but needs neither COBOL nor a database
    private final WebApplicationContextRunner contextRunner = new WebApplicationContextRunner()
            .withInitializer(new ConfigDataApplicationContextInitializer())
            .withBean(JwtAuthFilter.class, () -> mock(JwtAuthFilter.class))
            .withBean(AuthenticationProvider.class, () -> mock(AuthenticationProvider.class))
            .withUserConfiguration(SecurityConfig.class);

    @ParameterizedTest(name = "{0} profile, {1}: allowed = {2}")
    @CsvSource({
            "dev, http://localhost:54321, true",
            "dev, http://127.0.0.1:54321, true",
            "dev, http://10.0.2.2:54321, true",
            "dev, https://evil.com, false",
            "dev, http://localhost.evil.com:54321, false",
            "default, https://fivejars.com, true",
            "default, http://localhost:54321, false",
    })
    void shouldAllowOnlyConfiguredOrigins(String profile, String origin, boolean allowed) {
        contextRunner.withPropertyValues("spring.profiles.active=" + profile).run(context -> {
            CorsConfiguration cors = context.getBean(CorsConfigurationSource.class)
                    .getCorsConfiguration(new MockHttpServletRequest("GET", "/api/jars"));

            assertThat(cors).isNotNull();
            assertThat(cors.checkOrigin(origin)).isEqualTo(allowed ? origin : null);
        });
    }
}
