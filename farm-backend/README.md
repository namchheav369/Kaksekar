# Kaksekar API

The source under `src/main/java/com/agrilink` is organized by feature. Start in the feature folder, then follow the role of the class.

| Package | Contents |
| --- | --- |
| `<feature>.api` | REST controllers and request and response records |
| `<feature>.service` | Use cases, transaction boundaries, authorization checks and workflow coordination |
| `<feature>.domain` | JPA entities, state transitions and enums |
| `<feature>.repository` | Spring Data repositories and queries |
| `payment.provider` | TEST payment provider contract and simulator |
| `config`, `security`, `storage`, `common.error` | Shared configuration, authentication, file storage and API error handling |

Features include authentication and accounts, catalog, products, orders and delivery, payments, profiles, issue reports, dashboards, and administration. Small features use only the packages they need.

`src/main/resources` holds the Spring profiles in `application.yml`, the `application.properties.example` template and the ignored local `application.properties`. Flyway reads versioned migrations from `src/main/resources/db/migration`. `src/test` holds the Spring integration suite and its H2 configuration.

Run the tests from this directory with Java 21 and the Maven Wrapper.

```powershell
.\mvnw.cmd clean test
```

To start the API with the configured Supabase connection, enter the database password and JWT signing secret in the PowerShell session that launches Maven.

```powershell
$env:POSTGRES_PASSWORD = [Net.NetworkCredential]::new('', (Read-Host 'Supabase database password' -AsSecureString)).Password
$env:JWT_SECRET = [Net.NetworkCredential]::new('', (Read-Host 'Kaksekar JWT signing secret' -AsSecureString)).Password
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=supabase"
```

[Database and startup instructions](../docs/DATABASE_SETUP.md)

### Windows Supabase launcher

From farm-backend, run `powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\start-supabase.ps1`. The policy applies only to that process. The launcher checks environment variables, then the ignored Windows SecureString files in the project root, then masked prompts. It does not save entries. Use the existing signing secret to preserve sessions. Append `-CheckOnly` to check inputs without starting Spring or running Flyway.
