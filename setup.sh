#!/bin/bash

echo "Creating all Java files..."

# 1. Product.java
cat > Product.java << 'JAVA_END'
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
        return String.format("ID: %d | %-25s | %-15s | Rs.%.2f | Stock: %d", 
                           id, name, category, price, stock);
    }
}
JAVA_END
echo "✓ Product.java created"

# 2. CartItem.java
cat > CartItem.java << 'JAVA_END'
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
        return String.format("%-25s | Qty: %d | Rs.%.2f each | Total: Rs.%.2f", 
                           product.getName(), quantity, product.getPrice(), getTotalPrice());
    }
}
JAVA_END
echo "✓ CartItem.java created"

# 3. Exceptions
cat > InsufficientStockException.java << 'JAVA_END'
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
JAVA_END
echo "✓ InsufficientStockException.java created"

# 4. ProductManager.java
cat > ProductManager.java << 'JAVA_END'
import java.io.*;
import java.util.*;

public class ProductManager {
    private static final String PRODUCTS_FILE = "products.dat";
    private Map<Integer, Product> products;

    public ProductManager() {
        products = new HashMap<>();
        loadProducts();
        
        if (products.isEmpty()) {
            initializeSampleProducts();
            saveProducts();
        }
    }

    private void initializeSampleProducts() {
        products.put(1, new Product(1, "Samsung Galaxy S23", "Electronics", 79999.00, 15));
        products.put(2, new Product(2, "Apple iPhone 15", "Electronics", 89999.00, 10));
        products.put(3, new Product(3, "Sony WH-1000XM5", "Electronics", 29990.00, 25));
        products.put(4, new Product(4, "Nike Air Max", "Fashion", 8999.00, 30));
        products.put(5, new Product(5, "Adidas Ultraboost", "Fashion", 12999.00, 20));
        products.put(6, new Product(6, "Levis Jeans", "Fashion", 3499.00, 40));
        products.put(7, new Product(7, "The Alchemist Book", "Books", 299.00, 50));
        products.put(8, new Product(8, "Atomic Habits Book", "Books", 399.00, 35));
        products.put(9, new Product(9, "HP Laptop", "Electronics", 55999.00, 12));
        products.put(10, new Product(10, "Wooden Study Table", "Furniture", 8999.00, 8));
    }

    public List<Product> getAllProducts() {
        return new ArrayList<>(products.values());
    }

    public List<Product> getProductsByCategory(String category) {
        List<Product> result = new ArrayList<>();
        for (Product p : products.values()) {
            if (p.getCategory().equalsIgnoreCase(category)) {
                result.add(p);
            }
        }
        return result;
    }

    public Product getProductById(int id) throws ProductNotFoundException {
        Product product = products.get(id);
        if (product == null) {
            throw new ProductNotFoundException("Product with ID " + id + " not found!");
        }
        return product;
    }

    public void updateStock(int productId, int quantity) throws ProductNotFoundException {
        Product product = getProductById(productId);
        product.setStock(product.getStock() - quantity);
        saveProducts();
    }

    public Set<String> getCategories() {
        Set<String> categories = new HashSet<>();
        for (Product p : products.values()) {
            categories.add(p.getCategory());
        }
        return categories;
    }

    @SuppressWarnings("unchecked")
    private void loadProducts() {
        try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(PRODUCTS_FILE))) {
            products = (Map<Integer, Product>) ois.readObject();
        } catch (FileNotFoundException e) {
            System.out.println("Products file not found. Creating new inventory...");
        } catch (IOException | ClassNotFoundException e) {
            System.out.println("Error loading products: " + e.getMessage());
        }
    }

    public void saveProducts() {
        try (ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream(PRODUCTS_FILE))) {
            oos.writeObject(products);
        } catch (IOException e) {
            System.out.println("Error saving products: " + e.getMessage());
        }
    }
}
JAVA_END
echo "✓ ProductManager.java created"

# 5. ShoppingCart.java
cat > ShoppingCart.java << 'JAVA_END'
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
JAVA_END
echo "✓ ShoppingCart.java created"

