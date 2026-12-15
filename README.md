# ScentCraft - Plataforma de Perfumería de Nicho y Recomendación Olfativa

## 1. Descripción del Dominio, Arquitectura Modular y Casos de Uso Principales

### Descripción del Dominio y Problema de Negocio
**ScentCraft** es una Aplicación Nativa de la Nube (*Cloud-Native Application*) orientada a la catalogación avanzada, gestión de comunidades y procesamiento de recomendaciones para la perfumería de autor y de nicho. En este sector, la búsqueda basada únicamente en nombres comerciales o marcas resulta insuficiente, ya que la afinidad entre fragancias depende de la composición química y la estructura de su **pirámide olfativa** (notas de salida, corazón y fondo).

El sistema resuelve la necesidad de calcular coincidencias complejas entre perfiles olfativos, gestionar armarios digitales de fragancias personales y mantener catálogos extensos sin bloquear las operaciones de lectura o cálculo, mediante una arquitectura distribuida, desacoplada y modular basada en microservicios.

---

### Arquitectura de Microservicios Modularizada

Cada microservicio sigue el principio de **separación de responsabilidades** (SoC) mediante un patrón de diseño en capas (`app/models.py`, `app/api/`, `app/services.py`, `app/views/`), garantizando que la lógica de negocio, la persistencia, los endpoints REST y la capa de presentación no estén acoplados.

#### Componentes del Sistema:

1. **`catalog-service` (Puerto 8000):**
   * **Responsabilidad:** Gestión y consulta del catálogo de perfumería de nicho y sus pirámides olfativas.
   * **Estructura Interna:** Routers dedicados a las rutas REST (`/api/v1/perfumes`), esquemas de datos Pydantic para la estructura olfativa y vistas HTML independientes.

2. **`recommendation-service` (Puerto 8001):**
   * **Responsabilidad:** Motor de cómputo e inteligencia de afinidad olfativa.
   * **Estructura Interna:** Capa de servicios (`services.py`) con clientes HTTP asíncronos (`httpx`) para consultar `catalog-service`, algoritmos de similitud ponderada por capas de notas y panel gráfico interactivo.

3. **`user-service` (Puerto 8002):**
   * **Responsabilidad:** Autenticación de usuarios, gestión de sesiones desacoplada y administración del Armario Olfativo ("Scent Wardrobe").
   * **Estructura Interna:** Módulos de API separados para la autenticación (`auth_routes.py`) y la gestión de la colección personal (`wardrobe_routes.py`).

4. **`Redis Cache` (Capa de Caché y Persistencia Cloud):**
   * **Responsabilidad:** Optimización del rendimiento y reducción de latencia en peticiones concurrentes.
   * **Función:** Almacena en memoria las recomendaciones calculadas con alta frecuencia para evitar recomputaciones innecesarias de CPU.

---

### Casos de Uso Principales (CU)

A continuación se detallan los flujos de uso fundamentales del sistema:

- **`CU01: Consulta de Catálogo y Pirámides Olfativas`**
  * **Actor:** Cliente externo / Usuario final.
  * **Descripción:** El usuario consulta la lista global de fragancias o la ficha técnica individual de un perfume, obteniendo el desglose de sus notas de salida, corazón y fondo.
  * **Servicio involucrado:** `catalog-service`.

- **`CU02: Cálculo y Solicitud de Recomendación Olfativa`**
  * **Actor:** Cliente externo / Usuario final.
  * **Descripción:** El usuario selecciona un perfume de referencia para obtener recomendaciones. El servicio analiza la intersección de notas olfativas y devuelve un ranking ordenado por porcentaje de similitud (`similarity_score`) y notas coincidentes.
  * **Servicios involucrados:** `recommendation-service` y `catalog-service`.

- **`CU03: Registro, Login y Autenticación de Usuario`**
  * **Actor:** Cliente externo / Usuario final.
  * **Descripción:** Permite a los usuarios crear una cuenta en la plataforma e iniciar sesión para obtener credenciales/tokens de acceso para gestionar sus datos privados.
  * **Servicio involucrado:** `user-service`.

