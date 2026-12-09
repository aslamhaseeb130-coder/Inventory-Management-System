# Inventory Management System

A C# Windows Forms desktop application for managing inventory records and orders. The application uses SQL Server LocalDB for persistent data and opens with a welcome screen followed by database-backed user authentication.

## Features

- **Dashboard:** Maximized, responsive dashboard with live product, category, customer, and order counts; sales-by-month and product-by-category charts use SQL Server data. The sidebar reports database connection status and provides navigation to the implemented modules.
- **Category management:** View, add, edit, and delete categories.
- **Customer management:** View, add, edit, and delete customer records.
- **Product management:** View, search, add, edit, and delete products; products are associated with categories.
- **Order management:** Search and view order records, and create, update, and delete orders through the order module. Orders reference customers and products; the order module checks and adjusts product stock as applicable.
- **User management:** View, add, edit, and delete user accounts. Passwords are not displayed in the user list and are stored using PBKDF2-SHA256 hashing.
- **Login:** Checks credentials against `tbUser` using a parameterized query and verifies the stored PBKDF2-SHA256 password hash. The dashboard displays whether its database connection is available.
- **Shared interface:** Common WinForms styling, responsive module tables, and PerMonitorV2 DPI-awareness configuration.

> Dashboard connection status is shown in the dashboard sidebar. The login screen reports connection or authentication errors when login is attempted; a separate persistent connection-status indicator is not shown on the login screen.

## Screenshots

Add application screenshots to `screenshots/` and link them here. No screenshot files are currently included in this repository.

| Screen | Screenshot |
| --- | --- |
| Dashboard | _Add `screenshots/dashboard.png`_ |
| Category management | _Add `screenshots/categories.png`_ |
| Order management | _Add `screenshots/orders.png`_ |
| Login | _Add `screenshots/login.png`_ |

## Technology stack

- C# Windows Forms
- .NET Framework 4.7.2
- SQL Server LocalDB (`(localdb)\MSSQLLocalDB`)
- ADO.NET (`System.Data.SqlClient`)
- GDI+ drawing for dashboard charts and generated UI branding
- PBKDF2-SHA256 password hashing

## Database setup

The database creation script is [`inventorymanagementsystem/Database/InventoryManagementSystem.sql`](inventorymanagementsystem/Database/InventoryManagementSystem.sql). It defines the tables used by the application:

- `tbCategory`
- `tbCustomer`
- `tbProduct`
- `tborder`
- `tbUser`

The script includes fictional category, customer, product, and order examples. Customer names are generic and phone values are `N/A`. It intentionally does not seed user accounts or passwords.

1. Install SQL Server LocalDB. Install SQL Server Management Studio (SSMS) if you want to run the setup script through its graphical interface.
2. Open `inventorymanagementsystem/Database/InventoryManagementSystem.sql` in SSMS and connect to `(localdb)\MSSQLLocalDB` using Windows authentication.
3. Review the script and execute it to create `InventoryManagementSystem` with its tables and demo data. **The script stops if a database with that name already exists**; it does not drop or overwrite an existing database.
4. Check `inventorymanagementsystem/App.config`. Its connection string targets `(localdb)\MSSQLLocalDB`, database `InventoryManagementSystem`, with integrated security. Adjust the server/instance and database name if your environment differs.
5. Before interactive login, provision an initial `tbUser` account through a trusted setup process using a PBKDF2-SHA256 hash compatible with the application. The SQL demo script deliberately contains no reusable account or password.

The project currently stores the LocalDB connection string in `App.config`. Do not put database usernames, passwords, production server details, or other deployment secrets in a public configuration file; use environment-specific, protected configuration for deployments.

## Build and run

### Visual Studio

1. Install Visual Studio with the **.NET desktop development** workload and the .NET Framework 4.7.2 targeting pack.
2. Open `inventorymanagementsystem.slnx` from the repository root (or open `inventorymanagementsystem/inventorymanagementsystem.csproj`).
3. Restore/build the project if Visual Studio requests it.
4. Ensure LocalDB is installed, the database exists, `App.config` points to it, and an initial user account has been provisioned.
5. Set `inventorymanagementsystem` as the startup project and run it with **F5** or **Ctrl+F5**.

The application launches the welcome screen, then the login screen. After successful authentication, the main dashboard opens.

## Contact

- **Name:** `[Your name or team]`
- **Email:** `[your-email@example.com]`
- **Project/site:** `[Project URL]`
