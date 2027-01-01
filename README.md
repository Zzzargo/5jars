# Five Jars Ultra

Money management app inspired by the Jewish method. Split your income across jars, each taking its own percentage, then deposit, withdraw, transfer between jars and keep track of every transaction.

## Tech Stack

- Frontend: Flutter. A cross-platform UI framework in Dart that allows to build beautiful and responsive apps for mobile, web, and desktop from a single codebase
- Backend API: Spring Boot, the Holy Grail. A mature Java framework that simplifies building production-ready applications with a vast ecosystem of libraries.
- Database: PostgreSQL. A powerful open-source relational database known for its reliability and feature set.
- COBOL kernel. This is the star of the show. Money math written in COBOL, compiled with GnuCOBOL into a shared library and called directly from the JVM through Java's Foreign Function & Memory API. I just wanted to prove that it's possible to integrate legacy technologies into modern architectures. Deposits, withdrawals, transfers and income distribution all run on it.

## Project Structure

```text
.
├── backend
│   ├── cobol_land       # COBOL sources, built with CMake
│   └── spring_server    # REST API
├── flutter_frontend
└── infrastructure
    ├── db               # migrations, seeds, optional Docker Compose file
    └── k8s
```

## Setup Options

### Option A: Local, without containers (recommended)

You need JDK 25, CMake, GnuCOBOL (`cobc` and `libcob`), PostgreSQL 18+ and Flutter 3.47+.

#### 1. The Database

Have PostgreSQL running at `localhost:5432` and create the user and database:

```sql
CREATE ROLE fivejars_db_user LOGIN PASSWORD '<your_password>';
CREATE DATABASE five_jars_db OWNER fivejars_db_user;
```

The tables are created by Flyway when the backend starts.

> If you'd rather not install PostgreSQL, there is a Docker Compose file for it. See [infrastructure/db/README.md](./infrastructure/db/README.md).

#### 2. The COBOL Kernel

From the root of the project:

```bash
cmake -S backend/cobol_land -B backend/cobol_land/build
cmake --build backend/cobol_land/build
```

The backend looks in `backend/cobol_land/build` and picks the right file for your OS (`.so` on Linux, `.dylib` on macOS).

#### 3. The Backend API

Create a `.env` file in the root of the project:

```env
SPRING_PROFILES_ACTIVE=dev
DB_URL=jdbc:postgresql://localhost:5432/five_jars_db
POSTGRES_DB=five_jars_db
POSTGRES_USER=fivejars_db_user
POSTGRES_PASSWORD=<your_password>
JWT_SECRET_KEY=<base64_key_of_at_least_32_bytes>
JWT_EXPIRATION=<jwt_expiration_in_ms>
```

`openssl rand -base64 64` generates a suitable JWT key. The `dev` profile also loads the seeds from `infrastructure/db/seeds`: a user with 2 jars, username `test1` and password `fivejars123`.

Spring doesn't read `.env` by itself, so export the variables first. From `backend/spring_server`:

```bash
set -a; source ../../.env; set +a
./gradlew bootRun
```

OR (my preference) use the `EnvFile` plugin by Borys Pierov in IntelliJ Idea

The API listens on `http://localhost:8080`.

> When running from an IDE instead of Gradle, add `--enable-native-access=ALL-UNNAMED` to the VM options. Java needs it to call the COBOL kernel: without it you get a warning now, and a future Java release will block the call.

#### 4. The Frontend

From `flutter_frontend`:

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

Add `-d chrome` for the web version or, for example, `-d macos` for the desktop one. The `dev` profile of the backend accepts web requests from any `localhost` port.

There are also configs for VSCode Flutter extension(`flutter_frontend/config`), that allow to choose between run types. I use those

### Option B: Kubernetes Dev Environment (on hold)

> This setup is not maintained at the moment and won't work as is: its scripts and the backend Dockerfile still use the old `backend/spring_api` path, and the image doesn't include the COBOL kernel.

See [infrastructure/k8s/README.md](./infrastructure/k8s/README.md). It has its own secrets file, [described there](./infrastructure/k8s/README.md#define-secrets).

Do not commit real secrets :)

## Useful Commands

Backend tests, from `backend/spring_server`. They need the COBOL kernel, the environment variables and a running database:

```bash
./gradlew test
```

Frontend static analysis, from `flutter_frontend`:

```bash
flutter analyze
```

The app icons of all platforms are drawn from the logo in the code (`JarLogo`). After changing it,
redraw them from `flutter_frontend`:

```bash
flutter test tool/generate_icons.dart
```

Backend health:

```bash
curl http://localhost:8080/actuator/health
```
