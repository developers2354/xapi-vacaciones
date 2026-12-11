# xapis-vacaciones

Repositorio de la **Experience API** del módulo de Vacaciones (`xapi-vacaciones`). También es el lugar de la documentación general: arquitectura y cómo se conectan las APIs.

Hasta noviembre de 2026, este repo tenía las cuatro APIs juntas. Ahora cada capa vive en su propio repositorio.

## Arquitectura

```
 Colaborapp (Android / iOS)  ─┐
 Web de administración        ─┴─► xapi-vacaciones (Experience)  ◄── este repo
                                          │
                                          ▼
                                  bapi-vacaciones (Process)
                                    │                 │
                                    ▼                 ▼
                         sapi-oracle (System)   sapi-vacaciones (System)
                                    │                 │
                                    ▼                 ▼
                           Oracle Fusion HCM     PostgreSQL (GCP)
                           (REST + BI Publisher)  + Firebase + SMTP
```

Regla de capas: cada API solo llama a la capa inmediata de abajo. Nadie llama a HCM ni a la base de datos excepto su System API.

## Repositorios

| Capa | API | Repositorio | Contiene además |
|---|---|---|---|
| Experience | `xapi-vacaciones` | `xapis-vacaciones` (este) | Documentación general |
| Process | `bapi-vacaciones` | `Administrator-BAPI-Vacaciones-Process` | — |
| System | `sapi-oracle` | `Administrator- SAPI-Oracle-System` | Reportes BIP (`sql/oracle-bip/`) |
| System | `sapi-vacaciones` | `Administrator-SAPI-Vacaciones-System` | Tablas de PostgreSQL (`sql/`) |

Cada repositorio tiene su propio README con sus recursos, su configuración y cómo compilarlo.

## xapi-vacaciones

| Dato | Valor |
|---|---|
| Carpeta | `xapi-vacaciones-v2/` |
| Artefacto | `xapi-vacaciones-app` (mule-application, runtime 4.9.x, Java 17) |
| Especificación | `xapi-vacaciones-v2/src/main/resources/api/xapi-vacaciones-oas.json` |
| Base path | `/api/v1/*` |
| Recursos | `/employee`, `/vacations`, `/catalog`, `/notifications`, `/team`, `/workers` |
| Consume | `bapi-vacaciones` (propiedades `bapi.*` en `config/secured/<env>-properties.yaml`) |

### Configuración

- `config/common.yaml`: HTTP.
- `config/<env>-properties.yaml` y `config/secured/<env>-properties.yaml`: valores por ambiente.
- El ambiente se elige con `mule.env`: `local`, `dev`, `qa` o `prod`.
- **Nunca** se versionan `config/secured/local-properties.yaml`, `config/secured/prod-properties.yaml` ni `settings.xml`.

### Propiedades seguras (Runtime Manager)

Las credenciales **no están en el código**. Se configuran en Runtime Manager > aplicación > Settings > Properties y están declaradas en `mule-artifact.json` (`secureProperties`), así que Runtime Manager las oculta. Si falta alguna, la aplicación no arranca.

| Propiedad | Para qué |
|---|---|
| `mule.key` | Llave de Secure Properties (descifra `config/secured/<env>-properties.yaml`) |

También deben existir `mule.env` y `api.id`, como hasta ahora. Para ejecutar en local, en *Run Configurations > Arguments* agrega `-M-Dmule.env=local -M-Dmule.key=<valor>`.

### Anypoint Studio y Java

- **Java 17**: el runtime 4.9 corre con Java 17. Las clases propias se compilan con `release 17`, y ninguna librería del artefacto requiere una versión mayor (verificado en el bytecode).
- **Runtime 4.9.0 EE**: `app.runtime` y `minMuleVersion` quedan en 4.9.0, que es el runtime que trae Anypoint Studio 7.21. En CloudHub la aplicación corre en el runtime que tenga configurado en Runtime Manager.
- **Conectores compatibles con 4.9.0**: `mule-http-connector` 1.11.3 y `mule-sockets-connector` 1.2.7. Las versiones 1.12.x de http y 1.2.9 de sockets declaran soporte para Java 25 (`JavaVersion.JAVA_25`), y el runtime 4.9.0 no despliega la aplicación con ellas (`EnumConstantNotPresentException`). Sube estos conectores solo cuando Studio y CloudHub tengan un runtime que conozca Java 25.

#### Importar en Studio

1. *File > Import > Anypoint Studio > Anypoint Studio project from File System* y selecciona la carpeta del proyecto. `.project` y `.classpath` ya vienen versionados.
2. Server Runtime: **Mule Server 4.9.0 EE**. JRE: **JavaSE-17**, el JDK que trae Studio.
3. En *Run Configurations > Arguments* agrega las propiedades de la sección anterior (`-M-Dmule.env=local -M-Dmule.key=...`).

### Compilar

1. Copia `settings.xml.template` a `~/.m2/settings.xml` y completa tus credenciales de Anypoint.
2. Ejecuta `mvn clean package -DskipTests` dentro de `xapi-vacaciones-v2/`.

## Ramas

`task/*` → `feature/*` → `team/team-tyd` → `develop` → `QA` → `release/*` → `master`, siempre por Pull Request.

## Respaldo de la separación

La rama `task/task-respaldo-monorepo` conserva el repo como estaba antes de separarlo (commit `7cf0673`): las cuatro APIs, `sql/` y todo su historial. Se elimina cuando las tres APIs separadas estén desplegadas y verificadas desde sus propios repos.