- **`CU04: Gestión del Armario Olfativo Personal ("Scent Wardrobe")`**
  * **Actor:** Usuario autenticado.
  * **Descripción:** El usuario organiza su colección privada catalogando perfumes como *"Perfume de Firma"*, *"En Colección"* o *"Lista de Deseos"*.
  * **Servicio involucrado:** `user-service`.

- **`CU05: Optimización de Recomendaciones mediante Caché`**
  * **Actor:** Sistema / `recommendation-service`.
  * **Descripción:** Ante una solicitud de recomendación, el motor comprueba primero en Redis si el resultado ya fue calculado previamente, sirviendo la respuesta inmediatamente si existe en caché.
  * **Servicios involucrados:** `recommendation-service` y `Redis Cache`.

---

## 2. Justificación según NIST SP 800-145 (5 Características Clave del Cloud)

1. **Autoservicio bajo demanda (On-demand self-service):** Aprovisionamiento automático de contenedores e infraestructura sin requerir intervención humana directa con el proveedor de la nube.
2. **Acceso amplio a la red (Broad network access):** Exposición de capacidades a través de protocolos estándar HTTP/REST e interfaces JSON accesibles desde cualquier plataforma cliente o interfaz web.
3. **Asignación común de recursos (Resource pooling):** Los microservicios comparten la infraestructura de cómputo y bases de datos asignando recursos dinámicamente según la carga.
4. **Rápida elasticidad (Rapid elasticity):** Escalado independiente del microservicio de recomendaciones (`recommendation-service`) para asimilar picos de demanda durante lanzamientos de fragancias o campañas promocionales.
5. **Servicio medido (Measured service):** Control y monitorización continua del consumo de recursos, latencia de respuestas y tasa de peticiones.

---

## 3. Mapeo de Actores NIST SP 500-292 e Impacto Económico

- **Cloud Consumer:** Clientes externos, interfaces web de presentación (`app/views/web.py`) o herramientas de prueba de API (Swagger UI / Postman).
- **Cloud Provider:** Plataforma de infraestructura en la nube encargada de alojar los contenedores.
- **Cloud Broker:** Capa de orquestación y despliegue de infraestructura que gestiona la provisión del entorno.
- **Cloud Auditor:** Herramientas de telemetría y supervisión del rendimiento y seguridad del sistema.
- **Cloud Carrier:** Proveedores de red y telecomunicaciones que garantizan el transporte seguro del tráfico HTTP/S.
- **Impacto Económico:** La adopción del modelo *Pay-as-you-go* evita el sobredimensionamiento de servidores dedicados tradicionales, optimizando los costes operativos al escalar la infraestructura de forma elástica en función de la demanda real.

---

## 4. Especificación Sintética de la API REST

A continuación se detallan los endpoints principales de la arquitectura de microservicios, definiendo las rutas, verbos HTTP y los payloads JSON esperados para las peticiones y respuestas:

