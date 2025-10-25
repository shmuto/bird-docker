# BIRD Docker Image

A Docker image for running the BIRD Internet Routing Daemon, published on GitHub Container Registry.

This setup runs the BIRD daemon as a non-root user (`bird`) for enhanced security.

## Usage

The recommended way to use this image is with `docker compose`.

### Using `docker compose`

Create a `compose.yaml` file:

```yaml
services:
  bird:
    # Image from GitHub Container Registry
    # You can replace :latest with a specific version tag, e.g., :2.17.1
    image: ghcr.io/shmuto/bird-docker:latest
    container_name: bird_container
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
    # If you need to map external configuration files:
    # volumes:
    #   - ./bird.conf:/usr/local/etc/bird.conf
```

Then, start the service. Docker will automatically pull the image.

```bash
docker-compose up -d
```

### Using `docker run`

You can also pull and run the image directly with Docker.

```bash
docker run --rm --name bird_container --cap-add=NET_ADMIN ghcr.io/shmuto/bird-docker:latest
```

## Running Administrative Commands

Because the container runs the BIRD process as a non-root user, you must explicitly run administrative commands (like setting up VRFs) as the `root` user.

You can get a root shell in the running container using `docker exec`:

```bash
# Get a root shell in the container
docker exec -u root -it bird_container bash

# Then, run your privileged commands
ip link add vrf-blue type vrf table 100
ip link set dev vrf-blue up
```

## Building from Source

If you need to build the image yourself, you can use the included `Dockerfile`.

You must specify the BIRD version as a build argument.

```bash
docker build --build-arg BIRD_VERSION=2.17.1 -t ghcr.io/shmuto/bird-docker:2.17.1 .
```
