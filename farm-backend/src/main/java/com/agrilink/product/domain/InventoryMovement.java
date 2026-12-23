package com.agrilink.product.domain;

import com.agrilink.auth.domain.User;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "inventory_movements")
public class InventoryMovement {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @Column(name = "movement_type", nullable = false, length = 20)
    private String movementType;

    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal quantity;

    @Column(name = "reference_type", nullable = false, length = 20)
    private String referenceType;

    @Column(name = "reference_id")
    private UUID referenceId;

    @Column(name = "previous_available", nullable = false, precision = 19, scale = 4)
    private BigDecimal previousAvailable;

    @Column(name = "previous_reserved", nullable = false, precision = 19, scale = 4)
    private BigDecimal previousReserved;

    @Column(name = "new_available", nullable = false, precision = 19, scale = 4)
    private BigDecimal newAvailable;

    @Column(name = "new_reserved", nullable = false, precision = 19, scale = 4)
    private BigDecimal newReserved;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "actor_id")
    private User actor;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    protected InventoryMovement() {}

    public InventoryMovement(
            Product product,
            String movementType,
            BigDecimal quantity,
            String referenceType,
            UUID referenceId,
            BigDecimal previousAvailable,
            BigDecimal previousReserved,
            BigDecimal newAvailable,
            BigDecimal newReserved,
            User actor) {
        this.product = product;
        this.movementType = movementType;
        this.quantity = quantity;
        this.referenceType = referenceType;
        this.referenceId = referenceId;
        this.previousAvailable = previousAvailable;
        this.previousReserved = previousReserved;
        this.newAvailable = newAvailable;
        this.newReserved = newReserved;
        this.actor = actor;
    }

    public UUID getId() { return id; }
    public Product getProduct() { return product; }
    public String getMovementType() { return movementType; }
    public BigDecimal getQuantity() { return quantity; }
    public String getReferenceType() { return referenceType; }
    public UUID getReferenceId() { return referenceId; }
    public BigDecimal getPreviousAvailable() { return previousAvailable; }
    public BigDecimal getPreviousReserved() { return previousReserved; }
    public BigDecimal getNewAvailable() { return newAvailable; }
    public BigDecimal getNewReserved() { return newReserved; }
    public User getActor() { return actor; }
    public Instant getCreatedAt() { return createdAt; }
}