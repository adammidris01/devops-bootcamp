# CI/CD 4 - GHCR, Self-hosted Runner & Auto-deploy

## 1. What is GHCR?
GHCR stands for GitHub Container Registry.

It is a service provided by GitHub to store and distribute
Docker container images.

Example image:

ghcr.io/USERNAME/ship-dashboard:latest

Breakdown:
- ghcr.io: GitHub Container Registry.
- USERNAME: GitHub account or organization.
- ship-dashboard: Image name.
- latest: Image tag.

## 2. Docker Image
A Docker image is a package containing an application
and everything required to run it.

A container is a running instance of a Docker image.

## 3. Build vs Image

Build:
Builds a Docker image using a Dockerfile.

Example:
build: .

Image:
Uses an existing Docker image from a registry.

Example:
image: ghcr.io/USERNAME/ship-dashboard:latest

## 4. What is a Self-hosted Runner?
A self-hosted runner is a machine managed by the user
that executes GitHub Actions jobs.

Unlike GitHub-hosted runners, it runs on your own infrastructure.

Example:
An EC2 instance can be configured as a self-hosted runner.

## 5. What is Auto-deployment?
Auto-deployment automates the process of deploying an application
after code changes are successfully tested.

Typical process:
1. Developer pushes code to GitHub.
2. GitHub Actions runs the workflow.
3. Application is built into a Docker image.
4. Image is pushed to GHCR.
5. Deployment process updates the application on EC2.

## 6. Useful Docker Commands

Build and start containers:

docker compose up

Run containers in the background:

docker compose up -d

List running containers:

docker ps

View container logs:

docker compose logs

Stop containers:

docker compose down

## Key Takeaway
GHCR stores Docker images.
Self-hosted runners execute workflows on your own infrastructure.
Auto-deployment automates application deployment to a server.
