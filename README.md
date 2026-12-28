# Five Jars Ultra

Money management app inspired by the Jewish method. Split your income across jars, each taking its own percentage, then deposit, withdraw and keep track of every transaction.

## Tech Stack

- Frontend: Flutter. A cross-platform UI framework in Dart that allows to build beautiful and responsive apps for mobile, web, and desktop from a single codebase
- Backend API: Spring Boot, the Holy Grail. A mature Java framework that simplifies building production-ready applications with a vast ecosystem of libraries.
- Database: PostgreSQL. A powerful open-source relational database known for its reliability and feature set.
- COBOL kernel. This is the star of the show. Money math written in COBOL, compiled with GnuCOBOL into a shared library and called directly from the JVM through Java's Foreign Function & Memory API. I just wanted to prove that it's possible to integrate legacy technologies into modern architectures. Deposits already run on it; withdrawals and income distribution are still done in Java.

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

> On macOS the library is built as `.dylib`, while the backend looks for `.so`. A symlink helps:
>
> ```bash
> ln -s libfivejars_cobol_kernel.dylib backend/cobol_land/build/libfivejars_cobol_kernel.so
> ```
>
> If Java can't find a Homebrew-installed `libcob`, also run `export JAVA_TOOL_OPTIONS=-Djava.library.path=/opt/homebrew/lib`.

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

`openssl rand -base64 32` generates a suitable JWT key. The `dev` profile also loads the seeds from `infrastructure/db/seeds`.

Spring doesn't read `.env` by itself, so export the variables first. From `backend/spring_server`:

```bash
set -a; source ../../.env; set +a
./gradlew bootRun
```

The API listens on `http://localhost:8080`.

#### 4. The Frontend

From `flutter_frontend`:

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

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

Backend health:

```bash
curl http://localhost:8080/actuator/health
```
