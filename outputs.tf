output "application_url" {
  description = "URL used to access the Flask application"
  value       = "http://127.0.0.1:${var.app_port}"
}

output "health_url" {
  description = "Application health check endpoint"
  value       = "http://127.0.0.1:${var.app_port}/health"
}

output "network_name" {
  description = "Custom Docker network name"
  value       = docker_network.app_network.name
}

output "redis_volume" {
  description = "Persistent Redis volume name"
  value       = docker_volume.redis_data.name
}

output "redis_container_id" {
  description = "ID of the Redis container"
  value       = docker_container.redis.id
}

output "app_container_id" {
  description = "ID of the Flask container"
  value       = docker_container.app.id
}