| Verbo HTTP | Ruta / Endpoint | Descripción | Request Payload (Entrada) | Response Payload (Salida) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/api/v1/perfumes` | Obtiene el catálogo completo de perfumes y sus pirámides olfativas | *Ninguno* | `200 OK` — `[{"id": "khamrah-01", "name": "Khamrah", "brand": "Lattafa", "top_notes": ["Canela"], "heart_notes": ["Praliné"], "base_notes": ["Vainilla"]}]` |
| `GET` | `/api/v1/perfumes/{id}` | Consulta el detalle específico de un perfume por su identificador | *Ninguno* | `200 OK` (Objeto JSON del perfume) / `404 Not Found` (`{"detail": "Perfume no encontrado"}`) |
| `POST` | `/api/v1/recommendations` | Solicita el cálculo de recomendaciones olfativas basadas en un perfume | `{"reference_perfume_id": "khamrah-01"}` | `200 OK` — `{"reference_perfume_id": "khamrah-01", "recommendations": [{"perfume_id": "angels-share-03", "name": "Angels' Share", "similarity_score": 0.5}]}` |
| `POST` | `/api/v1/auth/register` | Registra una nueva cuenta de usuario | `{"username": "kaito", "email": "user@test.com", "password": "secret_password"}` | `201 Created` — `{"message": "Usuario 'kaito' registrado correctamente"}` / `400 Bad Request` |
| `POST` | `/api/v1/auth/login` | Autentica a un usuario y genera un token de acceso | `{"username": "kaito", "password": "secret_password"}` | `200 OK` — `{"access_token": "fake-jwt-token-kaito", "token_type": "bearer", "username": "kaito"}` / `401 Unauthorized` |
| `GET` | `/api/v1/users/{username}/wardrobe` | Consulta el armario olfativo personal de un usuario | *Ninguno* | `200 OK` — `{"username": "kaito", "items": [{"perfume_id": "khamrah-01", "perfume_name": "Khamrah", "brand": "Lattafa", "category": "signature"}]}` |
| `POST` | `/api/v1/users/{username}/wardrobe` | Añade o actualiza un perfume en el armario olfativo | `{"perfume_id": "khamrah-01", "perfume_name": "Khamrah", "brand": "Lattafa", "category": "signature"}` | `201 Created` — `{"message": "Perfume 'Khamrah' añadido al armario de kaito"}` |

---

## 5. Diagrama de Arquitectura de Referencia

ScentCraft sigue una arquitectura orientada a **microservicios desacoplados** bajo el principio *Database per Service*. Cada servicio mantiene su propia responsabilidad y capa de datos independiente.

```mermaid
graph TD
    subgraph Client Layer [Capa de Presentación Web]
        UI_Cat[Web UI / View <br/> catalog-service:8000]
        UI_Rec[Web UI / View <br/> recommendation-service:8001]
        UI_Usr[Web UI / View <br/> user-service:8002]
    end

    subgraph Service Layer [Capa de Microservicios - FastAPI]
        CS[catalog-service <br/> Port 8000]
        RS[recommendation-service <br/> Port 8001]
        US[user-service <br/> Port 8002]
    end

    subgraph Persistence Layer [Capa de Persistencia e Infraestructura]
        DB_Cat[(SQLite DB <br/> catalog.db)]
        DB_Usr[(SQLite DB <br/> user.db)]
        RedisCache[(Redis Cache <br/> Port 6379)]
    end

    %% Interacciones de Interfaz Web a API
    UI_Cat -->|Local Route| CS
    UI_Rec -->|Local Route| RS
    UI_Usr -->|Local Route| US

    %% Comunicación Inter-Servicio (HTTP Asíncrono / httpx)
    RS -->|HTTP Async GET /api/v1/perfumes| CS

    %% Acceso a Persistencia
    CS -->|SQLAlchemy ORM| DB_Cat
    US -->|SQLAlchemy ORM| DB_Usr
    RS -.->|Caché de recomendaciones| RedisCache
```
---

## 6.Despliegue con Docker Compose (Hito 2)

El sistema se ejecuta en un entorno multicontenedor completamente orquestado con `docker-compose.yaml`, enlazado mediante una red puente privada (`scentcraft-net`).

### Resumen del Clúster de Microservicios

| Microservicio | Puerto Expuesto | Descripción | Persistencia / Volumen |
| :--- | :--- | :--- | :--- |
| **`catalog-service`** | `8000` | Catálogo central de fragancias y notas olfativas (API + Web UI). | SQLite (`catalog_data:/app/data`) |
| **`recommendation-service`** | `8001` | Motor de cómputo e inteligencia de similitud. | N/A (Consulta interna HTTP) |
| **`user-service`** | `8002` | Gestión de cuentas, autenticación y Armario Olfativo (API + Web UI). | SQLite (`user_data:/app/data`) |

---

### Instrucciones de Ejecución y Gestión

#### 1. Reconstruir e Iniciar el Clúster
Para compilar los `Dockerfile` con usuario no-root (`appuser`) y arrancar todos los servicios en segundo plano:

```powershell
docker compose up --build -d


