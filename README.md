# Deploying a Simple Web Server in a Container and Scaling it with Kubernetes

## 2. Archietecture And Overview

Modern applications require portability, scalability, and resilience. Traditional single-server deployments struggle to meet these demands due to manual scaling, single points of failure, and operational overhead.
To address these challenges, this project proposes a containerized architecture for a FastAPI application:
- Application Layer: A Python FastAPI backend providing REST APIs.
- Containerization Layer: The application is packaged into a Docker image, ensuring consistency across  environments.
- Orchestration Layer: Kubernetes manages container deployment, scaling, and networking.
- Networking Layer: A Kubernetes LoadBalancer service distributes incoming traffic across multiple replicas of the application.

---

## 3. Deploying a FastAPI App with Docker and Kubernetes

Code for this assignment is available at this [github repo](https://github.com/VedantPatil1/im-assignment.git)

### **Task 1 – Build the Backend (FastAPI)**

* Created a simple **FastAPI app** (`main.py`) with an application factory pattern.
* Used `pydantic-settings` for environment configuration.
* Added structured logging with `setup_logger()`.
* Used `APIRouter` to organize routes.

---

### **Task 2 – Dockerize the Application**

* Wrote a `Dockerfile` using **python:3.13-alpine** as base image.
* Installed dependencies directly during build (production/dev separated).
* Created dedicated app user and virtualenv.
* Added healthcheck and startup command.
* Built the image:

  ```bash
  docker build -t img-2024mt03034 .
  ```

---

### **Task 3 – Run the Container Locally**

* Ran container with port mapping:

  ```bash
  docker run -d --name cnr-2024mt03034 -p 8000:8000 img-2024mt03034
  ```
* Verified using logs, Swagger UI, and direct browser/API calls.

---

### **Task 4 – Deploy to Kubernetes (Minikube)**

1. Started Minikube:

   ```bash
   minikube start --driver=docker --cpus=4 --memory=4096
   ```
2. Rebuilt image inside Minikube’s Docker daemon:

   ```bash
   eval $(minikube docker-env)
   docker build -t img-2024mt03034 .
   ```
3. Applied configs:

   ```bash
   kubectl apply -f config-2024mt03034.yaml
   kubectl apply -f deployment.yaml
   ```
4. Verified with:

   ```bash
   kubectl get deployments
   kubectl get pods
   ```

---

### **Task 5 – Expose with Load Balancer**

* Created Service:

  ```bash
  kubectl apply -f service.yaml
  ```
* Got external service URL:

  ```bash
  minikube service fastapi-service-2024mt03034 --url
  ```
* Sent multiple requests using `curl` to confirm load balancing across Pods.
* Checked logs of different Pods to verify traffic distribution.

---

## 3. Challenges Without Orchestration

Deploying applications with raw Docker containers introduces multiple challenges when moving to production:

* **Single Point of Failure:** If the container crashes, the application becomes unavailable.
* **Manual Scaling:** Running multiple instances requires manually starting and networking containers.
* **Networking Complexity:** Distributing traffic across multiple containers is not straightforward.
* **Lack of Monitoring and Healing:** Containers do not automatically restart or reschedule on failure.
* **No Rolling Updates:** Updating a container requires downtime or manual coordination.

These limitations make plain Docker unsuitable for production-grade systems.

---

## 4. How Kubernetes Makes It Production-Ready

Kubernetes provides orchestration capabilities that solve these issues. Key features include:

* **Pods:** The smallest deployable unit in Kubernetes that encapsulates containers.
* **Deployments:** Manage multiple replicas of Pods, provide declarative updates, and support rolling upgrades.
* **Services:** Provide stable networking and load balancing across Pods.
* **Ingress:** Exposes services to external users with routing rules.
* **ConfigMaps and Secrets:** Store configuration and sensitive data separately from application code.

By defining the application in Kubernetes manifests (YAML files), scaling, self-healing, and zero-downtime upgrades become achievable.

---

## References

* CNCF Kubernetes Documentation: [https://kubernetes.io](https://kubernetes.io)
* Docker Documentation: [https://docs.docker.com](https://docs.docker.com)
* CNCF End User Case Studies: [https://www.cncf.io/enduser](https://www.cncf.io/enduser)
