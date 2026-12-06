terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "validation" {
  name   = "iac-validation-net"
  driver = "bridge"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.28-alpine"
  keep_locally = false
}

resource "docker_image" "alpine" {
  name         = "alpine:3.22"
  keep_locally = false
}

resource "docker_container" "web" {
  name  = "web"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.validation.name
  }

  mounts {
    type      = "bind"
    source    = abspath("${path.module}/index.html")
    target    = "/usr/share/nginx/html/index.html"
    read_only = true
  }
}

resource "docker_container" "test_client" {
  name    = "test-client"
  image   = docker_image.alpine.image_id
  command = ["tail", "-f", "/dev/null"]

  networks_advanced {
    name = docker_network.validation.name
  }
}
