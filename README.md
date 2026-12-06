# Terraform and Docker: Infrastructure Validation

Option 4 - Automated Infrastructure Validation

This project uses Terraform to deploy an Nginx web server and an Alpine test client on a custom Docker bridge network (`iac-validation-net`). The client sends HTTP requests to `web` using Docker's internal DNS. The web server serves a custom HTML page from a read-only bind mount. No host ports are published because the test runs inside the network.

In a development or CI/CD environment, this type of smoke test can catch a failed service, broken networking, or incorrect application content before a deployment is accepted. The test script returns a nonzero exit code if the request or content check fails.

## Setup and deployment

Install Terraform, Git, and Docker (Docker Desktop with Linux containers on Windows or macOS). Start Docker before running these commands in Git Bash on Windows or a shell on Linux/macOS, from this repository directory. If using Docker Desktop, the project folder must be accessible to Docker.

```sh
terraform version
docker version
docker ps

# Use the current local Docker context (including Windows named pipes).
export DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')"

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Enter `yes` when Terraform asks for approval. Use an environment without existing containers called `web` or `test-client` and without an existing network called `iac-validation-net`.

## Verification

```sh
docker ps
docker network inspect iac-validation-net
docker exec test-client wget -qO- http://web
docker inspect --format '{{json .Mounts}}' web
bash test.sh
echo "Test exit code: $?"
```

The HTTP response should contain `IaC validation: OK`, the mount inspection should show the custom file as a read-only bind mount, and the script should report PASS with exit code 0. If Nginx is still starting, wait briefly and retry.

To demonstrate the test rejects a missing page:

```sh
bash test.sh http://web/missing.html
echo "Negative test exit code: $?"
```

Expected: FAIL and exit code 1. This is an intentional negative test and does not change the infrastructure.

## Confirm and clean up

```sh
terraform plan
```

Expected: `No changes. Your infrastructure matches the configuration.` Save the actual test and plan output or screenshots before destroying the resources.

```sh
terraform destroy
docker ps -a
docker network ls
```

Enter `yes` at the destroy prompt. Verify the two project containers and custom network are gone. The local HTML file remains intact.

Commit the generated `.terraform.lock.hcl` to Git after initialization; state files, provider binaries, plans, and secrets must stay out of Git. Submit the GitHub repository URL and actual verification evidence in Canvas.

Provider documentation: https://registry.terraform.io/providers/kreuzwerker/docker/3.6.0/docs
