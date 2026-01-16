# Restaurant CRM - System Mikroserwisowy

System zarządzania restauracją oparty na architekturze mikroserwisowej w .NET 8.

## Spis treści

1. [Opis systemu](#opis-systemu)
2. [Architektura](#architektura)
3. [Wymagania](#wymagania)
4. [Instalacja i uruchomienie](#instalacja-i-uruchomienie)
5. [Adresy URL](#adresy-url)
6. [Konta testowe](#konta-testowe)
7. [Scenariusz demonstracji](#scenariusz-demonstracji)
8. [API Endpoints](#api-endpoints)
9. [Rozwiązywanie problemów](#rozwiązywanie-problemów)

---

## Opis systemu

Restaurant CRM to system składający się z **trzech mikroserwisów** komunikujących się poprzez **API Gateway** oraz **klienta** umożliwiającego testowanie funkcjonalności.

### Mikroserwisy:

1. **Auth Service** (`restaurant-crm-auth`)
   - Rejestracja i logowanie użytkowników
   - Generowanie i weryfikacja JWT
   - Własna baza danych użytkowników (`restaurant_auth`)

2. **Core Service** (`restaurant-crm-core`)
   - Pełny CRUD na rezerwacjach
   - Własna baza danych (`restaurant_core`)

3. **Logs Service** (`restaurant-crm-logs`)
   - Rejestrowanie działań użytkowników/systemu
   - Odczyt logów (dla roli Cook/Admin)
   - Własna baza danych (`restaurant_logs`)

4. **API Gateway** (`restaurant-crm-gateway`)
   - Centralny punkt komunikacji klienta z systemem
   - YARP Reverse Proxy
   - Routing do mikroserwisów

5. **Klient** (`restaurant-crm-client`)
   - Blazor WebAssembly
   - Interfejs użytkownika

---

## Architektura

```
┌─────────────────────────────────────────────────────────────────┐
│                         KLIENT                                   │
│                   (Blazor WebAssembly)                          │
│                    http://localhost:5173                        │
└───────────────────────────┬─────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API GATEWAY                                 │
│                    (YARP Reverse Proxy)                         │
│                    http://localhost:8080                        │
│                                                                  │
│  /auth/*  → Auth Service   (port 8081)                          │
│  /api/*   → Core Service   (port 8082)                          │
│  /logs/*  → Logs Service   (port 8083)                          │
└────────┬──────────────────┬──────────────────┬──────────────────┘
         │                  │                  │
         ▼                  ▼                  ▼
┌────────────────┐  ┌────────────────┐  ┌────────────────┐
│  AUTH SERVICE  │  │  CORE SERVICE  │  │  LOGS SERVICE  │
│   (port 8081)  │  │   (port 8082)  │  │   (port 8083)  │
└───────┬────────┘  └───────┬────────┘  └───────┬────────┘
        │                   │                   │
        ▼                   ▼                   ▼
┌────────────────┐  ┌────────────────┐  ┌────────────────┐
│ restaurant_auth│  │restaurant_core │  │restaurant_logs │
│   (MySQL DB)   │  │   (MySQL DB)   │  │   (MySQL DB)   │
└────────────────┘  └────────────────┘  └────────────────┘
```

---

## Wymagania

### Sprawdzenie wymagań

```bash
# Docker
docker --version
# Wymagane: Docker version 20.x lub nowszy

# Docker Compose
docker compose version
# Wymagane: Docker Compose version 2.x lub nowszy

# Git (opcjonalnie)
git --version
```

### Minimalne wymagania sprzętowe
- RAM: 4 GB
- Dysk: 5 GB wolnego miejsca
- Porty: 3306, 5173, 8080, 8081, 8082, 8083

---

## Instalacja i uruchomienie

### Krok 1: Klonowanie repozytorium (lub kopiowanie plików)

```bash
# Jeśli używasz Git:
git clone <url-repozytorium>
cd restaurant-crm-gateway
```

### Krok 2: Uruchomienie jednym poleceniem

```bash
# Z katalogu restaurant-crm-gateway:
docker compose up -d --build
```

### Krok 3: Sprawdzenie statusu

```bash
# Sprawdź czy wszystkie kontenery działają:
docker compose ps

# Oczekiwany wynik - wszystkie kontenery powinny mieć status "Up":
# NAME                 STATUS
# restaurant-mysql     Up (healthy)
# restaurant-auth      Up (healthy)
# restaurant-core      Up (healthy)
# restaurant-logs      Up (healthy)
# restaurant-gateway   Up (healthy)
# restaurant-client    Up
```

### Krok 4: Sprawdzenie logów (opcjonalnie)

```bash
# Logi wszystkich serwisów:
docker compose logs -f

# Logi konkretnego serwisu:
docker compose logs -f auth-service
docker compose logs -f core-service
docker compose logs -f logs-service
docker compose logs -f gateway
```

### Zatrzymanie systemu

```bash
docker compose down
```

### Zatrzymanie z usunięciem danych

```bash
docker compose down -v
```

---

## Adresy URL

| Komponent | URL | Opis |
|-----------|-----|------|
| **Klient** | http://localhost:5173 | Interfejs użytkownika (Blazor WASM) |
| **API Gateway** | http://localhost:8080 | Centralny punkt API |
| **Auth Service Swagger** | http://localhost:8081/swagger | Dokumentacja API Auth |
| **Core Service Swagger** | http://localhost:8082/swagger | Dokumentacja API CRUD |
| **Logs Service Swagger** | http://localhost:8083/swagger | Dokumentacja API Logs |

---

## Konta testowe

System automatycznie tworzy następujące konta testowe:

| Login | Hasło | Rola | Uprawnienia |
|-------|-------|------|-------------|
| `user` | `user123` | User | CRUD na rezerwacjach |
| `cook` | `cook1234` | Cook | CRUD + podgląd logów |
| `admin` | `admin123` | Admin | Pełne uprawnienia |

---

## Scenariusz demonstracji

### Krok 1: Otwórz aplikację klienta
Przejdź do: http://localhost:5173

### Krok 2: Rejestracja nowego użytkownika
1. Kliknij "Rejestracja" w menu
2. Wypełnij formularz:
   - Nazwa użytkownika: `testuser`
   - Hasło: `testpass123`
   - Powtórz hasło: `testpass123`
3. Kliknij "Zarejestruj się"
4. Zostaniesz automatycznie zalogowany

### Krok 3: Logowanie (alternatywnie)
1. Kliknij "Logowanie" w menu
2. Wpisz dane testowe: `cook` / `cook1234`
3. Kliknij "Zaloguj się"

### Krok 4: Operacje CRUD na rezerwacjach
1. Przejdź do zakładki "Rezerwacje"

**CREATE - Dodawanie rezerwacji:**
- Kliknij "Dodaj nową rezerwację"
- Wypełnij formularz i kliknij "Zapisz"

**READ - Przeglądanie:**
- Lista rezerwacji wyświetla się automatycznie

**UPDATE - Edycja:**
- Kliknij "Edytuj" przy wybranej rezerwacji
- Zmień dane i kliknij "Zapisz"

**DELETE - Usuwanie:**
- Kliknij "Usuń" przy wybranej rezerwacji

### Krok 5: Podgląd logów
1. Zaloguj się jako `cook` lub `admin` (rola User nie ma dostępu)
2. Przejdź do zakładki "Logi"
3. Zobaczysz wszystkie zarejestrowane zdarzenia:
   - Rejestracje użytkowników
   - Logowania
   - Operacje CRUD (create, update, delete)

### Krok 6: O aplikacji
Przejdź do zakładki "O aplikacji" aby zobaczyć diagram architektury i opis technologii.

---

## API Endpoints

### Auth Service (przez Gateway: `/auth/*`)

| Metoda | Endpoint | Opis | Autoryzacja |
|--------|----------|------|-------------|
| POST | `/auth/api/auth/register` | Rejestracja użytkownika | Nie |
| POST | `/auth/api/auth/login` | Logowanie | Nie |
| GET | `/auth/api/auth/validate` | Walidacja tokenu | Tak |

### Core Service (przez Gateway: `/api/*`)

| Metoda | Endpoint | Opis | Autoryzacja |
|--------|----------|------|-------------|
| GET | `/api/reservations` | Lista rezerwacji | Tak |
| GET | `/api/reservations/{id}` | Szczegóły rezerwacji | Tak |
| POST | `/api/reservations` | Nowa rezerwacja | Tak |
| PUT | `/api/reservations/{id}` | Aktualizacja rezerwacji | Tak |
| DELETE | `/api/reservations/{id}` | Usunięcie rezerwacji | Tak |

### Logs Service (przez Gateway: `/logs/*`)

| Metoda | Endpoint | Opis | Autoryzacja |
|--------|----------|------|-------------|
| POST | `/logs/api/logs` | Zapis logu | Nie (wewnętrzny) |
| GET | `/logs/api/logs` | Lista logów | Tak (Cook/Admin) |
| GET | `/logs/api/logs/{id}` | Szczegóły logu | Tak (Cook/Admin) |

---

## Rozwiązywanie problemów

### Problem: Kontenery nie startują

```bash
# Sprawdź logi:
docker compose logs

# Sprawdź czy porty nie są zajęte:
netstat -an | findstr "3306 5173 8080 8081 8082 8083"

# Wyczyść i uruchom od nowa:
docker compose down -v
docker compose up -d --build
```

### Problem: "Connection refused" do bazy danych

Baza danych MySQL potrzebuje czasu na start. Mikroserwisy mają wbudowany mechanizm retry (10 prób co 3 sekundy).

```bash
# Sprawdź czy MySQL jest healthy:
docker compose ps mysql

# Sprawdź logi MySQL:
docker compose logs mysql
```

### Problem: Klient nie łączy się z API

1. Sprawdź czy Gateway działa: http://localhost:8080/health
2. Upewnij się, że klient używa adresu Gateway (nie bezpośrednio mikroserwisów)
3. Sprawdź konsolę przeglądarki (F12) pod kątem błędów CORS

### Problem: Błąd autoryzacji (401 Unauthorized)

1. Sprawdź czy token JWT nie wygasł (ważność: 24h)
2. Wyloguj się i zaloguj ponownie
3. Wyczyść localStorage w przeglądarce

### Problem: Brak dostępu do logów

Dostęp do logów wymaga roli `Cook` lub `Admin`. Użytkownik z rolą `User` nie ma uprawnień.

### Pełne czyszczenie środowiska

```bash
# Zatrzymaj i usuń wszystko:
docker compose down -v --rmi all

# Uruchom od nowa:
docker compose up -d --build
```

---

## Struktura projektu

```
Przetwarzanie rozproszone/
├── restaurant-crm-gateway/     # API Gateway (YARP)
│   ├── docker-compose.yml      # Główny plik orkiestracji
│   ├── init-db.sql            # Inicjalizacja baz danych
│   ├── Dockerfile
│   ├── Program.cs
│   ├── appsettings.json
│   └── README.md              # Ten plik
│
├── restaurant-crm-auth/        # Mikroserwis autoryzacji
│   ├── Controllers/
│   ├── Models/
│   ├── Data/
│   ├── Migrations/
│   └── Dockerfile
│
├── restaurant-crm-core/        # Mikroserwis CRUD
│   ├── Controllers/
│   ├── Models/
│   ├── Data/
│   ├── Migrations/
│   └── Dockerfile
│
├── restaurant-crm-logs/        # Mikroserwis logów
│   ├── Controllers/
│   ├── Models/
│   ├── Data/
│   ├── Migrations/
│   └── Dockerfile
│
└── restaurant-crm-client/      # Klient Blazor WASM
    ├── Pages/
    ├── Services/
    ├── Models/
    ├── wwwroot/
    └── Dockerfile
```

---

## Technologie

- **Backend:** ASP.NET Core 8.0
- **Frontend:** Blazor WebAssembly
- **API Gateway:** YARP Reverse Proxy
- **Bazy danych:** MySQL 8.0
- **ORM:** Entity Framework Core 8.0
- **Autoryzacja:** JWT (JSON Web Tokens)
- **Hashowanie haseł:** BCrypt
- **Konteneryzacja:** Docker + Docker Compose

---

## Autor

Projekt zaliczeniowy - Przetwarzanie rozproszone (WSB)
