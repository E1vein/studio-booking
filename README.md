# 🎙️ Studio Booking

A studio session booking platform built with **Laravel 12**. Clients browse studios, pick an available time slot, and pay online. Admins manage studios, operating hours, photos, and bookings from a calendar-based dashboard.

The project uses Docker and Visual Studio Code Dev Containers to provide a consistent development environment, making it easier for developers to get started without manually installing PHP, Composer, Node.js, or PostgreSQL on their host machine.

## 🚀 Running with Docker & Dev Container (Recommended)

This project provides a preconfigured development environment using Docker Compose and VS Code Dev Containers.

With this setup, all required services and dependencies are managed inside Docker containers.

### Requirements

Before getting started, make sure you have:

- [Git](https://git-scm.com/)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) or Docker Engine
- [Visual Studio Code](https://code.visualstudio.com/)
- [Dev Containers Extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

**Note:** Docker must be running before opening the Dev Container.

You do not need to install PHP, Composer, Node.js, or PostgreSQL manually on your host machine when using this method.

### Installation

**1. Clone the repository**

Open your terminal and run:

```bash
git clone https://github.com/E1vein/studio-booking.git
cd studio-booking
```

**2. Open the project in VS Code**

```bash
code .
```

Alternatively, open the cloned project folder directly in Visual Studio Code.

**3. Reopen in Container**

Once the project is open:

1. Press `Ctrl + Shift + P`.
2. Search for `Dev Containers: Reopen in Container`.
3. Select the command.
4. Wait for Docker to build the image and create the containers.

**4. Automatic Environment Setup**

The project automatically creates the `.env` file from `.env.example` if it does not already exist.

The initialization process is handled by `initializeCommand` in `devcontainer.json`, which runs `init.sh` on the host before Docker Compose starts.

No manual `cp .env.example .env` command is required.

**5. Wait for Initialization**

The container startup process automatically handles:

- Building the Docker image.
- Installing PHP dependencies through Composer.
- Building frontend assets using Vite.
- Starting the Apache web server.
- Starting the PostgreSQL database.
- Generating the Laravel application key if missing.
- Running database migrations.
- Preparing Laravel storage and cache directories.

Once VS Code finishes connecting to the Dev Container, the environment is ready.

### Access the Application

Open your browser and visit:

**http://localhost:8080**

The Laravel application should now be accessible.

If you are using a remote VM through SSH, make sure port `8080` is forwarded to your local machine.

### Database Configuration

The Docker environment uses PostgreSQL 16.

| Configuration | Value |
|---|---|
| Database driver | `pgsql` |
| Database host | `db` |
| Database port | `5432` |
| Database name | `appdb` |
| Username | `admin` |
| Password | `rah asia123` |

The database connection is configured through Docker Compose.

The hostname `db` refers to the PostgreSQL service inside the Docker network, not `localhost`.

### Useful Docker Commands

Run these commands from the project directory on the host.

Check running containers:

```bash
docker compose ps
```

View container logs:

```bash
docker compose logs
```

Stop and remove the project containers:

```bash
docker compose down
```

Start the services again:

```bash
docker compose up -d
```

**Important:** Avoid `docker compose down -v` unless you intentionally want to delete the PostgreSQL volume and its stored data.

### Laravel Artisan Commands

Run these commands inside the Dev Container terminal.

List available Artisan commands:

```bash
php artisan
```

Run migrations:

```bash
php artisan migrate
```

Run seeders manually:

```bash
php artisan db:seed
```

List application routes:

```bash
php artisan route:list
```

Clear application caches:

```bash
php artisan optimize:clear
```

---

## ⚠️ Project Status: Work in Progress

- **Not deployed yet.** There is no live demo; the app currently runs locally only.
- **Not finished.** The core booking, payment, and admin features are implemented, but the project is still being developed and tested.
- **The UI has not been designed yet.** The interface uses default Laravel Breeze / Tailwind styling with functional layouts only. A proper visual design pass is planned.

Expect rough edges, missing polish, and changes to the code and structure.

The project focuses on solving real booking problems: **preventing double bookings**, **handling dynamic time slots**, and **processing payments reliably**.

## Current Status

| Area | Status |
|---|---|
| Authentication (register / login / profile) | ✅ Done (Laravel Breeze) |
| Studio catalog, detail page, photo carousel | ✅ Functional, unstyled beyond defaults |
| Slot picker and conflict-free booking | ✅ Done |
| Client dashboard and booking history | ✅ Functional |
| Admin: studio CRUD, hours, photo upload | ✅ Functional |
| Admin: booking management and calendar | ✅ Functional |
| Midtrans payment (sandbox) | 🧪 Implemented, still being tested |
| Confirmation email with `.ics` attachment | 🧪 Implemented, still being tested |
| Reschedule (24 hours before the session) | 🧪 Implemented, still being tested |
| UI / visual design | 🚧 Not started |
| Automated tests | 🚧 Not started |
| Deployment | 🚧 Not started |

## Features

### Client

- **Studio catalog** with an auto-sliding photo carousel showing each studio's facilities.
- **Interactive slot picker:** choose a date and duration, and unavailable hours are disabled in real time.
- **Online payment** via Midtrans Snap (sandbox mode).
- **Booking history** with status badges (pending / confirmed / cancelled).
- **Reschedule** a booking up to 24 hours before the session (once per booking).
- **Email confirmation** with an `.ics` calendar file attached, plus a download link on the booking page.
- Personal **dashboard** with upcoming sessions and spending stats.

### Admin

- **Dashboard** with today's agenda, bookings awaiting verification, and monthly revenue.
- **Calendar view** (FullCalendar) of all bookings, filterable by studio, with one-click confirm/cancel.
- **Studio management:** CRUD, per-day operating hours, and multi-photo upload with captions.
- **Booking management:** filter by status, studio, or date; confirm or cancel bookings.

## Engineering Highlights

| Problem | Approach |
|---|---|
| Double booking | Overlap check `existing.start < new.end AND existing.end > new.start`, run inside a DB transaction with `lockForUpdate()` so concurrent requests can't both succeed. |
| Slots held by unpaid bookings | `pending` bookings also block the slot; a scheduled command cancels unpaid ones after 30 minutes (matching the Midtrans payment expiry). |
| Price tampering | Duration and total price are always calculated on the backend; the frontend only shows an estimate. |
| Payment reliability | Status is updated through a single idempotent method, fed by both the Midtrans webhook (signature and amount verified) and an on-demand status sync. |
| Late payments | A payment arriving after cancellation re-confirms the booking only if the slot is still free; otherwise it is logged for manual refund. |
| Reschedule rules | Enforced server-side inside the same locked transaction, so double clicks can't bypass the limit. |
| Calendar sync | `.ics` files keep a stable `UID` and an incrementing `SEQUENCE`, so rescheduling updates the existing calendar event instead of duplicating it. |

## Tech Stack

- **Backend:** Laravel 12, PHP 8.2+
- **Auth & UI:** Laravel Breeze (Blade), Tailwind CSS, Alpine.js
- **Calendar:** FullCalendar 6
- **Payments:** Midtrans Snap (sandbox)
- **Email:** Laravel Mail (Markdown mailable with ICS attachment)
- **Database:** MySQL, PostgreSQL, or SQLite supported by Laravel; the provided Docker environment uses PostgreSQL 16.
- **Web Server:** Apache
- **Containerization:** Docker & Docker Compose
- **Development Environment:** Visual Studio Code Dev Containers
- **Frontend Build Tool:** Vite & Node.js

## Running Locally (Without Docker)

If you prefer not to use Docker or Dev Containers, you can run the project directly on your machine.

### Requirements

- PHP 8.2+ and Composer
- Node.js 18+ and npm
- A database (MySQL, PostgreSQL, or SQLite)
- A [Midtrans sandbox](https://dashboard.sandbox.midtrans.com) account

### Installation

Clone the repository:

```bash
git clone https://github.com/E1vein/studio-booking.git
cd studio-booking
```

Install PHP and frontend dependencies:

```bash
composer install
npm install
```

Create the environment file and application key:

```bash
cp .env.example .env
php artisan key:generate
```

Configure your database and the variables below in `.env`, then run:

```bash
php artisan migrate --seed
php artisan storage:link
```

Start the frontend development server and Laravel server in separate terminals:

```bash
npm run dev
```

```bash
php artisan serve
```

Open <http://127.0.0.1:8000>.

To run the scheduler locally (auto-cancels unpaid bookings):

```bash
php artisan schedule:work
```

## Environment Variables

| Variable | Description |
|---|---|
| `APP_TIMEZONE` | Application timezone, e.g. `Asia/Jakarta`. Affects "today" in the dashboard and past-slot checks. |
| `DB_*` | Database connection configuration. |
| `MIDTRANS_SERVER_KEY` | Midtrans sandbox server key (needs Snap write and Core API read permissions). |
| `MIDTRANS_CLIENT_KEY` | Midtrans sandbox client key. |
| `MIDTRANS_IS_PRODUCTION` | Keep `false` for sandbox. |
| `MAIL_*` | SMTP settings (e.g. a [Mailtrap](https://mailtrap.io) sandbox inbox). |

Never commit your `.env` file or any Midtrans/SMTP credentials.

## Demo Accounts (Local Seeder)

Created by `php artisan migrate --seed` for local development only:

| Role | Email | Password |
|---|---|---|
| Client | `user@demo.com` | `password123` |
| Admin | `admin@demo.com` | `password123` |

## Testing Payments (Sandbox)

Use the Midtrans test card:

- Card number: `4811 1111 1111 1114`
- Expiry: any future date
- CVV: `123`
- OTP: `112233`

For other payment methods, use the [Midtrans simulator](https://simulator.sandbox.midtrans.com).

To receive webhooks locally, expose your app with a tunnel (ngrok or cloudflared) and set the **Payment Notification URL** in the Midtrans dashboard to:

```text
https://<your-domain>/midtrans/notification
```

The booking page can also sync the payment status on demand.

## Business Rules

- A booking stays `pending` for **30 minutes**; unpaid bookings are then cancelled and the slot is released.
- Both `pending` and `confirmed` bookings block a time slot.
- Clients can **reschedule once**, at least **24 hours** before the session. Duration and price stay the same.
- Clients can cancel only unpaid bookings. Refunds for paid bookings are handled by an admin.

## Project Structure

```text
app/
├── Http/Controllers/
│   ├── Admin/              # Studio CRUD, photo management, booking management, calendar
│   ├── BookingController   # Client booking flow, reschedule, cancel, .ics download
│   ├── PaymentController   # Snap token, status sync, Midtrans webhook
│   └── DashboardController # Client / admin dashboards
├── Mail/BookingConfirmed   # Confirmation email with .ics attachment
├── Models/                 # User, Studio, Schedule, Booking, StudioPhoto
├── Services/
│   ├── BookingService      # Conflict detection, pricing, reschedule logic
│   └── PaymentService      # Midtrans integration and status handling
└── Support/IcsGenerator    # iCalendar file generation
```

## Roadmap

- [ ] UI / visual design pass (currently default Breeze + Tailwind styling)
- [ ] Deployment (planned: Docker on a container host with a managed PostgreSQL database)
- [ ] Persistent cloud storage for uploaded studio photos
- [ ] Automated feature tests for the booking and payment flows
- [ ] Refund flow for paid bookings
- [ ] Reminder emails before a session

## License

_No license has been chosen yet._

