# Students REST API Docker Deployment

## Homework Task

This project contains a REST API from Homework 12.

The task requirements are:

1. Create a `Dockerfile` for the REST API.
2. Use `gunicorn` as the web server.
3. Run the API on `0.0.0.0:8000` inside the container.
4. Build a Docker image from the `Dockerfile`.
5. Run the container with `docker run`.
6. Demonstrate the API functionality with a Postman request.
7. Push the following files to the repository:
   - REST API source code
   - `requirements.txt`
   - `Dockerfile`
   - `.dockerignore`
   - Postman screenshots

## Project Goal

The project is deployed using the following flow:

```text
MacBook + VS Code
        |
        | Ansible over SSH
        v
Vagrant VM on VirtualBox
        |
        | Docker
        v
REST API container
```

Ansible runs on the MacBook.

Docker runs on the VM.

The REST API runs inside a Docker container on the VM.

## Requirements on MacBook

Install the following tools:

- Python 3
- Vagrant
- VirtualBox
- Ansible
- ansible-lint

Python dependencies for local DevOps tooling are stored in:

```text
requirements-dev.txt
```

Install them with:

```bash
python3 -m pip install -r requirements-dev.txt
```

Expected `requirements-dev.txt` content:

```text
ansible
ansible-lint
```

## Start the VM

From the project root:

```bash
cd vm
vagrant up
cd ..
```

The Vagrant VM is the Ansible target machine.

## Check Ansible Inventory

```bash
ansible-inventory --graph
```

Expected inventory group:

```text
app_servers
```

## Check Connection to VM

```bash
ansible app_servers -m ping
```

Expected result:

```text
ping: pong
```

## Run Full Setup and Deployment

Run:

```bash
ansible-playbook ansible/playbooks/site.yaml
```

This command performs the full deployment:

1. Installs Docker on the VM.
2. Adds the SSH user to the `docker` group.
3. Clones or updates the public Git repository on the VM.
4. Builds the Docker image from the `Dockerfile`.
5. Runs the Docker container on the VM.

## Docker Image

The image is built on the VM from the repository directory.

The image name is configured in Ansible variables.

Example:

```text
students-ansible-docker:latest
```

## Docker Container

The application container is started by Ansible.

The container listens on port `8000` internally because the REST API is served by Gunicorn on:

```text
0.0.0.0:8000
```

The host port can be configured in Ansible variables.

Example mapping:

```text
8002:8000
```

This means:

```text
VM port 8002 -> container port 8000
```

## Verify Running Container

```bash
ansible app_servers -m command -a "docker ps"
```

You should see the running application container.

## Test with Postman

Use Postman to send a request to the running API.

Example URL:

```text
http://127.0.0.1:<host_port>/<api_endpoint>
```

Example if the host port is `8002`:

```text
http://127.0.0.1:8002/
```

Use any valid API endpoint from the REST API.

The homework allows demonstrating functionality with one request type of your choice:

- GET
- POST
- PUT

Screenshots of successful Postman requests should be included in the repository.

## Useful Ansible Commands

Check VM IP addresses:

```bash
ansible app_servers -m command -a "ip a"
```

Check Docker containers:

```bash
ansible app_servers -m command -a "docker ps"
```

Check Docker images:

```bash
ansible app_servers -m command -a "docker images"
```

## Recreate the VM from Scratch

To test the project on a clean VM:

```bash
cd vm
vagrant destroy -f
vagrant up
cd ..
```

Then run:

```bash
ansible app_servers -m ping
ansible-playbook ansible/playbooks/site.yaml
```

This should recreate the full working environment.

## Run on Another MacBook

To run this project on another MacBook:

```bash
git clone <repository-url>
cd students-ansible-docker

python3 -m pip install -r requirements-dev.txt

cd vm
vagrant up
cd ..

ansible app_servers -m ping
ansible-playbook ansible/playbooks/site.yaml
```

The Vagrant SSH private key is generated locally after `vagrant up`.

It should not be committed to Git.

## Git Notes

Do not commit generated VM files.

Recommended `.gitignore` entries:

```text
.venv/
vm/.vagrant/
```

The following project files should be committed:

```text
REST API source code
requirements.txt
Dockerfile
.dockerignore
ansible/
ansible.cfg
requirements-dev.txt
README.md
vm/Vagrantfile
Postman screenshots
```

## Summary

This project satisfies the homework requirement by providing:

- REST API Dockerization
- Gunicorn-based container execution
- API binding to `0.0.0.0:8000`
- Docker image build
- Docker container run
- Postman-based API verification
- Ansible automation for VM setup and deployment
