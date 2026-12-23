package com.agrilink.product.repository;

import com.agrilink.product.domain.InventoryMovement;
import com.agrilink.product.domain.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface InventoryMovementRepository extends JpaRepository<InventoryMovement, UUID> {
    List<InventoryMovement> findByProductIdOrderByCreatedAtDesc(UUID productId);
    List<InventoryMovement> findByReferenceTypeAndReferenceId(String referenceType, UUID referenceId);
}