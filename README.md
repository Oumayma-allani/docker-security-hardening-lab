# Docker Security Assessment & Hardening Lab

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Security](https://img.shields.io/badge/Container_Security-009688?style=for-the-badge)
![DevSecOps](https://img.shields.io/badge/DevSecOps-512BD4?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-In_Progress-orange?style=for-the-badge)

## Overview

This project demonstrates a hands-on security assessment and hardening of a containerized environment using Docker and Docker Compose.

The objective is to identify insecure configurations, evaluate their security impact, implement appropriate mitigations, and validate their effectiveness without compromising application functionality.

The project follows a practical DevSecOps approach based on the Principle of Least Privilege, Defense in Depth, and reproducible infrastructure configurations.

## Project Objectives

- Identify container security misconfigurations.
- Assess runtime privileges and filesystem permissions.
- Apply container hardening best practices.
- Reduce unnecessary access and resource exposure.
- Validate security controls through practical testing.
- Document findings with before-and-after evidence.
- Implement automated security validation.

## Lab Architecture

The environment consists of four containerized services deployed on a dedicated Docker bridge network.

```mermaid
flowchart TD
    U["Security Engineer - WSL Ubuntu"]
    U --> D["Docker Engine"]

    subgraph Lab["Docker Security Lab"]
        subgraph Network["Docker Bridge Network"]
            F["Frontend - Nginx"]
            B["Backend - Python HTTP Server"]
            R["Database - Redis"]
            W["Worker - Alpine Linux"]
        end

        B --> V1[("app-data")]
        R --> V2[("db-data")]
        W --> V3[("worker-data")]
    end

    D --> Lab
```

| Service | Technology | Purpose |
|---|---|---|
| Frontend | Nginx | Web server |
| Backend | Python 3.12 | HTTP application service |
| Database | Redis 7 | Persistent data storage |
| Worker | Alpine Linux | Background process simulation |

Only the frontend is exposed to the host through `127.0.0.1:8095`.

## Technologies & Tools

- Docker Engine
- Docker Compose
- Linux / Ubuntu 24.04
- Windows Subsystem for Linux (WSL 2)
- Nginx
- Python
- Redis
- Alpine Linux
- Bash
- Git & GitHub

## Security Assessment Methodology

Each security assessment follows a structured methodology:

1. Environment discovery and configuration inspection.
2. Identification of potential security weaknesses.
3. Practical verification and evidence collection.
4. Security impact assessment.
5. Implementation of appropriate mitigations.
6. Runtime security and functionality validation.
7. Documentation and version control.

The original configuration is preserved to support comparison with the hardened environment.

## Security Assessment Progress

| ID | Security Assessment | Status |
|---|---|---|
| F-001 | Container User Security | Completed |
| F-002 | Filesystem and Volume Security | Security controls validated |
| F-003 | Linux Capabilities and Seccomp | Completed |
| F-004 | Network Segmentation | In Progress |
| F-005 | CPU and Memory Resource Limits | Planned |
| F-006 | Container Image Vulnerability Assessment | Planned |
| F-007 | Automated Security Validation | Planned |

## Security Findings

### F-001 — Excessive Container User Privileges

The initial assessment identified application processes running with unnecessary root privileges.

Implemented mitigations:

- Configured non-root users for the backend and worker.
- Migrated Nginx to an unprivileged container image.
- Verified that Redis already executes its main process as a dedicated non-root user.

| Container | Before | After |
|---|---|---|
| Frontend | Root master process | Non-root Nginx |
| Backend | Root | Nobody (UID 65534) |
| Worker | Root | Nobody (UID 65534) |
| Database | Redis user | Redis user retained |

[View detailed security finding F-001](reports/F-001-container-user-security.md)

### F-002 — Unnecessary Filesystem Write Access

The assessment identified writable root filesystems and unnecessary writable volume configurations.

Implemented mitigations:

- Enabled read-only root filesystems for all containers.
- Restricted backend and worker volumes to read-only.
- Preserved Redis write access for persistent storage.
- Configured temporary writable storage for Nginx using tmpfs.

| Container | Root Filesystem | Volume Access |
|---|---|---|
| Frontend | Read-only | Temporary writable tmpfs |
| Backend | Read-only | Read-only |
| Database | Read-only | Read-write |
| Worker | Read-only | Read-only |

Practical write tests confirmed that the new filesystem restrictions are effective.

[View detailed security finding F-002](reports/F-002-filesystem-volume-security.md)

### F-003 — Unnecessary Linux Capabilities

The assessment identified unnecessary Linux capabilities
in the bounding sets of all four containers.

Implemented mitigations:

- Removed all Linux capabilities using `cap_drop: ALL`.
- Preserved existing Seccomp system call filtering.
- Configured Redis to start directly as a non-root user.
- Verified application functionality and Redis persistence.

| Security Control | Before | After |
|---|---|---|
| Effective capabilities | 0 | 0 |
| Bounding capabilities | 14 | 0 |
| Seccomp filtering | Enabled | Enabled |
| Redis startup user | Root | Redis |

All four containers successfully passed their respective
security and functionality tests.

[View detailed security finding F-003](reports/F-003-capabilities-seccomp-security.md)

## Repository Structure

```text
docker-security-hardening-lab/
├── lab/
│   └── compose.yaml
├── hardening/
│   └── compose.yaml
├── reports/
│   ├── baseline-containers.txt
│   ├── baseline-network.json
│   ├── baseline-config.yaml
│   ├── F-001-container-user-security.md
│   └── F-002-filesystem-volume-security.md
├── docs/
├── scripts/
├── screenshots/
├── .gitignore
└── README.md
```

The `docs`, `scripts`, and `screenshots` directories are reserved for additional project deliverables.

## Getting Started

### Prerequisites

- Docker Engine or Docker Desktop
- Docker Compose
- Git
- Linux environment or WSL

### Clone the Repository

```bash
git clone https://github.com/Oumayma-allani/docker-security-hardening-lab.git
cd docker-security-hardening-lab
```

### Deploy the Initial Lab

```bash
docker compose -f lab/compose.yaml up -d
```

### Deploy the Hardened Environment

```bash
docker compose -f hardening/compose.yaml up -d
```

Both configurations use the same Compose project name.
Deploying one configuration replaces the corresponding services from the other.

### Verify Running Containers

```bash
docker compose -f hardening/compose.yaml ps
```

### Test Frontend Availability

```bash
curl -I http://127.0.0.1:8095
```

### Compare Security Configurations

```bash
diff -u lab/compose.yaml hardening/compose.yaml
```

### Stop the Lab

```bash
docker compose -f hardening/compose.yaml down
```

## Security Principles

This project applies the following security principles:

- Principle of Least Privilege
- Defense in Depth
- Secure Configuration Management
- Attack Surface Reduction
- Runtime Security
- Evidence-Based Security Assessment
- Infrastructure as Code

## Future Improvements

- Linux capability restrictions and Seccomp analysis.
- Container network segmentation.
- CPU and memory resource restrictions.
- Container image vulnerability scanning with Trivy.
- Automated security validation using GitHub Actions.
- Privileged container and Docker daemon security assessment in an isolated virtual machine.

## Disclaimer

This project is intended exclusively for educational purposes and authorized security testing.

The baseline configuration intentionally contains security weaknesses and must not be deployed in production or exposed to untrusted networks.

## Author

Oumayma Allani

Final-year Cybersecurity Engineering Student at ESPRIT.

Interested in Cybersecurity, DevSecOps, Cloud Security and AI Security.
