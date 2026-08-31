<<<<<<< HEAD
# Hello World en GCP Cloud Run

Prueba técnica que demuestra contenerización, infraestructura como código y CI/CD. La aplicación expone `GET /` y `GET /health`.

## Arquitectura propuesta

```text
Desarrollador -> GitHub -> GitHub Actions
                         |-> validación y pruebas
                         |-> Docker build
                         |-> Artifact Registry
                         `-> Terraform -> Cloud Run
                                          `-> Service Account dedicada
```

## Servicios de GCP

- **Cloud Run**: ejecución administrada y serverless del contenedor, con escalado hasta cero.
- **Artifact Registry**: almacenamiento privado de imágenes Docker.
- **IAM**: identidad de ejecución dedicada y autenticación del pipeline mediante Workload Identity Federation.
- **Cloud Logging y Cloud Monitoring**: observabilidad nativa del servicio.

## Justificación

Cloud Run evita administrar clústeres o máquinas virtuales para una aplicación HTTP pequeña. Artifact Registry mantiene la imagen cerca del runtime. Terraform deja la configuración declarativa y revisable. GitHub Actions automatiza validación, construcción, publicación y despliegue. Se usa el SHA del commit como etiqueta para trazabilidad y se evita guardar una llave JSON de larga duración.

## Estructura

```text
.
├── app/main.py
├── tests/test_app.py
├── Dockerfile
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
└── .github/workflows/ci-cd.yml
```

## Ejecución local

```bash
docker build -t hello-world:local .
docker run --rm -p 8080:8080 hello-world:local
curl http://localhost:8080/
curl http://localhost:8080/health
```

## Validaciones locales

```bash
python -m unittest discover -s tests -v
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
```

## Preparación de GCP

Definir variables:

```bash
export PROJECT_ID="mi-proyecto-gcp"
export REGION="us-central1"
export REPOSITORY="apps"
export SERVICE="hello-world"
gcloud config set project "$PROJECT_ID"
```

Habilitar APIs y crear el repositorio antes del primer `docker push`:

```bash
gcloud services enable run.googleapis.com artifactregistry.googleapis.com iam.googleapis.com
gcloud artifacts repositories create "$REPOSITORY" \
  --repository-format=docker \
  --location="$REGION" \
  --description="Imágenes Docker de aplicaciones"
gcloud auth configure-docker "${REGION}-docker.pkg.dev"
```

> En el repositorio, Artifact Registry también está definido en Terraform. El comando anterior funciona como bootstrap del primer despliegue. En un entorno real separaría el bootstrap/base de la capa de aplicación y usaría un backend remoto para el estado.

## Despliegue manual

```bash
export IMAGE="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPOSITORY}/${SERVICE}:v1"
docker build -t "$IMAGE" .
docker push "$IMAGE"
terraform -chdir=terraform init
terraform -chdir=terraform plan \
  -var="project_id=${PROJECT_ID}" \
  -var="region=${REGION}" \
  -var="repository_id=${REPOSITORY}" \
  -var="service_name=${SERVICE}" \
  -var="image_tag=v1"
terraform -chdir=terraform apply -auto-approve \
  -var="project_id=${PROJECT_ID}" \
  -var="region=${REGION}" \
  -var="repository_id=${REPOSITORY}" \
  -var="service_name=${SERVICE}" \
  -var="image_tag=v1"
```

## Configuración de GitHub Actions

Crear estas variables y secretos en el repositorio:

- Variable `GCP_PROJECT_ID`.
- Secreto `GCP_WORKLOAD_IDENTITY_PROVIDER`.
- Secreto `GCP_SERVICE_ACCOUNT`.

La identidad del pipeline requiere, como mínimo para esta demostración, permisos para escribir en Artifact Registry, administrar Cloud Run, usar la cuenta de servicio de runtime y ejecutar los cambios de Terraform. En producción aplicaría mínimo privilegio con roles personalizados o permisos separados por etapa.

En `pull_request`, el workflow valida código, Dockerfile y Terraform. En un `push` a `main`, además construye la imagen, la publica y ejecuta Terraform.

## Consideraciones de producción

- Backend remoto de Terraform en Cloud Storage y bloqueo/controles del estado.
- Ambientes separados para desarrollo y producción, con aprobación del environment de producción.
- Acceso autenticado en Cloud Run si el servicio no debe ser público.
- Análisis de vulnerabilidades, política de retención y etiquetas inmutables.
- Alertas sobre errores, latencia y disponibilidad.
- Dependencias fijadas por SHA o una política de actualización controlada para acciones de terceros.

## Limpieza

```bash
terraform -chdir=terraform destroy -auto-approve \
  -var="project_id=${PROJECT_ID}" \
  -var="region=${REGION}" \
  -var="repository_id=${REPOSITORY}" \
  -var="service_name=${SERVICE}" \
  -var="image_tag=v1"
```
=======
# gcp-cloudrun-interview
>>>>>>> a82a3958bf39ac8cdadf464e88f653875b5b9769
