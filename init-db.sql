-- Inicjalizacja 3 baz danych dla mikroserwisów
CREATE DATABASE IF NOT EXISTS restaurant_auth;
CREATE DATABASE IF NOT EXISTS restaurant_core;
CREATE DATABASE IF NOT EXISTS restaurant_logs;

-- Nadanie uprawnień
GRANT ALL PRIVILEGES ON restaurant_auth.* TO 'root'@'%';
GRANT ALL PRIVILEGES ON restaurant_core.* TO 'root'@'%';
GRANT ALL PRIVILEGES ON restaurant_logs.* TO 'root'@'%';
FLUSH PRIVILEGES;