# 6. OnlineShoppingApp.java (Main class) - Part 1
cat > OnlineShoppingApp.java << 'JAVA_END'
import java.util.*;

public class OnlineShoppingApp {
    private static Scanner scanner = new Scanner(System.in);
    private static ProductManager productManager;
    private static ShoppingCart cart;

    public static void main(String[] args) {
        productManager = new ProductManager();
        cart = new ShoppingCart(productManager);
        
        displayWelcome();
        
        boolean running = true;
        while (running) {
            try {
                displayMainMenu();
                int choice = getIntInput("Enter your choice: ");
                
                switch (choice) {
                    case 1: browseProducts(); break;
                    case 2: browseByCategory(); break;
                    case 3: searchProduct(); break;
                    case 4: viewCart(); break;
                    case 5: manageCart(); break;
                    case 6: checkout(); break;
                    case 7: running = false; displayGoodbye(); break;
                    default: System.out.println("Invalid choice! Please try again.");
                }
            } catch (InputMismatchException e) {
                System.out.println("Invalid input! Please enter a number.");
                scanner.nextLine();
            } catch (Exception e) {
                System.out.println("Error: " + e.getMessage());
            }
        }
        scanner.close();
    }

    private static void displayWelcome() {
        System.out.println("\n================================================================================");
        System.out.println("                     WELCOME TO ONLINE SHOPPING STORE");
        System.out.println("                        Your One-Stop Shop!");
        System.out.println("================================================================================");
    }

    private static void displayMainMenu() {
        System.out.println("\n================================================================================");
        System.out.println("                              MAIN MENU");
        System.out.println("================================================================================");
        System.out.println("  1. Browse All Products");
        System.out.println("  2. Browse by Category");
        System.out.println("  3. Search Product");
        System.out.println("  4. View Cart");
        System.out.println("  5. Manage Cart (Update/Remove items)");
        System.out.println("  6. Checkout");
        System.out.println("  7. Exit");
        System.out.println("================================================================================");
    }

    private static void browseProducts() {
        System.out.println("\n================================================================================");
        System.out.println("                           ALL PRODUCTS");
        System.out.println("================================================================================");
        displayProductList(productManager.getAllProducts());
        System.out.print("\nWould you like to add a product to cart? (y/n): ");
        if (scanner.next().equalsIgnoreCase("y")) {
            scanner.nextLine();
            addToCartFlow();
        } else {
            scanner.nextLine();
        }
    }

    private static void browseByCategory() {
        System.out.println("\n================================================================================");
        System.out.println("                           CATEGORIES");
        System.out.println("================================================================================");
        Set<String> categories = productManager.getCategories();
        List<String> categoryList = new ArrayList<>(categories);
        int index = 1;
        for (String category : categoryList) {
            System.out.println("  " + index++ + ". " + category);
        }
        System.out.print("\nSelect category number: ");
        try {
            int choice = scanner.nextInt();
            scanner.nextLine();
            if (choice < 1 || choice > categoryList.size()) {
                throw new InvalidInputException("Invalid category selection!");
            }
            String selectedCategory = categoryList.get(choice - 1);
            List<Product> products = productManager.getProductsByCategory(selectedCategory);
            System.out.println("\n================================================================================");
            System.out.println("                    PRODUCTS IN: " + selectedCategory.toUpperCase());
            System.out.println("================================================================================");
            displayProductList(products);
            System.out.print("\nWould you like to add a product to cart? (y/n): ");
            if (scanner.next().equalsIgnoreCase("y")) {
                scanner.nextLine();
                addToCartFlow();
            } else {
                scanner.nextLine();
            }
        } catch (InputMismatchException e) {
            System.out.println("Invalid input!");
            scanner.nextLine();
        } catch (InvalidInputException e) {
            System.out.println(e.getMessage());
        }
    }

