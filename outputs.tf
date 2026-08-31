output "service_url" {
  description = "URL de Cloud Run"
  value       = google_cloud_run_v2_service.app.uri
}

output "image_uri" {
  description = "URI de la imagen desplegada"
  value       = local.image
}
