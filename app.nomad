job "dozzle" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 1

    network {
      port "http" {
        to = 8080
      }
    }

    task "server" {
      driver = "docker"

      config {
        image = "amir20/dozzle:latest"
        ports = ["http"]
        volumes = [
          "/var/run/docker.sock:/var/run/docker.sock:ro"
        ]
      }

      service {
        name = "dozzle"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.dozzle.rule=Host(`logs.lab.sellingtron.com`)",
          "traefik.http.routers.dozzle.entrypoints=websecure",
          "traefik.http.routers.dozzle.tls.certresolver=letsencrypt"
        ]
      }

      resources {
        cpu    = 200
        memory = 512
      }
    }
  }
}
