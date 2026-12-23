package com.agrilink.product.api;

import com.agrilink.product.domain.Product;
import com.agrilink.profile.domain.FarmerProfile;

import java.math.BigDecimal;
import java.util.UUID;

public record PublicProductResponse(
        UUID id,
        String title,
        BigDecimal price,
        String currency,
        BigDecimal availableQty,
        String status,
        UUID farmerId,
        String farmerName,
        String category,
        String unit,
        String location) {
    public static PublicProductResponse from(Product product, FarmerProfile farmerProfile) {
        String farmName =
                farmerProfile != null
                                && farmerProfile.getFarmName() != null
                                && !farmerProfile.getFarmName().isBlank()
                        ? farmerProfile.getFarmName().trim()
                        : null;
        String accountName =
                product.getFarmer().getFullName() != null
                                && !product.getFarmer().getFullName().isBlank()
                        ? product.getFarmer().getFullName().trim()
                        : null;
        String displayName =
                farmName != null
                        ? farmName
                        : accountName != null ? accountName : "Local Grower";
        String location =
                farmerProfile != null
                                && farmerProfile.getLocation() != null
                                && !farmerProfile.getLocation().isBlank()
                        ? farmerProfile.getLocation().trim()
                        : null;
        return new PublicProductResponse(
                product.getId(),
                product.getTitle(),
                product.getPrice(),
                product.getCurrency(),
                product.getAvailableQty(),
                product.getStatus(),
                product.getFarmer().getId(),
                displayName,
                product.getCategory().getNameEn(),
                product.getUnit().getCode(),
                location);
    }
}
