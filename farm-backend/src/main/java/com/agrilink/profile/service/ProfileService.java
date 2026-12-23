package com.agrilink.profile.service;

import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.common.error.ApiException;
import com.agrilink.product.api.PublicProductResponse;
import com.agrilink.product.repository.ProductRepository;
import com.agrilink.profile.api.BuyerProfileRequest;
import com.agrilink.profile.api.BuyerProfileResponse;
import com.agrilink.profile.api.FarmerProfileRequest;
import com.agrilink.profile.api.FarmerProfileResponse;
import com.agrilink.profile.api.PublicFarmerProfileResponse;
import com.agrilink.profile.domain.BuyerProfile;
import com.agrilink.profile.domain.FarmerProfile;
import com.agrilink.profile.repository.BuyerProfileRepository;
import com.agrilink.profile.repository.FarmerProfileRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class ProfileService {
    private final UserRepository users;
    private final FarmerProfileRepository farmers;
    private final BuyerProfileRepository buyers;
    private final ProductRepository products;

    public ProfileService(
            UserRepository users,
            FarmerProfileRepository farmers,
            BuyerProfileRepository buyers,
            ProductRepository products) {
        this.users = users;
        this.farmers = farmers;
        this.buyers = buyers;
        this.products = products;
    }

    @Transactional
    public FarmerProfileResponse farmer(String email, FarmerProfileRequest request) {
        User user = user(email, Role.FARMER);
        FarmerProfile profile =
                farmers.findById(user.getId())
                        .map(
                                existing -> {
                                    existing.update(request.farmName(), request.location());
                                    return existing;
                                })
                        .orElseGet(
                                () ->
                                        new FarmerProfile(
                                                user, request.farmName(), request.location()));
        return FarmerProfileResponse.from(farmers.save(profile));
    }

    @Transactional(readOnly = true)
    public PublicFarmerProfileResponse getPublicFarmer(UUID userId) {
        User account =
                users.findById(userId)
                        .filter(u -> u.getRole() == Role.FARMER)
                        .orElseThrow(
                                () ->
                                        new ApiException(
                                                HttpStatus.NOT_FOUND, "Farmer profile not found"));
        FarmerProfile profile = farmers.findById(userId).orElse(null);
        List<PublicProductResponse> activeListings =
                products.findByFarmerIdAndStatusOrderByCreatedAtDesc(userId, "ACTIVE").stream()
                        .map(product -> PublicProductResponse.from(product, profile))
                        .toList();
        if (profile == null && activeListings.isEmpty()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Farmer profile not found");
        }
        String farmName =
                profile != null
                                && profile.getFarmName() != null
                                && !profile.getFarmName().isBlank()
                        ? profile.getFarmName().trim()
                        : account.getFullName() != null && !account.getFullName().isBlank()
                                ? account.getFullName().trim()
                                : "Local Grower";
        String location =
                profile != null
                                && profile.getLocation() != null
                                && !profile.getLocation().isBlank()
                        ? profile.getLocation().trim()
                        : null;
        return new PublicFarmerProfileResponse(userId, farmName, location, activeListings);
    }

    @Transactional
    public BuyerProfileResponse buyer(String email, BuyerProfileRequest request) {
        User user = user(email, Role.BUYER);
        BuyerProfile profile =
                buyers.findById(user.getId())
                        .map(
                                existing -> {
                                    existing.update(request.buyerName(), request.buyerType());
                                    return existing;
                                })
                        .orElseGet(
                                () ->
                                        new BuyerProfile(
                                                user, request.buyerName(), request.buyerType()));
        return BuyerProfileResponse.from(buyers.save(profile));
    }

    @Transactional(readOnly = true)
    public BuyerProfileResponse getBuyer(UUID userId, String requesterEmail) {
        User requester =
                users.findByEmailIgnoreCase(requesterEmail)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.UNAUTHORIZED, "User not found"));
        if (!requester.getId().equals(userId) && requester.getRole() != Role.ADMIN) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Access to buyer profile is forbidden");
        }
        return buyers.findById(userId)
                .map(BuyerProfileResponse::from)
                .orElseThrow(
                        () -> new ApiException(HttpStatus.NOT_FOUND, "Buyer profile not found"));
    }

    private User user(String email, Role role) {
        User user =
                users.findByEmailIgnoreCase(email)
                        .orElseThrow(
                                () -> new ApiException(HttpStatus.NOT_FOUND, "User not found"));
        if (user.getRole() != role)
            throw new ApiException(HttpStatus.FORBIDDEN, "Profile does not match account role");
        return user;
    }
}
