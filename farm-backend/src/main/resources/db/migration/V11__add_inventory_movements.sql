-- Inventory movements audit trail for stock changes
CREATE TABLE inventory_movements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    movement_type VARCHAR(20) NOT NULL CHECK (movement_type IN ('RESERVE','RELEASE','SETTLE_DELIVERY','ADJUSTMENT')),
    quantity NUMERIC(19,4) NOT NULL CHECK (quantity != 0),
    reference_type VARCHAR(20) NOT NULL CHECK (reference_type IN ('ORDER','ADJUSTMENT','MANUAL')),
    reference_id UUID,
    previous_available NUMERIC(19,4) NOT NULL,
    previous_reserved NUMERIC(19,4) NOT NULL,
    new_available NUMERIC(19,4) NOT NULL,
    new_reserved NUMERIC(19,4) NOT NULL,
    actor_id UUID REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_inventory_movements_product_time ON inventory_movements(product_id, created_at);
CREATE INDEX idx_inventory_movements_reference ON inventory_movements(reference_type, reference_id);