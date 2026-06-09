# Taskboard API — Rails 8.1

> Documentación pensada para alguien que viene de **Spring Boot + Gradle**.
> Cada sección incluye el símil con Spring Boot (🚀) y lo nuevo de Rails (💡).

---

## Índice

1. [Raíz del proyecto](#1-raíz-del-proyecto)
2. [`config/` (la configuración, como `src/main/resources/`)](#2-config-la-configuración-como-srcmainresources)
3. [`app/models/` (equivalente a `@Entity` + `@Repository`)](#3-appmodels-equivalente-a-entity--repository)
4. [`app/controllers/` (equivalente a `@RestController`)](#4-appcontrollers-equivalente-a-restcontroller)
5. [`app/serializers/` (equivalente a DTOs + ObjectMapper)](#5-appserializers-equivalente-a-dtos--objectmapper)
6. [`app/services/` (equivalente a `@Service`)](#6-appservices-equivalente-a-service)
7. [`db/` (Base de datos)](#7-db-base-de-datos)
8. [`test/` (Pruebas, equivalente a `src/test/java`)](#8-test-pruebas-equivalente-a-srctestjava)
9. [`app/jobs/` (equivalente a `@Async` / `@Service`)](#9-appjobs-equivalente-a-async--service)
10. [`app/mailers/` (equivalente a JavaMailSender)](#10-appmailers-equivalente-a-javamailsender)
11. [`bin/` (scripts de línea de comandos)](#11-bin-scripts-de-línea-de-comandos)
12. [`.github/` (CI/CD, equivalente a Jenkins/GitLab CI)](#12-github-cicd-equivalente-a-jenkinsgitlab-ci)
13. [Archivos ignorados / autogenerados](#13-archivos-ignorados--autogenerados)
14. [Spring Boot → Rails: mapa mental rápido](#14-spring-boot--rails-mapa-mental-rápido)
15. [Comandos esenciales (en vez de Gradle)](#15-comandos-esenciales-en-vez-de-gradle)
16. [Flujo de petición (Request → Response)](#16-flujo-de-petición-request--response)
17. [Nomenclatura: Rails vs Spring Boot](#17-nomenclatura-rails-vs-spring-boot)

---

## 1. RAÍZ DEL PROYECTO

### 📄 Gemfile

- 🚀 **ES COMO:** `build.gradle` (pero solo dependencias).
- Define las gemas (librerías) que usa el proyecto.

| Gema | Spring Boot equivalente |
|------|------------------------|
| `gem "rails"` | Spring Boot Starter Web |
| `gem "pg"` | `runtimeOnly 'org.postgresql:postgresql'` |
| `gem "bcrypt"` | `BCryptPasswordEncoder` |
| `gem "jwt"` | biblioteca JWT (`jjwt` en Java) |
| `gem "jsonapi-serializer"` | ObjectMapper + DTOs |
| `gem "rack-cors"` | `@CrossOrigin` / CorsFilter |
| `gem "puma"` | servidor web (embedded Tomcat) |
| `gem "bootsnap"` | Spring Boot DevTools |
| `gemas "solid_*"` | Spring Session, Spring Cache, Spring `@Async` con colas en BD |

### 📄 Gemfile.lock

- 🚀 **ES COMO:** `build.gradle.lockfile` (plugin de lock).
- Congela las versiones exactas de cada gema y sus dependencias.
- **NO se edita a mano.** Se actualiza con `bundle install`.

### 📄 Rakefile

- 🚀 **ES COMO:** `gradle.build` + tasks personalizadas.
- Carga las tareas de Rails (`db:migrate`, `routes`, etc.).
- Puedes agregar tareas custom: `namespace :tarea do ... end`.

### 📄 config.ru

- 🚀 **ES COMO:** `web.xml` o `ServletContainerInitializer`.
- Punto de entrada para el servidor web (Rack).
- `run Rails.application` levanta la app.

### 📄 .ruby-version

- 🚀 **ES COMO:** el `java.version` en `build.gradle`.
- Especifica la versión de Ruby (3.3.1).

### 📄 .rubocop.yml

- 🚀 **ES COMO:** `checkstyle.xml` / `spotbugs` / `pmd`.
- Configura el linter RuboCop para mantener el código limpio.

### 📄 Dockerfile

- 🚀 **ES COMO:** el Dockerfile de un microservicio Spring Boot.
- Construye la imagen con Ruby 3.3.1, instala gemas y expone el puerto 3000.
- Usa multi-stage build.

---

## 2. `config/` (la configuración, como `src/main/resources/`)

### 📄 config/application.rb

- 🚀 **ES COMO:** `@SpringBootApplication` + `application.yml`.
- Configura la aplicación: modo API-only, autoload de `lib/`, etc.
- Aquí pones configuraciones globales.

### 📄 config/boot.rb

- 🚀 **ES COMO:** el bloque de configuración inicial.
- Carga Bundler (el gestor de dependencias) y Bootsnap.
- Siempre es el primero en ejecutarse.

### 📄 config/environment.rb

- 🚀 **ES COMO:** `main()` o `Application.main`.
- Archivo que Rails ejecuta para levantar toda la app.

### 📄 config/database.yml

- 🚀 **ES COMO:** `application.yml` con datasources.
- Define la conexión a PostgreSQL por entorno:

| Entorno | Propósito |
|---------|-----------|
| `development` | Tu máquina local |
| `test` | Pruebas unitarias |
| `production` | Servidor real |

- 💡 Rails crea **una base de datos por entorno** automáticamente.

### 📄 config/routes.rb

- 🚀 **ES COMO:** `@RequestMapping` / `@RestController` anotaciones.
- Define **TODAS** las rutas de la API en **UN solo archivo**.
- `namespace :api do namespace :v1 do ... end end` → anida rutas bajo `/api/v1/`
- `resources :projects` → genera 7 rutas CRUD automáticas
- `post "auth/login"` → ruta manual para login
- 💡 En Spring tienes las rutas esparcidas en anotaciones (`@GetMapping`, `@PostMapping`). Aquí están centralizadas.

### 📄 config/puma.rb

- 🚀 **ES COMO:** `server.port` en `application.yml`.
- Configura el servidor web Puma (hilos, puerto, etc.).
- Por defecto corre en puerto **3000**.

### 📄 config/cable.yml

- 💡 Configura **Action Cable** (WebSockets estilo Spring WebSocket).
- En desarrollo usa `:async` (en memoria).
- En producción usa `:solid_cable` (PostgreSQL como backend).

### 📄 config/cache.yml

- 💡 Configura el caché (Solid Cache en producción).
- 🚀 **ES COMO:** `spring.cache.type=redis`.

### 📄 config/queue.yml

- 💡 Configura **Solid Queue** (cola de trabajos en PostgreSQL).
- 🚀 **ES COMO:** `@Async` + `TaskExecutor` configurado con base de datos.

### 📄 config/storage.yml

- 💡 Configura **Active Storage** (subida de archivos).
- Por ahora usa disco local, pero podría ser S3, GCS, etc.
- 🚀 **ES COMO:** `spring.servlet.multipart` o `FileUploadUtils`.

### 📄 config/deploy.yml

- 💡 Configuración de **Kamal** (despliegue a servidor propio).
- Define imagen Docker, servidor, volúmenes, etc.

### 📄 config/recurring.yml

- 💡 Tareas periódicas (similar a `@Scheduled` de Spring).
- Por ahora solo limpia jobs de Solid Queue cada hora.

### 📄 config/credentials.yml.enc + config/master.key

- 🚀 **ES COMO:** Vault / JKS / encrypted properties.
- Almacena secretos encriptados (API keys, etc.).
- `master.key` es la llave para desencriptarlos.
- ⚠️ **NUNCA subas `master.key` a Git.**

### 📄 config/initializers/

- 🚀 **ES COMO:** `@Configuration` + `@Bean` (configuración al arrancar).

| Archivo | Propósito |
|---------|-----------|
| `cors.rb` | Configura CORS (`@CrossOrigin` global) |
| `filter_parameter_logging.rb` | Filtra passwords/logs |
| `inflections.rb` | Pluralizaciones custom |

### 📄 config/environments/

- 🚀 **ES COMO:** `application-dev.yml`, `application-prod.yml`.
- Configuración específica por entorno.

| Archivo | Propósito |
|---------|-----------|
| `development.rb` | Reload automático, logs detallados |
| `production.rb` | Cache, SSL, optimizaciones |
| `test.rb` | Modo pruebas |

### 📄 config/locales/en.yml

- 🚀 **ES COMO:** `messages.properties`.
- Archivos de internacionalización (i18n).

---

## 3. `app/models/` (equivalente a `@Entity` + `@Repository`)

### 📄 app/models/application_record.rb

- 🚀 **ES COMO:** `@MappedSuperclass`.
- Clase base de todos los modelos.
- Solo dice: "esta clase es abstracta y es el modelo principal".

### 📄 app/models/user.rb

- 🚀 **ES COMO:** `@Entity User` + `UserRepository`.
- 💡 En Rails **NO hay repositorios separados**. El modelo es a la vez entidad y repositorio.

| Código Rails | Equivalente Spring |
|-------------|-------------------|
| `has_secure_password` | `BCryptPasswordEncoder` |
| `has_many :projects` | `@OneToMany(mappedBy = "user")` |
| `has_many :assigned_tasks` | `@OneToMany` con foreignKey custom |
| `validates :name, presence: true` | `@NotNull` / `@NotBlank` |
| `validates :email, uniqueness: true` | `@Column(unique = true)` + lógica en servicio |

- 💡 Las validaciones van en el **modelo**, no en el controlador.

### 📄 app/models/project.rb

| Código Rails | Equivalente Spring |
|-------------|-------------------|
| `belongs_to :user` | `@ManyToOne` |
| `has_many :tasks, dependent: :destroy` | `cascade = ALL` |
| `validates :name, presence: true` | `@NotNull` / `@Size(max = 100)` |

### 📄 app/models/task.rb

| Código Rails | Equivalente Spring |
|-------------|-------------------|
| `belongs_to :project` | `@ManyToOne` con `Project` |
| `belongs_to :assigned_user` | `@ManyToOne` con `User` (opcional) |
| `enum :status` | `@Enumerated(ORDINAL)` con valores 0, 1, 2 |
| `validates :title, presence: true` | `@NotNull` + `@Size(max = 150)` |

---

## 4. `app/controllers/` (equivalente a `@RestController`)

### 📄 app/controllers/application_controller.rb

- 🚀 **ES COMO:** `@RestControllerAdvice` o una clase base abstracta que todos los controladores extienden.
- 💡 Aquí se define el filtro `before_action :authenticate_request!` que se ejecuta **ANTES** de cada acción (como un `HandlerInterceptor` o `Filter` que revisa el JWT).
- `@current_user = User.find(...)` → inyecta el usuario autenticado
- `JwtService.decode(token)` → decodifica y valida el JWT

### 📄 app/controllers/api/v1/auth_controller.rb

- 🚀 **ES COMO:** `AuthController` con `@PostMapping("/register")` y `@PostMapping("/login")`.
- `register`: crea usuario, genera JWT, responde con token + datos
- `login`: busca por email, autentica password, devuelve token
- 💡 `skip_before_action :authenticate_request!` → estos endpoints **NO** requieren token (como `@PermitAll` en Spring Security).

### 📄 app/controllers/api/v1/projects_controller.rb

| Método | Ruta | Acción |
|--------|------|--------|
| `index` | `GET /api/v1/projects` | Lista del usuario autenticado |
| `show` | `GET /api/v1/projects/:id` | Muestra un proyecto |
| `create` | `POST /api/v1/projects` | Crea un proyecto |
| `update` | `PATCH /api/v1/projects/:id` | Actualiza un proyecto |
| `destroy` | `DELETE /api/v1/projects/:id` | Elimina un proyecto |

- 💡 `@current_user.projects` → solo ve sus propios proyectos (equivalente a `WHERE user_id = ?` en Spring Data JPA).

### 📄 app/controllers/api/v1/tasks_controller.rb

| Método | Ruta |
|--------|------|
| `index` | `GET /api/v1/projects/:project_id/tasks` |
| `show` | `GET /api/v1/tasks/:id` (shallow: true en routes) |
| `create` | `POST /api/v1/projects/:project_id/tasks` |
| `update` | `PATCH /api/v1/tasks/:id` |
| `destroy` | `DELETE /api/v1/tasks/:id` |

- 💡 Verifica que el proyecto pertenezca al usuario actual con `Task.joins(:project).where(projects: { user_id: ... })`.

### 📄 app/controllers/api/v1/users_controller.rb

- `GET /api/v1/me` → devuelve el perfil del usuario autenticado.

---

## 5. `app/serializers/` (equivalente a DTOs + ObjectMapper)

### 📄 app/serializers/user_serializer.rb

- 💡 Define qué atributos del modelo `User` se exponen en JSON.
- `attributes :id, :name, :email, :created_at`
- 🚀 **ES COMO:** un DTO con `@JsonInclude` o un `@JsonView`.
- ⚠️ **NUNCA expone `password_digest`.**

### 📄 app/serializers/project_serializer.rb

- `attributes` + `attribute :tasks_count` (campo calculado: COUNT de tareas)
- `attribute :owner_name` → trae el nombre del usuario dueño
- 💡 En Spring harías un `@Transient` o un DTO con campo calculado.

### 📄 app/serializers/task_serializer.rb

- `attributes :id, :title, :description, :status, :due_date, :created_at, :project_id`
- `attribute :assigned_to` → nombre de la persona asignada

---

## 6. `app/services/` (equivalente a `@Service`)

### 📄 app/services/jwt_service.rb

- 🚀 **ES COMO:** `JwtUtils` / `TokenProvider` de Spring Security.
- `encode(payload)` → genera token JWT con expiración de 24h
- `decode(token)` → valida y decodifica el token
- 💡 Es una clase Ruby normal (no extiende nada, sin anotaciones). Se llama directamente: `JwtService.encode(...)`.

---

## 7. `db/` (Base de datos)

### 📄 db/migrate/

- 🚀 **ES COMO:** Flyway o Liquibase.
- 💡 Cada archivo es **UNA migración** que Rails ejecuta en orden según el timestamp del nombre.

| Archivo | Propósito |
|---------|-----------|
| `20260609010100_create_users.rb` | Crea tabla `users` |
| `20260609010116_create_projects.rb` | Crea tabla `projects` |
| `20260609010117_create_tasks.rb` | Crea tabla `tasks` |

- 💡 **NO escribes DDL a mano.** Usas métodos Ruby: `create_table`, `add_index`, `add_foreign_key`, etc.

| Comando | Propósito |
|---------|-----------|
| `rails generate migration Nombre` | Crea archivo de migración |
| `rails db:migrate` | Ejecuta pendientes |
| `rails db:rollback` | Deshace la última |

### 📄 db/schema.rb

- 🚀 **ES COMO:** el esquema SQL generado por Hibernate `ddl-auto`.
- 💡 Rails lo genera **AUTOMÁTICAMENTE** después de cada `migrate`.
- Refleja el estado actual de la BD.
- **NO se edita a mano.** Sirve como referencia.

### 📄 db/seeds.rb

- 🚀 **ES COMO:** `data.sql` o un `@PostConstruct` que inserta datos de prueba al arrancar.
- Crea: 2 usuarios (Alice, Bob), 2 proyectos, 5 tareas.
- Se ejecuta con: `rails db:seed`.

---

## 8. `test/` (Pruebas, equivalente a `src/test/java`)

### 📄 test/test_helper.rb

- 🚀 **ES COMO:** `@SpringBootTest` base.
- Configura el entorno de pruebas (MiniTest).
- Por defecto Rails usa **MiniTest** (no RSpec a menos que lo agregues).

### 📄 test/controllers/ y test/models/

- 💡 Directorios vacíos (con `.keep`) listos para escribir tests.
- 🚀 **ES COMO:** los paquetes de test vacíos en Spring.

---

## 9. `app/jobs/` (equivalente a `@Async` / `@Service`)

### 📄 app/jobs/application_job.rb

- 💡 Clase base para jobs en segundo plano.
- 🚀 **ES COMO:** una interfaz base para tareas `@Async`.
- Para crear un job: `rails generate job EnviarEmail`.

---

## 10. `app/mailers/` (equivalente a JavaMailSender)

### 📄 app/mailers/application_mailer.rb

- 💡 Clase base para enviar correos.
- 🚀 **ES COMO:** un `@Service` que usa `JavaMailSender`.

### 📄 app/views/layouts/mailer.html.erb y mailer.text.erb

- 💡 Plantillas HTML y texto plano para los correos.
- 🚀 **ES COMO:** templates Thymeleaf para emails.

---

## 11. `bin/` (scripts de línea de comandos)

### 📄 bin/rails

- 🚀 **ES COMO:** `./gradlew`.
- Script principal para ejecutar comandos Rails:

| Comando | Propósito |
|---------|-----------|
| `bin/rails server` | Levanta el servidor |
| `bin/rails generate` | Genera código |
| `bin/rails console` | Consola interactiva (REPL) |
| `bin/rails test` | Ejecuta pruebas |

### 📄 bin/rake

- 💡 Ejecuta tareas Rake (las de `Rakefile`).
- 🚀 **ES COMO:** `./gradlew taskName`.
- Normalmente se usa a través de `bin/rails`.

### 📄 bin/setup

- 💡 Script para configurar el proyecto desde cero: `bundle install` + `db:create` + `db:migrate` + `db:seed`.
- 🚀 **ES COMO:** un script `setup.sh`.

### 📄 bin/dev

- 💡 Levanta la app con foreman (Procfile.dev) para desarrollo.
- 🚀 **ES COMO:** `gradle bootRun --parallel`.

### 📄 bin/docker-entrypoint

- 💡 Script que se ejecuta al arrancar el contenedor Docker.
- Corre `db:prepare` (crea BD, migra y seed si es necesario).

### 📄 bin/ci, bin/brakeman, bin/bundler-audit, bin/rubocop, ...

- 💡 Scripts para CI / linters / auditorías.

---

## 12. `.github/` (CI/CD, equivalente a Jenkins/GitLab CI)

### 📄 .github/workflows/ci.yml

- 🚀 **ES COMO:** un pipeline de GitHub Actions.
- Corre: Brakeman (seguridad) + bundler-audit (vulnerabilidades) + RuboCop (lint) + tests (`rails test`).

### 📄 .github/dependabot.yml

- 🚀 **ES COMO:** Dependabot de GitHub.
- Actualiza gemas y Actions automáticamente cada semana.

---

## 13. Archivos ignorados / autogenerados

Estos archivos existen pero no se explican porque los genera Rails automáticamente (como los archivos compilados en `/build` o `/target` de Gradle):

| Archivo | Propósito |
|---------|-----------|
| `log/` | Logs (como `build/reports/`) |
| `tmp/` | Archivos temporales (como `build/tmp/`) |
| `storage/` | Archivos subidos localmente |
| `vendor/bundle/` | Gemas instaladas (como `~/.gradle/caches/`) |
| `Gemfile.lock` | Generado por `bundle install` |
| `db/schema.rb` | Generado por `db:migrate` |
| `db/*_schema.rb` | Schemas de Solid* generados automáticamente |
| `.idea/` | Configuración de IDE (IntelliJ) |
| `config/master.key` | Generado por `rails credentials:edit` |

---

## 14. Spring Boot → Rails: mapa mental rápido

| Spring | Rails |
|--------|-------|
| `build.gradle` | `Gemfile` |
| `@SpringBootApplication` | `config/application.rb` |
| `application.yml` | `config/database.yml` + `config/environments/` |
| `@RestController` | `app/controllers/*.rb` |
| `@RequestMapping("/api/v1")` | `config/routes.rb` (`namespace :api :v1`) |
| `@GetMapping` / `@PostMapping` | `routes.rb` (`get`/`post` en cada ruta) |
| `@Entity` | `app/models/*.rb` |
| `@OneToMany` / `@ManyToOne` | `has_many` / `belongs_to` |
| `@NotNull` / `@Email` / `@Size` | `validates :campo, presence: true, ...` |
| `UserRepository` (JPA) | `User.find`, `User.where`, etc. (no hay repos) |
| `@Transactional` | Implícito (Rails envuelve cada request) |
| ObjectMapper (JSON) | `app/serializers/*.rb` (`jsonapi-serializer`) |
| `BCryptPasswordEncoder` | `has_secure_password` + `bcrypt` gem |
| Spring Security Filter | `before_action :authenticate_request!` |
| `JwtUtils` / `jjwt` | `app/services/jwt_service.rb` |
| `@CrossOrigin` | `config/initializers/cors.rb` |
| Flyway / Liquibase | `db/migrate/*.rb` |
| `data.sql` / `@PostConstruct` | `db/seeds.rb` |
| `@Async` + `TaskExecutor` | Solid Queue + `config/queue.yml` |
| `@Scheduled` | `config/recurring.yml` |
| `@SpringBootTest` | `test/test_helper.rb` |
| Tomcat / Undertow | Puma (`config/puma.rb`) |
| `./gradlew bootRun` | `bin/rails server` o `bin/dev` |
| `./gradlew build` | `bundle install` |

---

## 15. Comandos esenciales (en vez de Gradle)

| Gradle | Rails |
|--------|-------|
| `./gradlew build` | `bundle install` |
| `./gradlew bootRun` | `rails server` (puerto 3000) |
| `./gradlew test` | `rails test` |
| `./gradlew clean` | Nada (no hay compilación) |
| `application.yml` | `config/database.yml` |
| Flyway migrate | `rails db:migrate` |
| — (Hibernate genera DDL) | `rails db:schema:dump` |
| — | `rails db:seed` |
| — | `rails console` (REPL interactivo) |

---

## 16. Flujo de petición (Request → Response)

```
1. Petición HTTP → puerto 3000 (Puma)
   🚀 igual que Tomcat recibe en puerto 8080

2. config/routes.rb matchea la URL
   🚀 igual que @RequestMapping resuelve la ruta

3. before_action :authenticate_request! (ApplicationController)
   🚀 igual que un Filter de Spring Security que valida JWT

4. El método del controlador ejecuta la lógica
   🚀 igual que el método del @RestController

5. El controlador usa los modelos (User, Project, Task)
   🚀 igual que usar UserRepository / EntityManager
   💡 Rails no tiene repositorios separados

6. El serializer transforma el modelo a JSON
   🚀 igual que ObjectMapper convierte DTO a JSON

7. Rails responde automáticamente con render json:
   🚀 igual que @ResponseBody + ResponseEntity
```

---

## 17. Nomenclatura: Rails vs Spring Boot

Rails usa **"Convención sobre Configuración"** aún más que Spring:

| Convención | Rails | Spring Boot |
|------------|-------|-------------|
| Archivos | `user_controller.rb` (snake_case) | `UserController.java` (CamelCase) |
| Clases | `UsersController` (CamelCase) | `UserController` (CamelCase) |
| Tablas | `users` (plural) | `user` (normalmente singular) |
| Modelos | `User` (singular) | `User` (singular) |
| Controladores | `ProjectsController` (plural) | `ProjectController` (singular) |

💡 En Spring usas `@Table(name = "users")` si la tabla no coincide con la clase. En Rails la convención es automática: modelo `User` → tabla `users`.

---

## Rutas de la API

| Método | Ruta | Acción |
|--------|------|--------|
| POST | `/api/v1/auth/register` | Registrar usuario |
| POST | `/api/v1/auth/login` | Iniciar sesión (JWT) |
| GET | `/api/v1/projects` | Listar proyectos |
| POST | `/api/v1/projects` | Crear proyecto |
| GET | `/api/v1/projects/:id` | Ver proyecto |
| PATCH | `/api/v1/projects/:id` | Actualizar proyecto |
| DELETE | `/api/v1/projects/:id` | Eliminar proyecto |
| GET | `/api/v1/projects/:project_id/tasks` | Listar tareas de un proyecto |
| POST | `/api/v1/projects/:project_id/tasks` | Crear tarea |
| GET | `/api/v1/tasks/:id` | Ver tarea |
| PATCH | `/api/v1/tasks/:id` | Actualizar tarea |
| DELETE | `/api/v1/tasks/:id` | Eliminar tarea |
| GET | `/api/v1/me` | Perfil del usuario autenticado |
| GET | `/up` | Health check |
