DROP DATABASE IF EXISTS sistema_bancario;
CREATE DATABASE sistema_bancario CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sistema_bancario;

CREATE TABLE users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  role ENUM('client','admin') NOT NULL DEFAULT 'client',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_users_role (role),
  INDEX idx_users_username (username)
) ENGINE=InnoDB;

CREATE TABLE accounts (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL UNIQUE,
  account_number VARCHAR(16) NOT NULL UNIQUE,
  balance DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_accounts_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_accounts_number (account_number)
) ENGINE=InnoDB;

CREATE TABLE codes (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(30) NOT NULL UNIQUE,
  type ENUM('admin_reg','deposit') NOT NULL,
  amount DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  is_used TINYINT(1) NOT NULL DEFAULT 0,
  used_at TIMESTAMP NULL DEFAULT NULL,
  INDEX idx_codes_lookup (code, type, is_used)
) ENGINE=InnoDB;

CREATE TABLE deposits (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  account_id INT UNSIGNED NOT NULL,
  code_id INT UNSIGNED NOT NULL UNIQUE,
  amount DECIMAL(12,2) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_deposits_account FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_deposits_code FOREIGN KEY (code_id) REFERENCES codes(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE transfers (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sender_account_id INT UNSIGNED NOT NULL,
  receiver_account_id INT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_transfers_sender FOREIGN KEY (sender_account_id) REFERENCES accounts(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_transfers_receiver FOREIGN KEY (receiver_account_id) REFERENCES accounts(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  INDEX idx_transfers_sender (sender_account_id),
  INDEX idx_transfers_receiver (receiver_account_id)
) ENGINE=InnoDB;

INSERT INTO codes (code, type, amount, is_used) VALUES
('ADM-2026-MASTER','admin_reg',0.00,0),
('ADM-2026-BACKUP','admin_reg',0.00,0),
('DEP-500-MXN','deposit',500.00,0),
('DEP-1000-MXN','deposit',1000.00,0),
('DEP-2500-MXN','deposit',2500.00,0),
('DEP-5000-MXN','deposit',5000.00,0);