```
---
## Hito 3: Infraestructura como Código (IaC) en Azure

La infraestructura en la nube de **ScentCraft** se ha definido y gestionado de forma declarativa mediante **Terraform** sobre **Microsoft Azure** (región `spaincentral`), siguiendo una arquitectura modular en el directorio `infra/`:

- **`infra/providers.tf`**: Configura el proveedor `azurerm` (`~> 4.0`) y un **backend remoto** en Azure Blob Storage (`stscentcraftkaito2026/tfstate`) para garantizar la persistencia centralizada y el bloqueo de estado (*state locking*) fuera del control de versiones.
- **`infra/variables.tf`**: Parametriza la región (`spaincentral`), el tamaño de instancia (`Standard_B2ats_v2`, 2 vCPUs / 1 GiB RAM) y las credenciales SSH.
- **`infra/main.tf`**: Provisiona el grupo de recursos (`rg-scentcraft-infra`), red virtual (`10.0.0.0/16`), subred (`10.0.1.0/24`), IP pública estática, grupo de seguridad de red (`nsg-scentcraft` con puertos `22` y `8000` habilitados) y la máquina virtual `vm-scentcraft-api` con **Ubuntu Server 24.04 LTS**.
- **`infra/outputs.tf`**: Expone el grupo de recursos, la dirección IP pública asignada y el comando de conexión SSH.

### Validación y Patrón Reconciliador (*Drift Detection*)

1. **Despliegue y acceso:** Se verificó el provisionamiento de los 8 recursos mediante `terraform apply` y la conectividad por clave pública SSH contra `vm-scentcraft-api`.
2. **Detección y corrección de deriva:** Se introdujo una regla externa no autorizada (`ReglaManualNoAutorizada`, puerto `8080`) directamente mediante Azure CLI. Al ejecutar `terraform plan` y `terraform apply`, Terraform detectó la desviación respecto al estado deseado y eliminó automáticamente la regla externa, restaurando la integridad declarativa del firewall.
3. **Limpieza de recursos:** Finalizadas las pruebas, se ejecutó `terraform destroy` para liberar todos los recursos de cómputo y red.


#### Evidencias de Despliegue y Reconciliación
- **Despliegue y acceso SSH a la VM:**
  ![Conexión SSH](docs/img/SSH_Captura.png)
- **Detección y corrección de deriva (*Drift Detection*):**
  ![Drift Detection](docs/img/Drift1.png)
  ![Drift Detection](docs/img/Drift2.png)
  ![Drift Detection](docs/img/Drift3.png)
  ![Drift Detection](docs/img/Drift4.png)
- **Recursos provisionados en Azure (`spaincentral`):**
  ![Recursos Azure](docs/img/Recursos.png)
  ![Recursos Azure](docs/img/Recursos2.png)
  - **Destrucción limpia de la infraestructura (`terraform destroy`):**
  ![Destrucción de recursos](docs/img/Destroy.png)


## Hito 4: Despliegue Continuo (CD), Auditoría de Deriva y Seguridad

### 1. Infraestructura como Código (IaC) y Arquitectura Cloud
La infraestructura en **Microsoft Azure** (región `spaincentral`) se define de forma declarativa mediante **Terraform** (`infra/main.tf`), permitiendo provisionar y destruir el entorno completo de manera reproducible:

- **Topología de Red y Cómputo:** Despliegue de un grupo de recursos dedicado (`rg-scentcraft-infra`), red virtual (`10.0.0.0/16`), subred (`10.0.1.0/24`), dirección IP pública estática (`Standard`) y máquina virtual Ubuntu 24.04 LTS (`Standard_B2ats_v2`) provisionada automáticamente mediante `cloud-init.yaml` (instalación desatendida de Docker Engine y Docker Compose).
- **Estado Remoto y Bloqueo (*Remote State & Locking*):** El fichero `scentcraft-backend.tfstate` se almacena de forma centralizada en un contenedor de **Azure Blob Storage** (`rg-scentcraft-tfstate`), garantizando sincronización y bloqueo de concurrencia entre el entorno local y los runners de GitHub Actions.
- **Adaptación Multi-Servicio en la Nube:** Para permitir que las vistas web integradas (`web_router`) y las APIs de los tres microservicios (`:8000`, `:8001`, `:8002`) interactúen directamente desde el navegador sobre la IP pública de Azure sin depender de `localhost`, se configuró **`CORSMiddleware`** en todos los servicios FastAPI y resolución dinámica de *endpoints* mediante `window.location.hostname`.

### 2. Pipeline de Despliegue Automatizado (CD) y Patrón Reconciliador
El flujo de entrega continua definido en `.github/workflows/cd.yml` se activa automáticamente tras superar el pipeline de CI (`workflow_run`) o bajo demanda (`workflow_dispatch`):

- **Patrón Reconciliador (*Drift Audit*):** Antes de aplicar cualquier actualización sobre los contenedores, el pipeline ejecuta `terraform plan -detailed-exitcode` contra el estado remoto en Azure Storage. Si detecta cambios manuales no declarados en el código (`exit code 2`), el flujo aborta inmediatamente el despliegue para evitar deriva de configuración (*configuration drift*).
- **Actualización Continua (*Rolling Update*):** Superada la auditoría, el runner establece conexión segura vía SSH/SCP con la máquina virtual, transfiere `compose.prod.yaml`, descarga las imágenes verificadas desde **GitHub Container Registry (GHCR)** y actualiza los tres microservicios (`catalog-service`, `recommendation-service` y `user-service`) sin interrupción manual.

### 3. Seguridad, Privacidad (RGPD) y Optimización de Costes (FinOps)
- **Soberanía del Dato (RGPD):** Toda la infraestructura y los datos persistidos se alojan exclusivamente en la región **`spaincentral` (Madrid, España)**, garantizando el cumplimiento del Reglamento General de Protección de Datos dentro del Espacio Económico Europeo.
- **Gestión de Secretos y Autenticación:** Ninguna credencial, clave privada ni identificador de suscripción reside en el repositorio. La autenticación frente a Azure se realiza mediante un *Service Principal* (`ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_SUBSCRIPTION_ID`, `ARM_TENANT_ID`), inyectando además `AZURE_SSH_PRIVATE_KEY` y `GHCR_PAT` a través de **GitHub Encrypted Secrets**.
- **Aislamiento de Red:** El *Network Security Group* (`nsg-scentcraft`) restringe el tráfico entrante exclusivamente al puerto `22` (administración SSH mediante clave asimétrica, con autenticación por contraseña deshabilitada) y al rango `8000-8002` para las APIs REST y vistas web.
- **Estrategia FinOps (Ciclo Bajo Demanda):** Para optimizar el consumo de crédito en Azure, la infraestructura se despliega exclusivamente durante las ventanas de validación y demostración (`terraform apply`) y se desmantela por completo al finalizar (`terraform destroy`), manteniendo las imágenes listas en GHCR para futuros redespliegues en menos de dos minutos.

### 4. Operación y Despliegue en la Nube
Para levantar el entorno completo en Azure y ejecutar la aplicación en producción:

1. **Provisionar infraestructura en Azure:**
   ```bash
   cd infra
   terraform apply -auto-approve
### 5. Evidencias de Ejecución
- **Pipeline de CD y Auditoría de Deriva superada:**
  ![CD Success](docs/img/hito4-cd-success.png)
- **Servicio de Catálogo operativo en Azure (`spaincentral`):**
  ![API Live](docs/img/hito4-api-live.png)
- **Gestión de secretos en GitHub Actions:**
  ![GitHub Secrets](docs/img/5_secretos_github.png)
