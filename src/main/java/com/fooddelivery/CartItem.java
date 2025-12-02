package com.fooddelivery;

import java.io.Serializable;

/**
 * Simple CartItem POJO stored in session.
 */
public class CartItem implements Serializable {
    private int menuItemId;
    private int restaurantId;
    private String name;
    private double price;
    private int quantity;

    public CartItem() {}

    public CartItem(int menuItemId, int restaurantId, String name, double price, int quantity) {
        this.menuItemId = menuItemId;
        this.restaurantId = restaurantId;
        this.name = name;
        this.price = price;
        this.quantity = quantity;
    }

    public int getMenuItemId() { return menuItemId; }
    public void setMenuItemId(int menuItemId) { this.menuItemId = menuItemId; }

    public int getRestaurantId() { return restaurantId; }
    public void setRestaurantId(int restaurantId) { this.restaurantId = restaurantId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
}
