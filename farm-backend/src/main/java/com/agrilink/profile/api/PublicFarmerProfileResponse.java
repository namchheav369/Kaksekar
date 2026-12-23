package com.agrilink.profile.api;

import com.agrilink.product.api.PublicProductResponse;

import java.util.List;
import java.util.UUID;

public record PublicFarmerProfileResponse(
        UUID userId,
        String farmName,
        String location,
        List<PublicProductResponse> activeListings) {}
