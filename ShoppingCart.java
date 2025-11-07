import java.util.*;
import java.io.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class ShoppingCart {
    private Map<Integer, CartItem> items;
    private ProductManager productManager;

    public ShoppingCart(ProductManager productManager) {
        this.items = new HashMap<>();
        this.productManager = productManager;
    }

    public void addItem(int productId, int quantity) throws ProductNotFoundException, InsufficientStockException {
        Product product = productManager.getProductById(productId);
        
        if (product.getStock() < quantity) {
            throw new InsufficientStockException("Insufficient stock! Available: " + product.getStock());
        }

        if (items.containsKey(productId)) {
            CartItem existingItem = items.get(productId);
            int newQuantity = existingItem.getQuantity() + quantity;
            
            if (product.getStock() < newQuantity) {
                throw new InsufficientStockException("Insufficient stock! Available: " + product.getStock());
            }
            existingItem.setQuantity(newQuantity);
        } else {
            items.put(productId, new CartItem(product, quantity));
        }
        
        System.out.println("Added to cart successfully!");
    }

    public void removeItem(int productId) throws ProductNotFoundException {
        if (!items.containsKey(productId)) {
            throw new ProductNotFoundException("Product not in cart!");
        }
        items.remove(productId);
        System.out.println("Item removed from cart!");
    }

    public void updateQuantity(int productId, int newQuantity) throws ProductNotFoundException, InsufficientStockException {
        if (!items.containsKey(productId)) {
            throw new ProductNotFoundException("Product not in cart!");
        }
        
        Product product = productManager.getProductById(productId);
        if (product.getStock() < newQuantity) {
            throw new InsufficientStockException("Insufficient stock! Available: " + product.getStock());
        }
        
        items.get(productId).setQuantity(newQuantity);
        System.out.println("Quantity updated!");
    }

    public void viewCart() {
        if (items.isEmpty()) {
            System.out.println("Your cart is empty!");
            return;
        }

        System.out.println("\n================================================================================");
        System.out.println("                           YOUR SHOPPING CART");
        System.out.println("================================================================================");
        
        for (CartItem item : items.values()) {
            System.out.println(item);
        }
        
        System.out.println("--------------------------------------------------------------------------------");
        System.out.printf("TOTAL AMOUNT: Rs.%.2f\n", getTotalAmount());
        System.out.println("================================================================================");
    }

    public double getTotalAmount() {
        double total = 0;
        for (CartItem item : items.values()) {
            total += item.getTotalPrice();
        }
        return total;
    }

    public void checkout() throws ProductNotFoundException {
        if (items.isEmpty()) {
            System.out.println("Your cart is empty! Add items before checkout.");
            return;
        }

        for (CartItem item : items.values()) {
            productManager.updateStock(item.getProduct().getId(), item.getQuantity());
        }

        generateBill();
        items.clear();
    }

    private void generateBill() {
        String billFileName = "bill_" + System.currentTimeMillis() + ".txt";
        
        try (PrintWriter writer = new PrintWriter(new FileWriter(billFileName))) {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");
            String dateTime = LocalDateTime.now().format(formatter);
            
            writer.println("================================================================================");
            writer.println("                        ONLINE SHOPPING STORE");
            writer.println("                           INVOICE/BILL");
            writer.println("================================================================================");
            writer.println("Date & Time: " + dateTime);
            writer.println("================================================================================");
            writer.println();
            writer.printf("%-30s %10s %15s %15s\n", "PRODUCT", "QUANTITY", "PRICE", "TOTAL");
            writer.println("--------------------------------------------------------------------------------");
            
            double subtotal = 0;
            for (CartItem item : items.values()) {
                writer.printf("%-30s %10d %15.2f %15.2f\n", 
                    item.getProduct().getName(), 
                    item.getQuantity(),
                    item.getProduct().getPrice(),
                    item.getTotalPrice());
                subtotal += item.getTotalPrice();
            }
            
            writer.println("--------------------------------------------------------------------------------");
            writer.printf("%-56s %15.2f\n", "SUBTOTAL:", subtotal);
            
            double tax = subtotal * 0.18;
            writer.printf("%-56s %15.2f\n", "GST (18%):", tax);
            
            double total = subtotal + tax;
            writer.println("================================================================================");
            writer.printf("%-56s %15.2f\n", "TOTAL AMOUNT:", total);
            writer.println("================================================================================");
            writer.println();
            writer.println("                   Thank you for shopping with us!");
            writer.println("                        Please visit again!");
            writer.println("================================================================================");
            
            System.out.println("\nOrder placed successfully!");
            System.out.println("Bill saved as: " + billFileName);
            System.out.printf("Total Amount Paid: Rs.%.2f (including GST)\n", total);
            
        } catch (IOException e) {
            System.out.println("Error generating bill: " + e.getMessage());
        }
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }
}
