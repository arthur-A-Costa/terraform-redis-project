# Custom Docker network
resource "docker_network" "app_network" {
  name   = var.network_name
  driver = "bridge"
}

# Persistent Redis volume
resource "docker_volume" "redis_data" {
  name = var.redis_volume_name
}

# Download the Redis image
resource "docker_image" "redis" {
  name         = var.redis_image
  keep_locally = true
}

# Retrieve the locally built Flask image
data "docker_image" "app" {
  name = var.app_image
}

# Redis container
resource "docker_container" "redis" {
  name  = "redis"
  image = docker_image.redis.image_id

  restart = "unless-stopped"

  command = [
    "redis-server",
    "--appendonly", "yes",
    "--appendfsync", "always",
    "--dir", "/data"
  ]

  networks_advanced {
    name = docker_network.app_network.name
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }

  healthcheck {
    test     = ["CMD", "redis-cli", "ping"]
    interval = "5s"
    timeout  = "3s"
    retries  = 5
  }

  wait         = true
  wait_timeout = 60
}

# Flask application container
resource "docker_container" "app" {
  name  = "app"
  image = data.docker_image.app.id

  restart = "unless-stopped"

  env = [
    "REDIS_HOST=redis",
    "REDIS_PORT=6379"
  ]

  ports {
    internal = 5000
    external = var.app_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  healthcheck {
    test = [
      "CMD",
      "python",
      "-c",
      "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=3)"
    ]

    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }

  wait         = true
  wait_timeout = 90

  depends_on = [
    docker_container.redis
  ]
}