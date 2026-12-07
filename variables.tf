variable "app_port" {
  description = "Host port used to access the Flask application"
  type        = number
  default     = 8080
}

variable "network_name" {
  description = "Name of the custom Docker network"
  type        = string
  default     = "app-network"
}

variable "redis_volume_name" {
  description = "Name of the persistent Redis volume"
  type        = string
  default     = "redis_data"
}

variable "redis_image" {
  description = "Docker image used for the Redis database"
  type        = string
  default     = "redis:7.4-alpine"
}

variable "app_image" {
  description = "Docker image used for the Flask application"
  type        = string
  default     = "visit-counter-app:1.0"
}