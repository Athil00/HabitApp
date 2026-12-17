# Habit Tracker – Java CI/CD and GitOps Deployment on Amazon EKS

## Project Overview

Habit Tracker is a Java-based Spring Boot application that provides a REST API and web dashboard for managing daily and weekly habits.

This project demonstrates an automated CI/CD and GitOps deployment workflow using Jenkins, Maven, SonarQube, Docker, Amazon ECR, Helm, Argo CD, and Amazon EKS.

The application is containerized and deployed to Kubernetes using a Helm chart. Jenkins automates the continuous integration process, while Argo CD manages continuous deployment by monitoring the GitHub repository and synchronizing changes to the EKS cluster.

**Note:** The application uses in-memory storage through `ConcurrentHashMap`. No external database is configured. Data is lost when the application process restarts, and separate replicas maintain separate in-memory data.

## Technology Stack

| Category | Technology |
|---|---|
| Programming Language | Java 21 |
| Framework | Spring Boot 3.3.4 |
| Build Tool | Apache Maven |
| Application | REST API and HTML/CSS/JavaScript Dashboard |
| CI/CD | Jenkins |
| Code Quality | SonarQube |
| Containerization | Docker |
| Container Registry | Amazon ECR |
| Orchestration | Amazon EKS |
| Deployment Packaging | Helm |
| GitOps Continuous Deployment | Argo CD |
| Cloud Platform | Amazon Web Services (AWS) |
| Version Control | Git and GitHub |
| Monitoring | Kubernetes Metrics Server and Argo CD |

## Project Architecture

The project uses a GitOps-based CI/CD architecture.

1. Developers push application source code to GitHub.
2. Jenkins checks out the source code.
3. Maven builds the application and runs verification tests.
4. SonarQube performs static code analysis.
5. Jenkins waits for the SonarQube Quality Gate result.
6. Jenkins builds the Docker image.
7. Jenkins pushes the versioned image to Amazon ECR.
8. Jenkins updates the image tag in the Helm deployment configuration in GitHub.
9. Argo CD detects the Git repository change.
10. Argo CD synchronizes the updated Helm configuration with Amazon EKS.
11. Kubernetes performs the application deployment and rolling update.

## CI/CD Workflow

### Continuous Integration – Jenkins

Jenkins automates the following pipeline stages:

- **Checkout:** Retrieves application source code from GitHub.
- **Build and Test:** Executes Maven `clean verify`.
- **SonarQube Analysis:** Performs static code analysis.
- **Quality Gate:** Checks the SonarQube Quality Gate result and stops the pipeline if the gate fails.
- **Docker Build:** Builds the application container image.
- **Amazon ECR Push:** Authenticates using AWS IAM permissions and pushes the versioned image to Amazon ECR.
- **GitOps Update:** Updates the image tag in the Helm `values.yaml` file and pushes the deployment configuration change to GitHub.

Jenkins is responsible for CI and GitOps configuration updates. It does not directly deploy the application to Kubernetes using `kubectl`.

### Code Quality – SonarQube

SonarQube is integrated with Jenkins to analyze the Java application.

The pipeline waits for the Quality Gate result before proceeding with Docker image creation and publishing.

The SonarQube Quality Gate was successfully verified during the pipeline execution.

### Containerization – Docker

The application is packaged as a Docker image using a multi-stage Dockerfile.

Security and container configuration include:

- Java 21 runtime.
- Separate build and runtime stages.
- Minimal Java runtime image.
- Non-root application user.
- Application listening on port 8080.
- `.dockerignore` to exclude unnecessary files from the build context.

### Container Registry – Amazon ECR

Amazon Elastic Container Registry stores the versioned Docker images.

Repository:

`habit-tracker`

Image URI:

`710280692093.dkr.ecr.ap-south-1.amazonaws.com/habit-tracker`

Jenkins authenticates to ECR using the EC2 IAM role rather than hardcoded AWS credentials.

## Continuous Deployment – Argo CD

Argo CD implements GitOps-based continuous deployment.

Configuration:

- **Application:** `habit-tracker`
- **Repository:** `https://github.com/Athil00/HabitApp.git`
- **Branch:** `main`
- **Helm Path:** `helm/habit-tracker`
- **Destination:** Amazon EKS default namespace
- **Synchronization:** Automatic

Argo CD monitors the GitHub repository and automatically synchronizes changes to the Kubernetes cluster.

