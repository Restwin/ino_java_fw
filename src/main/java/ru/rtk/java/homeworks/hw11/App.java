package ru.rtk.java.homeworks.hw11;

import org.flywaydb.core.Flyway;

import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import java.util.Properties;

public class App {

    private static final Properties properties = new Properties();

    public static void main(String[] args) {
        Connection connection = null;
        try {
            // 1. Загружаем свойства подключения
            loadProperties();
            System.out.println("Файл свойств успешно загружен.");

            // 2. Настройка Flyway и применение миграций
            System.out.println("Старт миграции БД.");
            Flyway flyway = Flyway.configure()
                    .dataSource(properties.getProperty("db.url"), properties.getProperty("db.user"), properties.getProperty("db.password"))
                    .locations("db/migration")
                    .load();

            flyway.migrate();
            System.out.println("Миграции проведены.");

            // 2. Получаем соединение с базой данных
            connection = getConnection();
            System.out.println("Соединение с базой данных установлено.");

            // 3. Устанавливаем ручное управление транзакциями
            connection.setAutoCommit(false);
            System.out.println("Включен ручной режим управления транзакциями.");

            System.out.println("\nДемонстрация CRUD-операций.");

            // 4. Выполняем CRUD-операции
            // Создание
            int newProductId = insertNewProduct(connection, "Портативная колонка JBL", 9990.99, 75, "Аудио");
            int newCustomerId = insertNewCustomer(connection, "Артур", "Пирожков", "arthur.p@example.com", "+79991234567");

            // Создание заказа
            createOrder(connection, newCustomerId, newProductId, 2);

            // Чтение
            readLastFiveOrders(connection);

            // Обновление
            updateProductPrice(connection, newProductId, 9500.00);
            updateProductQuantity(connection, newProductId, 70);

            // Удаление
            deleteTestData(connection, newProductId, newCustomerId);

            // 5. Если все операции прошли успешно, подтверждаем транзакцию
            connection.commit();
            System.out.println("\nТранзакция успешно подтверждена (commit). Все изменения сохранены.");

        } catch (Exception e) {
            System.err.println("Произошла ошибка: " + e.getMessage());
            // 6. Если произошла ошибка, откатываем все изменения
            if (connection != null) {
                try {
                    System.err.println("Откатываем изменения...");
                    connection.rollback();
                    System.err.println("Транзакция отменена (rollback). Изменения не сохранены.");
                } catch (SQLException ex) {
                    System.err.println("Ошибка при попытке отката транзакции: " + ex.getMessage());
                }
            }
        } finally {
            // 7. Закрываем соединение в любом случае
            if (connection != null) {
                try {
                    connection.close();
                    System.out.println("\nСоединение с базой данных закрыто.");
                } catch (SQLException e) {
                    System.err.println("Ошибка при закрытии соединения: " + e.getMessage());
                }
            }
        }
    }

    /**
     * Загружает свойства из файла application.properties
     */
    private static void loadProperties() throws IOException {
        try (InputStream input = App.class.getClassLoader().getResourceAsStream("application.properties")) {
            if (input == null) {
                System.out.println("Не удалось найти файл application.properties");
                return;
            }
            properties.load(input);
        }
    }

