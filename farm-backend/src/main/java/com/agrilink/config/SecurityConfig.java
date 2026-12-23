package com.agrilink.config;

import com.agrilink.security.JwtAuthenticationFilter;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.*;

import java.util.List;

@Configuration
@EnableMethodSecurity
public class SecurityConfig {
    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    SecurityFilterChain security(
            HttpSecurity http,
            JwtAuthenticationFilter jwt,
            @Value(
                            "${KAKSEKAR_ALLOWED_ORIGINS:${FARMZ_ALLOWED_ORIGINS:http://localhost:5173,http://localhost:8081,http://localhost:*,http://127.0.0.1:*}}")
                    List<String> allowedOrigins)
            throws Exception {
        return http.csrf(c -> c.disable())
                .cors(
                        c ->
                                c.configurationSource(
                                        r -> {
                                            CorsConfiguration x = new CorsConfiguration();
                                            x.setAllowedOriginPatterns(
                                                    allowedOrigins.stream()
                                                            .map(String::trim)
                                                            .filter(origin -> !origin.isEmpty())
                                                            .toList());
                                            x.setAllowedMethods(
                                                    List.of(
                                                            "GET", "POST", "PATCH", "PUT", "DELETE",
                                                            "OPTIONS"));
                                            x.setAllowedHeaders(
                                                    List.of("Authorization", "Content-Type"));
                                            return x;
                                        }))
                .sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(
                        e ->
                                e.authenticationEntryPoint(
                                        new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED)))
                .authorizeHttpRequests(
                        a ->
                                a.requestMatchers(
                                                "/auth/**",
                                                "/swagger-ui.html",
                                                "/swagger-ui/**",
                                                "/v3/api-docs/**")
                                        .permitAll()
                                        .requestMatchers(HttpMethod.GET, "/listings/mine")
                                        .hasRole("FARMER")
                                        .requestMatchers(
                                                HttpMethod.GET,
                                                "/listings",
                                                "/listings/*",
                                                "/listings/*/images")
                                        .permitAll()
                                        .requestMatchers(
                                                HttpMethod.GET,
                                                "/catalog/categories",
                                                "/catalog/units")
                                        .permitAll()
                                        .requestMatchers(HttpMethod.GET, "/profiles/farmer/*")
                                        .permitAll()
                                        .requestMatchers("/admin/**")
                                        .hasRole("ADMIN")
                                        .anyRequest()
                                        .authenticated())
                .addFilterBefore(jwt, UsernamePasswordAuthenticationFilter.class)
                .build();
    }
}
