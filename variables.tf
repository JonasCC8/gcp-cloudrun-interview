variable "project_id" {
  description = "ID del proyecto de GCP"
  type        = string
}

variable "region" {
  description = "Región de despliegue"
  type        = string
  default     = "us-central1"
}

variable "service_name" {
  description = "Nombre del servicio de Cloud Run"
  type        = string
  default     = "hello-world"
}

variable "repository_id" {
  description = "Repositorio Docker de Artifact Registry"
  type        = string
  default     = "apps"
}

variable "image_tag" {
  description = "Etiqueta inmutable, normalmente el SHA del commit"
  type        = string
  default     = "latest"
}

variable "allow_unauthenticated" {
  description = "Permite acceso público para esta demostración"
  type        = bool
  default     = true
}