    /**
     * Устанавливает соединение с базой данных, используя загруженные свойства
     */
    private static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(
                properties.getProperty("db.url"),
                properties.getProperty("db.user"),
                properties.getProperty("db.password")
        );
    }

    /**
     * CREATE: Вставка нового товара.
     * Возвращает ID созданного товара.
     */
    private static int insertNewProduct(Connection conn, String description, double price, int quantity, String category) throws SQLException {
        System.out.println("\n--- 1. CREATE: Вставка нового товара ---");
        String sql = "INSERT INTO product (description, price, quantity, category) VALUES (?, ?, ?, ?)";
        int generatedId = -1;

        // try-with-resources гарантирует, что PreparedStatement будет закрыт автоматически
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, description);
            pstmt.setDouble(2, price);
            pstmt.setInt(3, quantity);
            pstmt.setString(4, category);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                // Получаем сгенерированный базой данных ID
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        generatedId = rs.getInt(1);
                        System.out.printf("Товар '%s' успешно добавлен с ID = %d\n", description, generatedId);
                    }
                }
            }
        }
        return generatedId;
    }

    /**
     * CREATE: Вставка нового покупателя.
     * Возвращает ID созданного покупателя.
     */
    private static int insertNewCustomer(Connection conn, String firstName, String lastName, String email, String phone) throws SQLException {
        System.out.println("\n--- 2. CREATE: Вставка нового покупателя ---");
        String sql = "INSERT INTO customer (first_name, last_name, email, phone) VALUES (?, ?, ?, ?)";
        int generatedId = -1;

        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, firstName);
            pstmt.setString(2, lastName);
            pstmt.setString(3, email);
            pstmt.setString(4, phone);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        generatedId = rs.getInt(1);
                        System.out.printf("Покупатель '%s %s' успешно добавлен с ID = %d\n", firstName, lastName, generatedId);
                    }
                }
            }
        }
        return generatedId;
    }

    /**
     * CREATE: Создание заказа для покупателя.
     */
    private static void createOrder(Connection conn, int customerId, int productId, int quantity) throws SQLException {
        System.out.println("\n--- 3. CREATE: Создание нового заказа ---");
        String orderSql = "INSERT INTO \"order\" (customer_id, status_id) VALUES (?, 1)"; // Статус 'Новый' (ID=1)
        String orderItemSql = "INSERT INTO order_item (order_id, product_id, quantity, price_per_unit) VALUES (?, ?, ?, (SELECT price FROM product WHERE id = ?))";
        int orderId = -1;

        // Вставка в таблицу "order"
        try (PreparedStatement pstmt = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setInt(1, customerId);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                        System.out.printf("Создан заказ с ID = %d для клиента ID = %d\n", orderId, customerId);
                    }
                }
            }
        }

        if (orderId == -1) {
            throw new SQLException("Не удалось создать заказ.");
        }

        // Вставка в таблицу order_item
        try (PreparedStatement pstmt = conn.prepareStatement(orderItemSql)) {
            pstmt.setInt(1, orderId);
            pstmt.setInt(2, productId);
            pstmt.setInt(3, quantity);
            pstmt.setInt(4, productId); // Для подзапроса цены

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.printf("В заказ ID = %d добавлен товар ID = %d в количестве %d шт.\n", orderId, productId, quantity);
            }
        }
    }

    /**
     * READ: Чтение и вывод последних 5 заказов с информацией о товарах и покупателях.
     */
    private static void readLastFiveOrders(Connection conn) throws SQLException {
        System.out.println("\n--- 4. READ: Вывод последних 5 заказов ---");
        String sql = "SELECT " +
                "o.id AS order_id, o.order_date, c.first_name, c.last_name, p.description, oi.quantity, os.status_name " +
                "FROM \"order\" o " +
                "JOIN customer c ON o.customer_id = c.id " +
                "JOIN order_status os ON o.status_id = os.id " +
                "JOIN order_item oi ON o.id = oi.order_id " +
                "JOIN product p ON oi.product_id = p.id " +
                "ORDER BY o.order_date DESC " +
                "LIMIT 5";

        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            System.out.println("ID Заказа | Дата и время         | Клиент                | Товар                          | Кол-во | Статус");
            System.out.println("----------|----------------------|-----------------------|--------------------------------|--------|----------");
            while (rs.next()) {
                System.out.printf("%-9d | %-20s | %-21s | %-30s | %-6d | %s\n",
                        rs.getInt("order_id"),
                        rs.getTimestamp("order_date").toLocalDateTime().toString().replace("T", " "),
                        rs.getString("first_name") + " " + rs.getString("last_name"),
                        rs.getString("description"),
                        rs.getInt("quantity"),
                        rs.getString("status_name"));
            }
        }
    }

    /**
     * UPDATE: Обновление цены товара.
     */
    private static void updateProductPrice(Connection conn, int productId, double newPrice) throws SQLException {
        System.out.println("\n--- 5. UPDATE: Обновление цены товара ---");
        String sql = "UPDATE product SET price = ? WHERE id = ?";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDouble(1, newPrice);
            pstmt.setInt(2, productId);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.printf("Цена товара с ID = %d успешно обновлена на %.2f\n", productId, newPrice);
            } else {
                System.out.println("Товар с ID = " + productId + " не найден для обновления цены.");
            }
        }
    }

    /**
     * UPDATE: Обновление количества товара на складе.
     */
    private static void updateProductQuantity(Connection conn, int productId, int newQuantity) throws SQLException {
        System.out.println("\n--- 6. UPDATE: Обновление количества товара ---");
        String sql = "UPDATE product SET quantity = ? WHERE id = ?";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, newQuantity);
            pstmt.setInt(2, productId);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.printf("Количество товара с ID = %d успешно обновлено на %d\n", productId, newQuantity);
            } else {
                System.out.println("Товар с ID = " + productId + " не найден для обновления количества.");
            }
        }
    }

    /**
     * DELETE: Удаление созданных тестовых записей (покупателя и товара).
     * Заказы удалятся автоматически благодаря ON DELETE CASCADE.
     */
    private static void deleteTestData(Connection conn, int productId, int customerId) throws SQLException {
        System.out.println("\n--- 7. DELETE: Удаление тестовых записей ---");

        // Удаляем клиента. Связанный с ним заказ и состав заказа удалятся каскадно.
        String deleteCustomerSql = "DELETE FROM customer WHERE id = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(deleteCustomerSql)) {
            pstmt.setInt(1, customerId);
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.printf("Тестовый покупатель с ID = %d и все его заказы удалены.\n", customerId);
            }
        }

        // Удаляем товар.
        String deleteProductSql = "DELETE FROM product WHERE id = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(deleteProductSql)) {
            pstmt.setInt(1, productId);
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                System.out.printf("Тестовый товар с ID = %d удален.\n", productId);
            }
        }
    }
}