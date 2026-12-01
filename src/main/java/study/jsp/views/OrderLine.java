package study.jsp.views;

import java.math.BigDecimal;

public final class OrderLine {
    private final String sku;
    private final int quantity;
    private final BigDecimal lineTotal;

    public OrderLine(String sku, int quantity, BigDecimal lineTotal) {
        this.sku = sku;
        this.quantity = quantity;
        this.lineTotal = lineTotal;
    }

    public String getSku() {
        return sku;
    }

    public int getQuantity() {
        return quantity;
    }

    public BigDecimal getLineTotal() {
        return lineTotal;
    }
}
