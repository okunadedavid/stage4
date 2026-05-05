# SwiftDeploy

SwiftDeploy is a declarative DevOps CLI tool that provisions, deploys, and manages a containerized application stack using a single `manifest.yaml` file as the source of truth.

Instead of manually configuring infrastructure, SwiftDeploy generates all required configuration files, orchestrates containers, and manages deployment modes (stable/canary) automatically.


##  Features

* Declarative infrastructure via `manifest.yaml`
* Automatic generation of:

  * `docker-compose.yml`
  * `nginx.conf`
* CLI-driven lifecycle management
* Canary ↔ Stable deployment switching
* Built-in health checks
* Chaos testing (latency + error simulation)
* Structured Nginx access logging


##  Project Structure

.
├── manifest.yaml
├── swiftdeploy
├── app/
│   └── main.py
├── templates/
│   ├── docker-compose.yml.j2
│   └── nginx.conf.j2
├── Dockerfile
├── requirements.txt
└── README.md


##  Requirements

* Python 3.10+
* Docker
* Docker Compose (v2)
* Linux/WSL environment (recommended)

---

##  Getting Started

### 1. Clone Repository

git clone https://github.com/okunadedavid/stage4.git
cd swiftdeploy

### 2. Build Application Image

docker build -t swift-deploy-1-node:latest .


### 3. Make CLI Executable

chmod +x swiftdeploy


## Manifest Configuration

All infrastructure is defined in:

manifest.yaml


## CLI Commands

### Validate

Runs pre-flight checks:

./swiftdeploy validate


Checks:

* manifest exists and valid
* required fields present
* Docker image exists
* port availability
* nginx config validity


###  Init

Generates configs from templates:

./swiftdeploy init

Outputs:

* `generated/docker-compose.yml`
* `generated/nginx.conf`


###  Deploy

Deploys the full stack:

./swiftdeploy deploy

* Starts containers
* Waits for health check
* Times out after 60s if unhealthy

 ### Promote (Canary / Stable)

Switch deployment mode:

./swiftdeploy promote canary
./swiftdeploy promote stable


What happens:

* Updates `manifest.yaml`
* Regenerates config
* Restarts service container only
* Confirms mode via `/healthz`

### Chaos Testing (Canary Mode Only)

Simulate failures:

```
curl -X POST http://localhost:8080/chaos \
-H "Content-Type: application/json" \
-d '{"mode":"slow","duration":2}'
```

```
curl -X POST http://localhost:8080/chaos \
-d '{"mode":"error","rate":0.5}'
```

Recover:

```
curl -X POST http://localhost:8080/chaos \
-d '{"mode":"recover"}'
```

---

###  Teardown

Remove everything:

./swiftdeploy teardown --clean

* Stops containers
* Removes network
* Deletes generated files

##  Nginx Configuration

* Reverse proxy on port `8080`
* Adds header: `X-Deployed-By: swiftdeploy`
* Forwards `X-Mode`
* Custom JSON error responses (502/503/504)


## Testing Workflow

./swiftdeploy validate
./swiftdeploy init
./swiftdeploy deploy
./swiftdeploy promote canary
./swiftdeploy promote stable
./swiftdeploy teardown --clean