    private static void searchProduct() {
        System.out.print("\nEnter product ID to search: ");
        try {
            int id = scanner.nextInt();
            scanner.nextLine();
            Product product = productManager.getProductById(id);
            System.out.println("\n================================================================================");
            System.out.println("                         PRODUCT DETAILS");
            System.out.println("================================================================================");
            System.out.println(product);
            System.out.println("================================================================================");
            System.out.print("\nAdd to cart? (y/n): ");
            if (scanner.next().equalsIgnoreCase("y")) {
                scanner.nextLine();
                System.out.print("Enter quantity: ");
                int quantity = scanner.nextInt();
                scanner.nextLine();
                cart.addItem(id, quantity);
            } else {
                scanner.nextLine();
            }
        } catch (InputMismatchException e) {
            System.out.println("Invalid input!");
            scanner.nextLine();
        } catch (ProductNotFoundException | InsufficientStockException e) {
            System.out.println(e.getMessage());
        }
    }

    private static void addToCartFlow() {
        try {
            System.out.print("Enter Product ID: ");
            int productId = scanner.nextInt();
            System.out.print("Enter Quantity: ");
            int quantity = scanner.nextInt();
            scanner.nextLine();
            if (quantity <= 0) {
                throw new InvalidInputException("Quantity must be positive!");
            }
            cart.addItem(productId, quantity);
        } catch (InputMismatchException e) {
            System.out.println("Invalid input! Please enter numbers only.");
            scanner.nextLine();
        } catch (ProductNotFoundException | InsufficientStockException | InvalidInputException e) {
            System.out.println(e.getMessage());
        }
    }

    private static void viewCart() {
        cart.viewCart();
    }

    private static void manageCart() {
        if (cart.isEmpty()) {
            System.out.println("Your cart is empty!");
            return;
        }
        cart.viewCart();
        System.out.println("\n1. Update Quantity");
        System.out.println("2. Remove Item");
        System.out.println("3. Back to Main Menu");
        System.out.print("Enter choice: ");
        try {
            int choice = scanner.nextInt();
            scanner.nextLine();
            switch (choice) {
                case 1:
                    System.out.print("Enter Product ID: ");
                    int updateId = scanner.nextInt();
                    System.out.print("Enter New Quantity: ");
                    int newQty = scanner.nextInt();
                    scanner.nextLine();
                    cart.updateQuantity(updateId, newQty);
                    break;
                case 2:
                    System.out.print("Enter Product ID to remove: ");
                    int removeId = scanner.nextInt();
                    scanner.nextLine();
                    cart.removeItem(removeId);
                    break;
                case 3:
                    return;
                default:
                    System.out.println("Invalid choice!");
            }
        } catch (InputMismatchException e) {
            System.out.println("Invalid input!");
            scanner.nextLine();
        } catch (ProductNotFoundException | InsufficientStockException e) {
            System.out.println(e.getMessage());
        }
    }

    private static void checkout() {
        try {
            if (cart.isEmpty()) {
                System.out.println("Your cart is empty! Add items before checkout.");
                return;
            }
            cart.viewCart();
            System.out.print("\nProceed to checkout? (y/n): ");
            if (scanner.next().equalsIgnoreCase("y")) {
                scanner.nextLine();
                cart.checkout();
            } else {
                scanner.nextLine();
                System.out.println("Checkout cancelled.");
            }
        } catch (ProductNotFoundException e) {
            System.out.println("Error during checkout: " + e.getMessage());
        }
    }

    private static void displayProductList(List<Product> products) {
        if (products.isEmpty()) {
            System.out.println("No products available.");
            return;
        }
        for (Product product : products) {
            System.out.println(product);
        }
    }

    private static int getIntInput(String prompt) {
        System.out.print(prompt);
        while (!scanner.hasNextInt()) {
            System.out.print("Invalid input! " + prompt);
            scanner.next();
        }
        int value = scanner.nextInt();
        scanner.nextLine();
        return value;
    }

    private static void displayGoodbye() {
        System.out.println("\n================================================================================");
        System.out.println("              Thank you for shopping with us!");
        System.out.println("                    Visit again soon!");
        System.out.println("================================================================================");
    }
}
JAVA_END
echo "✓ OnlineShoppingApp.java created"

echo ""
echo "==================================================================="
echo "All files created successfully!"
echo "==================================================================="
ls -l *.java
