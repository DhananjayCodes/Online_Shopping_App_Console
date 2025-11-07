#!/bin/bash

# Create Product.java
cat > Product.java << 'JAVA1'
import java.io.Serializable;

public class Product implements Serializable {
    private static final long serialVersionUID = 1L;
    private int id;
    private String name;
    private String category;
    private double price;
    private int stock;

    public Product(int id, String name, String category, double price, int stock) {
        this.id = id;
        this.name = name;
        this.category = category;
        this.price = price;
        this.stock = stock;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }

    @Override
    public String toString() {
        return String.format("ID: %d | %-25s | %-15s | ₹%.2f | Stock: %d", 
                           id, name, category, price, stock);
    }
}
JAVA1

echo "✓ Created Product.java"

# Create CartItem.java
cat > CartItem.java << 'JAVA2'
import java.io.Serializable;

public class CartItem implements Serializable {
    private static final long serialVersionUID = 1L;
    private Product product;
    private int quantity;

    public CartItem(Product product, int quantity) {
        this.product = product;
        this.quantity = quantity;
    }

    public Product getProduct() { return product; }
    public void setProduct(Product product) { this.product = product; }
    
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    
    public double getTotalPrice() {
        return product.getPrice() * quantity;
    }

    @Override
    public String toString() {
        return String.format("%-25s | Qty: %d | ₹%.2f each | Total: ₹%.2f", 
                           product.getName(), quantity, product.getPrice(), getTotalPrice());
    }
}
JAVA2

echo "✓ Created CartItem.java"

# Create Custom Exceptions
cat > InsufficientStockException.java << 'JAVA3'
public class InsufficientStockException extends Exception {
    public InsufficientStockException(String message) {
        super(message);
    }
}

class ProductNotFoundException extends Exception {
    public ProductNotFoundException(String message) {
        super(message);
    }
}

class InvalidInputException extends Exception {
    public InvalidInputException(String message) {
        super(message);
    }
}
JAVA3

echo "✓ Created InsufficientStockException.java (with all exceptions)"

echo "✓ All files created successfully!"
echo "Now run: bash create_files.sh"
