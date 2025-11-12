# POS System Architecture

## Overview
A comprehensive Point-of-Sale system with offline-first architecture, Supabase sync, and role-based access (Manager & Cashier).

## Design Approach
**Sophisticated Monochrome** - Perfect for a professional POS system
- Light Mode: Pure white backgrounds with soft blue-grey cards
- Dark Mode: Deep charcoal with blue-grey elevations
- Accent: Teal/emerald for actions, red for alerts
- Completely flat design with no shadows

## Core Features

### 1. Authentication & Roles
- Login screen with role selection (Manager/Cashier)
- Local authentication with Supabase sync
- Role-based navigation and permissions

### 2. Cashier Features (POS Interface)
- Product search and selection
- Shopping cart management
- Checkout and payment processing
- Receipt generation
- Transaction history view
- Offline transaction queue

### 3. Manager Features
- Full CRUD operations on items/products
- Reports dashboard:
  - Profit & Loss report
  - Stock movement tracking
  - Stock levels monitoring
  - Sales analytics
- Quick stock adjustments
- User management

### 4. Offline-First Architecture
- Local SQLite database for all operations
- Background sync with Supabase when online
- Conflict resolution using timestamps
- Sync status indicators
- Queue management for pending operations

## Data Models

### User Model
- id, email, name, role (manager/cashier)
- created_at, updated_at, last_synced_at

### Product Model
- id, name, sku, barcode
- description, category
- cost_price, selling_price
- current_stock, min_stock_level
- image_url
- created_at, updated_at, last_synced_at

### Transaction Model
- id, transaction_number
- cashier_id, cashier_name
- items (JSON), subtotal, tax, discount, total
- payment_method, status
- created_at, updated_at, last_synced_at

### StockMovement Model
- id, product_id, product_name
- movement_type (sale/adjustment/restock)
- quantity, previous_stock, new_stock
- reason, user_id, user_name
- created_at, last_synced_at

### SyncLog Model
- id, entity_type, entity_id
- operation (create/update/delete)
- sync_status, attempt_count
- error_message
- created_at, synced_at

## Services Architecture

### Local Database Service
- SQLite implementation with sqflite
- CRUD operations for all models
- Transaction support
- Query builders

### Sync Service
- Background sync scheduler
- Conflict resolution (last-write-wins with timestamp)
- Retry mechanism with exponential backoff
- Sync status tracking

### Auth Service
- Local authentication
- Session management
- Role-based access control

### Product Service
- Product CRUD operations
- Stock level management
- Category management
- Search and filtering

### Transaction Service
- Cart management
- Checkout processing
- Payment recording
- Receipt generation

### Report Service
- Profit/Loss calculations
- Stock movement tracking
- Sales analytics
- Date range filtering

## UI Structure

### Shared Screens
1. **Login Screen** - Role-based login
2. **Splash Screen** - App initialization

### Cashier Screens
3. **POS Screen** - Main interface with product grid, cart, and checkout
4. **Transaction History** - View past transactions
5. **Settings** - Basic preferences

### Manager Screens
6. **Dashboard** - Overview with quick stats
7. **Products Management** - List, add, edit, delete products
8. **Reports Screen** - Tabbed interface for all reports
9. **Stock Adjustment** - Quick stock updates
10. **Users Management** - Manage cashiers and admins
11. **Sync Status** - View sync operations and resolve conflicts

## Color Palette
- Background: #FFFFFF (light), #0F1419 (dark)
- Surface: #F8FAFC (light), #1A1F26 (dark)
- Border: #E8EDF2 (light), #2A3340 (dark)
- Primary Accent: Teal (#0D9488)
- Success: Emerald (#10B981)
- Warning: Amber (#F59E0B)
- Error: Red (#EF4444)
- Text Primary: #0F172A (light), #F1F5F9 (dark)
- Text Secondary: #64748B (light), #94A3B8 (dark)

## Implementation Steps

1. **Setup & Dependencies**
   - Add required packages (sqflite, path_provider, supabase_flutter, intl, uuid)
   - Configure theme with monochrome palette
   - Setup directory structure

2. **Data Layer**
   - Create all data models with toJson/fromJson
   - Implement local database service
   - Create service classes for each domain

3. **Authentication**
   - Build login screen
   - Implement auth service with role management
   - Add session persistence

4. **Cashier UI**
   - Build POS screen with product grid and cart
   - Implement checkout flow
   - Add transaction history view

5. **Manager UI**
   - Create dashboard with stats cards
   - Build product management screens
   - Implement all report views
   - Add stock adjustment interface

6. **Offline-First & Sync**
   - Implement sync service with conflict resolution
   - Add sync status indicators
   - Create background sync scheduler
   - Build sync management UI

7. **Testing & Polish**
   - Add sample data
   - Test offline scenarios
   - Test sync with conflicts
   - Compile and fix errors

## Sync Strategy
- **Timestamp-based conflict resolution**: Compare last_synced_at and updated_at
- **Local-first**: All operations write to local DB first
- **Background sync**: Automatic sync when online
- **Manual sync**: Pull-to-refresh on key screens
- **Conflict handling**: Server wins on conflict (can be changed to last-write-wins)
