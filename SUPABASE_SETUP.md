# Supabase Setup Instructions

## Current Status
The app is fully functional with **offline-first local storage** using SQLite. Supabase integration is ready to be configured.

## To Connect Supabase:

1. **Open the Supabase panel in Dreamflow** and click "Connect to Supabase"
2. Follow the setup wizard to connect your Supabase project

## Database Schema Required

Once connected, create these tables in Supabase:

### users
```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL,
  last_synced_at TIMESTAMP
);
```

### products
```sql
CREATE TABLE products (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  sku TEXT NOT NULL UNIQUE,
  barcode TEXT,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  cost_price REAL NOT NULL,
  selling_price REAL NOT NULL,
  current_stock INTEGER NOT NULL,
  min_stock_level INTEGER NOT NULL,
  image_url TEXT,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL,
  last_synced_at TIMESTAMP
);
```

### transactions
```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  transaction_number TEXT NOT NULL UNIQUE,
  cashier_id TEXT NOT NULL,
  cashier_name TEXT NOT NULL,
  items TEXT NOT NULL,
  subtotal REAL NOT NULL,
  tax REAL NOT NULL,
  discount REAL NOT NULL,
  total REAL NOT NULL,
  payment_method TEXT NOT NULL,
  status TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL,
  last_synced_at TIMESTAMP
);
```

### stock_movements
```sql
CREATE TABLE stock_movements (
  id TEXT PRIMARY KEY,
  product_id TEXT NOT NULL,
  product_name TEXT NOT NULL,
  movement_type TEXT NOT NULL,
  quantity INTEGER NOT NULL,
  previous_stock INTEGER NOT NULL,
  new_stock INTEGER NOT NULL,
  reason TEXT NOT NULL,
  user_id TEXT NOT NULL,
  user_name TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL,
  last_synced_at TIMESTAMP
);
```

## Next Steps for Sync Implementation

After Supabase is connected, you'll need to create a `SyncService` that:

1. Checks for internet connectivity
2. Compares `last_synced_at` and `updated_at` timestamps
3. Pushes local changes to Supabase
4. Pulls remote changes to local DB
5. Resolves conflicts using timestamp-based strategy (newer wins)
6. Updates `last_synced_at` after successful sync

The sync service should run:
- On app startup (if online)
- Periodically in the background
- Manually via pull-to-refresh
- After any CRUD operation (when online)