Application health and synchronization status are monitored through the Argo CD dashboard.

## Kubernetes Deployment – Amazon EKS

The Habit Tracker application is deployed to an Amazon EKS cluster.

### Deployment Configuration

- **Cluster:** `habit-tracker-cluster`
- **Namespace:** `default`
- **Deployment:** `habit-tracker`
- **Replicas:** 2
- **Container Port:** 8080
- **Service Type:** LoadBalancer
- **Service Port:** 80

### Helm Chart

The Helm chart is maintained in:

`helm/habit-tracker/`

It includes:

- `Chart.yaml` – Chart metadata.
- `values.yaml` – Configurable deployment values.
- `templates/deployment.yaml` – Kubernetes Deployment.
- `templates/service.yaml` – Kubernetes Service.
- `templates/configmap.yaml` – Application configuration.

### Kubernetes Features

- Two application replicas.
- Rolling update deployment strategy.
- Liveness and readiness probes.
- CPU and memory requests and limits.
- ConfigMap-based application configuration.
- External application access through an AWS LoadBalancer.

## Application Access

The application is exposed through the AWS LoadBalancer Service.

**Public Application URL:**

http://a9efbe06a7a5347c0bdafaefbedc4043-270913121.ap-south-1.elb.amazonaws.com/

The URL is associated with the current AWS LoadBalancer and is subject to change if the LoadBalancer is recreated.

## Rollback and Recovery

The project demonstrates GitOps-based rollback.

The rollback procedure was performed by reverting the GitHub commit that updated the application image version.

The workflow was:

1. Identify the previous working application image.
2. Revert the GitOps configuration change in GitHub.
3. Push the rollback commit to the repository.
4. Allow Argo CD to detect and synchronize the change.
5. Verify that the Kubernetes Deployment uses the previous image version.
6. Confirm that the application is Healthy and Synced in Argo CD.

The rollback was successfully verified by confirming that Amazon EKS returned to image version `5`.

## Monitoring and Logging

Application and Kubernetes health are monitored using Kubernetes commands and the Argo CD dashboard.

Monitoring activities include:

- Pod readiness and running status.
- Pod restart counts.
- CPU utilization.
- Memory utilization.
- Application container logs.
- Argo CD application health.
- Git synchronization status.

Example commands:

Check Kubernetes pods:

```bash
kubectl get pods -n default
```

Check CPU and memory utilization:

```bash
kubectl top pods -n default
```

View application logs:

```bash
kubectl logs deployment/habit-tracker --tail=30
```

Check deployment status:

```bash
kubectl get deployment habit-tracker
```

Check Argo CD application status:

```bash
kubectl get applications -n argocd
```

## Security Practices

The project follows these security practices:

- Jenkins credentials are used for sensitive authentication.
- AWS IAM roles provide access to Amazon ECR.
- No AWS access keys or GitHub personal access tokens are hardcoded in the application source.
- SonarQube authentication is managed through Jenkins credentials.
- Docker containers run as a non-root user.
- Kubernetes resource requests and limits are configured.

## Repository Structure

```text
HabitApp/
├── src/
│   └── main/
│       ├── java/
│       └── resources/
├── helm/
│   └── habit-tracker/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── deployment.yaml
│           ├── service.yaml
│           └── configmap.yaml
├── .dockerignore
├── Dockerfile
├── Jenkinsfile
├── pom.xml
└── README.md
```

## Running the Application Locally

### Prerequisites

- Java 21 or higher.
- Apache Maven.
- Git.

### Clone the Repository

```bash
git clone https://github.com/Athil00/HabitApp.git
cd HabitApp
```

### Build the Application

```bash
mvn clean package
```

### Run the Application

```bash
java -jar target/habit-tracker.jar
```

Open the application in a browser:

`http://localhost:8080`

## Project Outcome

The project successfully demonstrates:

- Java Spring Boot application development.
- Maven-based build and verification.
- Jenkins continuous integration.
- SonarQube code analysis and Quality Gate integration.
- Docker image creation and Amazon ECR publishing.
- Automated GitOps configuration updates.
- Helm-based Kubernetes deployment.
- Argo CD continuous deployment and synchronization.
- Amazon EKS application hosting.
- Kubernetes rolling updates and GitOps rollback.
- Application logging and resource monitoring.

## GitHub Repository

Source Code:

https://github.com/Athil00/HabitApp.git

