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
