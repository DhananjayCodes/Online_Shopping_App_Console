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
