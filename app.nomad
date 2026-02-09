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
        image = "amir20/dozzle@sha256:14a70c19c34c366e364b992908d4f387e5d61cf1759d4c914bc4c69c2fa151a7"
        ports = ["http"]
        volumes = [
          "/var/run/docker.sock:/var/run/docker.sock:ro",
          "/mnt/storage/dozzle:/data"
        ]
      }

      env {
        DOZZLE_AUTH_PROVIDER = "simple"
        DOZZLE_AUTH_TTL = "24h"
      }

      service {
        name = "dozzle"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.dozzle.rule=Host(`logs.lab.sellingtron.com`)",
          "traefik.http.routers.dozzle.entrypoints=websecure",
          "traefik.http.routers.dozzle.tls.certresolver=letsencrypt",
          "traefik.http.routers.dozzle-ext.rule=Host(`logs.sellingtron.com`)",
          "traefik.http.routers.dozzle-ext.entrypoints=websecure",
          "traefik.http.routers.dozzle-ext.tls.certresolver=letsencrypt"
        ]
        check {
          type     = "tcp"
          interval = "10s"
          timeout  = "2s"
          port     = "http"
        }
      }

      resources {
        cpu    = 200
        memory = 512
      }
    }
  }
}
