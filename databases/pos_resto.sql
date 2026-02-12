-- ========================================
-- POS RESTO DATABASE V1
-- ========================================

CREATE DATABASE IF NOT EXISTS pos_resto;
USE pos_resto;

-- ========================================
-- TABLE: users
-- ========================================

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin','kasir','owner') NOT NULL DEFAULT 'kasir',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ========================================
-- TABLE: categories
-- ========================================

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ========================================
-- TABLE: products
-- ========================================

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    stock INT DEFAULT 0,
    image_path VARCHAR(255) DEFAULT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- ========================================
-- TABLE: transactions
-- ========================================

CREATE TABLE transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_number VARCHAR(50) NOT NULL UNIQUE,
    total_amount DECIMAL(12,2) NOT NULL,
    payment_method ENUM('cash','dana_qris') DEFAULT NULL,
    payment_status ENUM('pending','paid','failed') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ========================================
-- TABLE: transaction_items
-- ========================================

CREATE TABLE transaction_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,

    CONSTRAINT fk_item_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_item_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ========================================
-- TABLE: payments
-- ========================================

CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT NOT NULL,
    payment_reference VARCHAR(100),
    payment_status ENUM('pending','paid','failed') DEFAULT 'pending',
    response_payload TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ========================================
-- INDEX OPTIMIZATION
-- ========================================

CREATE INDEX idx_product_category ON products(category_id);
CREATE INDEX idx_transaction_date ON transactions(created_at);
CREATE INDEX idx_payment_reference ON payments(payment_reference);

-- ========================================
-- DEFAULT DATA (SEED DATA)
-- ========================================

-- Default Admin User
-- Password: admin123 (BELUM HASH, nanti kita update setelah pakai bcrypt di Flask)
INSERT INTO users (name, username, password_hash, role)
VALUES ('Super Admin', 'admin', 'admin123', 'admin');

-- Sample Categories
INSERT INTO categories (name) VALUES
('Makanan'),
('Minuman');


-- Sample Products Baru (dengan image_path)
INSERT INTO products (category_id, name, price, stock, image_path) VALUES
(1, 'Nasi Telur Dadar', 10000, 40, 'nasi_telur_dadar.jpg'),
(1, 'Pisang Stik', 10000, 30, 'pisang_stik.jpg'),
(1, 'Nasi Goreng Cakalang', 18000, 25, 'nasi_goreng_cakalang.jpg'),
(1, 'Nasi Goreng Special', 22000, 20, 'nasi_goreng_special.jpg'),
(1, 'Ayam Geprek', 23000, 35, 'ayam_geprek.jpg'),
(1, 'Tinutuan', 10000, 28, 'tinutuan.jpg'),
(2, 'Orange Drink', 8000, 50, 'orange_drink.jpg'),
(2, 'Matcha Drink', 10000, 40, 'matcha_drink.jpg'),
(2, 'Lemon Drink', 8000, 45, 'lemon_drink.jpg'),
(2, 'Water', 3000, 100, 'water.jpg'),
(2, 'Milk Drink', 14000, 30, 'milk_drink.jpg');

-- ========================================
-- END OF FILE
-- ========================================
