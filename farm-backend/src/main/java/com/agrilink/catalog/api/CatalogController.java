package com.agrilink.catalog.api;

import com.agrilink.catalog.service.CatalogService;

import jakarta.validation.Valid;

import org.springframework.http.*;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequestMapping("/catalog")
public class CatalogController {
    private final CatalogService service;

    public CatalogController(CatalogService service) {
        this.service = service;
    }

    @GetMapping("/categories")
    List<CategoryResponse> categories(
            @RequestParam(defaultValue = "true") boolean active, Authentication auth) {
        return service.categories(active || !isAdmin(auth));
    }

    @GetMapping("/units")
    List<UnitResponse> units(
            @RequestParam(defaultValue = "true") boolean active, Authentication auth) {
        return service.units(active || !isAdmin(auth));
    }

    private boolean isAdmin(Authentication auth) {
        return auth != null
                && auth.isAuthenticated()
                && auth.getAuthorities().stream()
                        .anyMatch(authority -> "ROLE_ADMIN".equals(authority.getAuthority()));
    }

    @PostMapping("/categories")
    @PreAuthorize("hasRole('ADMIN')")
    CategoryResponse createCategory(@Valid @RequestBody CatalogRequest r) {
        return service.createCategory(r);
    }

    @PatchMapping("/categories/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    CategoryResponse updateCategory(@PathVariable UUID id, @Valid @RequestBody CatalogRequest r) {
        return service.updateCategory(id, r);
    }

    @PostMapping("/categories/{id}/active")
    @PreAuthorize("hasRole('ADMIN')")
    ResponseEntity<Void> categoryActive(@PathVariable UUID id, @RequestParam boolean value) {
        service.setCategory(id, value);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/units")
    @PreAuthorize("hasRole('ADMIN')")
    UnitResponse createUnit(@Valid @RequestBody CatalogRequest r) {
        return service.createUnit(r);
    }

    @PatchMapping("/units/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    UnitResponse updateUnit(@PathVariable UUID id, @Valid @RequestBody CatalogRequest r) {
        return service.updateUnit(id, r);
    }

    @PostMapping("/units/{id}/active")
    @PreAuthorize("hasRole('ADMIN')")
    ResponseEntity<Void> unitActive(@PathVariable UUID id, @RequestParam boolean value) {
        service.setUnit(id, value);
        return ResponseEntity.noContent().build();
    }
}
