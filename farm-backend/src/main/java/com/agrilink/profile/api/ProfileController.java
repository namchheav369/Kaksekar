package com.agrilink.profile.api;

import com.agrilink.profile.service.ProfileService;

import jakarta.validation.Valid;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/profiles")
public class ProfileController {
    private final ProfileService service;

    public ProfileController(ProfileService service) {
        this.service = service;
    }

    @PutMapping("/farmer")
    @PreAuthorize("hasRole('FARMER')")
    FarmerProfileResponse updateFarmer(
            Authentication auth, @Valid @RequestBody FarmerProfileRequest request) {
        return service.farmer(auth.getName(), request);
    }

    @GetMapping("/farmer/{userId}")
    PublicFarmerProfileResponse getFarmer(@PathVariable UUID userId) {
        return service.getPublicFarmer(userId);
    }

    @PutMapping("/buyer")
    @PreAuthorize("hasRole('BUYER')")
    BuyerProfileResponse updateBuyer(
            Authentication auth, @Valid @RequestBody BuyerProfileRequest request) {
        return service.buyer(auth.getName(), request);
    }

    @GetMapping("/buyer/{userId}")
    BuyerProfileResponse getBuyer(Authentication auth, @PathVariable UUID userId) {
        return service.getBuyer(userId, auth.getName());
    }
}
