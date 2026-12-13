# Docker Security Assessment & Hardening Lab

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Security](https://img.shields.io/badge/Container_Security-009688?style=for-the-badge)
![DevSecOps](https://img.shields.io/badge/DevSecOps-512BD4?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)
[![Docker Security Validation](https://github.com/Oumayma-allani/docker-security-hardening-lab/actions/workflows/security-validation.yml/badge.svg)](https://github.com/Oumayma-allani/docker-security-hardening-lab/actions/workflows/security-validation.yml)
## Overview

This project demonstrates a hands-on security assessment and hardening of a containerized environment using Docker and Docker Compose.

The objective is to identify insecure configurations, assess their security impact, implement appropriate mitigations, and validate their effectiveness without compromising application functionality.

The project applies the Principle of Least Privilege, Defense in Depth, network segmentation, and reproducible infrastructure configurations.

## Project Objectives

- Identify container security misconfigurations.
- Assess runtime privileges and filesystem permissions.
- Minimize Linux capabilities.
- Verify Seccomp system call filtering.
- Reduce unnecessary network exposure.
- Implement container resource restrictions.
- Assess container image vulnerabilities.
- Automate security validation.
- Document findings with practical evidence.

## Lab Environment

The lab consists of four containerized services deployed locally using Docker Compose.

| Service | Technology | Purpose |
|---|---|---|
| Frontend | Nginx | Web server |
| Backend | Python 3.12 | HTTP application service |
| Database | Redis 7 | Persistent data storage |
| Worker | Alpine Linux | Background process simulation |

![Lab environment](screenshots/01-lab-environment.png)

## Architecture

### Initial Architecture — Flat Network

All four containers initially shared a single Docker bridge network, allowing unnecessary communication between services.

```mermaid
flowchart TB
    H["Host - localhost:8095"]

    subgraph NET["lab-net"]
        F["Frontend - Nginx"]
        B["Backend - Python"]
        D["Database - Redis"]
        W["Worker - Alpine"]
    end

    H --> F
    F <--> B
    F <--> D
    F <--> W
    B <--> D
    B <--> W
    D <--> W
```

### Hardened Architecture — Segmented Networks

The shared network was replaced with three dedicated bridge networks to reduce unnecessary communication and lateral movement opportunities.

```mermaid
flowchart TB
    H["Host - localhost:8095"]

    subgraph FRONT["front-tier"]
        F["Frontend - Nginx"]
        B1["Backend - Python"]
        F <--> B1
    end

    subgraph DB["db-tier - Internal"]
        B2["Backend - Python"]
        D["Database - Redis"]
        B2 <--> D
    end

    subgraph WORK["worker-tier - Internal"]
        W["Worker - Alpine"]
    end

    H --> F
    B1 -.- B2
    B2 --> V1[("app-data - RO")]
    D --> V2[("db-data - RW")]
    W --> V3[("worker-data - RO")]
```

The two backend nodes represent the same container connected to both networks.

Only the frontend is published to the host through `127.0.0.1:8095`.

The services are standalone demonstration applications. Their communication policy simulates a multi-tier application architecture.

## Technologies & Tools

- Docker Engine
- Docker Compose
- Linux / Ubuntu 24.04
- WSL 2
- Nginx
- Python
- Redis
- Alpine Linux
- Bash
- Netcat
- curl / wget
- capsh
- Git & GitHub
- Trivy
- GitHub Actions

## Security Assessment Methodology

Each assessment follows a structured methodology:

1. Environment discovery.
2. Configuration and runtime inspection.
3. Identification of security weaknesses.
4. Evidence collection and security impact assessment.
5. Implementation of appropriate mitigations.
6. Security and application functionality testing.
7. Documentation and version control.

The original configuration is preserved to support comparison with the hardened environment.

## Security Assessment Progress

| ID | Security Assessment | Status |
|---|---|---|
| F-001 | Container User Security | Completed |
| F-002 | Filesystem and Volume Security | Completed |
| F-003 | Linux Capabilities and Seccomp | Completed |
| F-004 | Network Segmentation | Completed |
| F-005 | CPU and Memory Resource Limits | Completed |
| F-006 | Container Image Vulnerability Assessment | Completed |
| F-007 | Automated Security Validation | Completed |

**Current progress: 7/7 security assessments completed.**

## Security Findings

### F-001 — Excessive Container User Privileges

The initial assessment identified application processes running with unnecessary root privileges.

Implemented mitigations:

- Configured non-root users for the backend and worker.
- Migrated Nginx to an unprivileged container image.
- Verified that Redis executes its main process as a dedicated non-root user.
- Subsequently enforced direct non-root Redis startup in F-003.

| Container | Before | Current |
|---|---|---|
| Frontend | Root master process | nginx (UID 101) |
| Backend | Root | nobody (UID 65534) |
| Worker | Root | nobody (UID 65534) |
| Database | Root initialization | redis (UID 999) |

[View detailed security finding F-001](reports/F-001-container-user-security.md)

### F-002 — Unnecessary Filesystem Write Access

The assessment identified writable root filesystems and unnecessary writable volume configurations.

Implemented mitigations:

- Enabled read-only root filesystems for all containers.
- Restricted backend and worker volumes to read-only.
- Preserved Redis write access for persistent storage.
- Configured temporary writable storage for Nginx using tmpfs.

| Container | Root Filesystem | Storage Access |
|---|---|---|
| Frontend | Read-only | Writable tmpfs |
| Backend | Read-only | Read-only volume |
| Database | Read-only | Read-write volume |
| Worker | Read-only | Read-only volume |

Practical write tests confirmed that unnecessary filesystem modifications were blocked.

[View detailed security finding F-002](reports/F-002-filesystem-volume-security.md)

### F-003 — Unnecessary Linux Capabilities

The assessment identified unnecessary capabilities in the bounding sets of all four application processes.

Implemented mitigations:

- Removed all Linux capabilities using `cap_drop: [ALL]`.
- Preserved existing Seccomp filtering.
- Configured Redis to start directly as a non-root user.
- Validated Redis persistence and recovery after restart.

| Security Control | Before | After |
|---|---|---|
| Effective capabilities | 0 | 0 |
| Bounding capabilities | 14 | 0 |
| Seccomp filtering | Enabled | Enabled |
| Redis startup user | Root | Redis |

All four containers passed their respective security and functionality tests.

[View detailed security finding F-003](reports/F-003-capabilities-seccomp-security.md)

### F-004 — Insufficient Network Segmentation

The initial flat network allowed unnecessary direct communication between unrelated services.

Implemented mitigations:

- Replaced the shared network with three dedicated networks.
- Connected the backend to the frontend and database networks.
- Restricted database and worker external connectivity using internal networks.
- Validated network isolation using direct-IP connectivity tests.

| Connection | Before | After |
|---|---|---|
| Frontend to Backend | Allowed | Allowed |
| Backend to Database | Allowed | Allowed |
| Frontend to Database | Allowed | Blocked |
| Worker to Backend | Allowed | Blocked |
| Host to Frontend | Allowed | Allowed |

![Network segmentation validation](screenshots/09-network-connectivity-after.png)

[View detailed security finding F-004](reports/F-004-network-segmentation.md)

### F-005 — Missing Container Resource Limits

Implemented CPU, memory and swap restrictions for all
four containers to reduce resource exhaustion risks.

All services remained operational after remediation.

[View detailed security finding F-005](reports/F-005-resource-limits.md)

### F-006 — Container Image Vulnerabilities

Trivy identified 62 HIGH and 1 CRITICAL vulnerability
findings across the original container images.

Implemented mitigations:

- Built custom patched images using Dockerfiles.
- Upgraded vulnerable Alpine packages.
- Migrated the worker to a supported Alpine branch.
- Preserved non-root execution.

| Container | Before | After |
|---|---|---|
| Frontend | 27 | 0 |
| Backend | 26 | 0 |
| Database | 7 | 0 |
| Worker | 3 | 0 |
| Total | 63 | 0 |

The assessment focused on HIGH and CRITICAL vulnerabilities.

![Trivy vulnerability validation](screenshots/11-trivy-vulnerability-validation.png)

[View detailed security finding F-006](reports/F-006-image-vulnerability-assessment.md)

### F-007 — Automated Security Validation

Implemented an automated DevSecOps workflow using
Bash and GitHub Actions to detect security regressions.

The pipeline performs:

- Docker Compose configuration validation.
- Patched container image builds.
- Trivy vulnerability scanning with security gates.
- Hardened environment deployment.
- Automated runtime security validation.
- Application functionality testing.
- Environment cleanup.

All local and GitHub Actions validation checks passed.

![GitHub Actions security validation](screenshots/12-github-actions-security-validation.png)

[View detailed security assessment F-007](reports/F-007-automated-security-validation.md)

## Current Security Controls

| Security Control | Frontend | Backend | Database | Worker |
|---|---|---|---|---|
| Non-root startup | Yes | Yes | Yes | Yes |
| Read-only root filesystem | Yes | Yes | Yes | Yes |
| All capabilities dropped | Yes | Yes | Yes | Yes |
| Seccomp filtering active | Yes | Yes | Yes | Yes |
| Network segmentation | Yes | Yes | Yes | Yes |
| CPU and memory limits | Yes | Yes | Yes | Yes |
| Image vulnerability scanning | Yes | Yes | Yes | Yes |
| Automated security validation | Yes | Yes | Yes | Yes |

Application-specific storage requirements are preserved.

## Repository Structure

```text
docker-security-hardening-lab/
├── .github/
│   └── workflows/
│       └── security-validation.yml
├── scripts/
│   └── validate-security.sh
├── lab/
│   └── compose.yaml
├── hardening/
│   ├── compose.yaml
│   └── images/
│       ├── frontend.Dockerfile
│       ├── backend.Dockerfile
│       ├── database.Dockerfile
│       └── worker.Dockerfile
├── reports/
│   ├── baseline-config.yaml
│   ├── baseline-containers.txt
│   ├── baseline-network.json
│   ├── F-001-container-user-security.md
│   ├── F-002-filesystem-volume-security.md
│   ├── F-003-capabilities-seccomp-security.md
│   ├── F-004-network-segmentation.md
│   ├── F-005-resource-limits.md
│   ├── F-006-image-vulnerability-assessment.md
│   └── F-007-automated-security-validation.md
├── screenshots/
│   ├── 01-lab-environment.png
│   ├── 02-non-root-users.png
│   ├── 03-readonly-filesystems.png
│   ├── 04-filesystem-write-protection.png
│   ├── 05-capabilities-seccomp.png
│   ├── 06-functionality-validation.png
│   ├── 07-network-connectivity-before.png
│   ├── 08-network-segmentation.png
│   ├── 09-network-connectivity-after.png
│   ├── 10-resource-limits-validation.png
│   ├── 11-trivy-vulnerability-validation.png
│   └── 12-github-actions-security-validation.png
├── .gitignore
└── README.md
```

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
docker compose -f hardening/compose.yaml up -d --build
```

Both configurations use the same Compose project name. Deploying one configuration may recreate services from the other.

The hardened Redis deployment requires suitable ownership of its persistent data volume. Deployment with a fresh volume was successfully validated through GitHub Actions.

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

### Run Automated Security Validation

With the hardened environment running, execute:

```bash
bash scripts/validate-security.sh
```

The same runtime security checks are executed automatically
through GitHub Actions, alongside image builds and Trivy scans.

### Stop the Lab

```bash
docker compose -f hardening/compose.yaml down
```

## Security Principles

- Principle of Least Privilege
- Defense in Depth
- Attack Surface Reduction
- Capability Minimization
- Network Segmentation
- Secure Configuration Management
- Runtime Security
- Infrastructure as Code
- Evidence-Based Security Assessment

## Limitations

- The lab simulates application communication requirements.
- Network segmentation is not a substitute for directional firewall rules or application-level access controls.
- Seccomp filtering was verified at runtime, but individual system call rules were not audited.
- Screenshots 01–06 document retrospective post-remediation verification.
- Security controls are validated within the scope of this lab and do not constitute production security certification.

## Future Improvements

- Scheduled container image vulnerability scanning.
- Automated security regression testing with intentional
  misconfigurations.
- Privileged container and Docker daemon security
  assessment in an isolated virtual machine.

## Final Project Results

All seven security assessments were successfully completed.

| Metric | Result |
|---|---|
| Security assessments completed | 7/7 |
| Hardened containers | 4/4 |
| Initial HIGH vulnerability findings | 62 |
| Initial CRITICAL vulnerability findings | 1 |
| Post-remediation HIGH findings | 0 |
| Post-remediation CRITICAL findings | 0 |
| Reduction in detected HIGH and CRITICAL findings | 100% |
| Local security validation | PASS |
| GitHub Actions security validation | PASS |
| Evidence screenshots | 12 |
| Project cost | 0 EUR |

The project demonstrates an end-to-end container security
assessment methodology, combining runtime hardening,
vulnerability management and automated DevSecOps validation.

Vulnerability results reflect the assessment date and
selected severity scope, rather than a guarantee that
the images contain no vulnerabilities.

## Disclaimer

This project is intended exclusively for educational purposes and authorized security testing.

The baseline configuration intentionally contains security weaknesses and must not be deployed in production or exposed to untrusted networks.

## Author

**Oumayma Allani**

Final-year Cybersecurity Engineering Student at ESPRIT.

Interested in Cybersecurity, DevSecOps, Cloud Security and AI Security.
