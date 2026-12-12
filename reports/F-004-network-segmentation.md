# F-004 — Insufficient Network Segmentation

## Severity
Medium

## Status
Remediated

## Affected Containers
- Frontend (Nginx)
- Backend (Python HTTP Server)
- Database (Redis)
- Worker (Alpine Linux)

## Description

All four containers were initially connected to a
single Docker bridge network (lab-net), allowing
unnecessary direct communication between services.

This flat network architecture increased the
potential for lateral movement following a
container compromise.

## Investigation Methodology

The assessment combined network configuration
inspection with ICMP, TCP and HTTP connectivity
testing.

Commands used:

- `docker network ls`
- `docker network inspect <network>`
- `docker exec <container> ping <destination>`
- `docker exec <container> nc -zv -w 3 <destination> <port>`
- `docker exec <container> curl <url>`
- `docker exec <container> wget -qO- <url>`

## Evidence Before Remediation

All services shared the following network:

- Network: docker-hardening-lab_lab-net
- Driver: bridge
- Subnet: 172.22.0.0/16
- Gateway: 172.22.0.1
- Internal: false

| Container | IP Address |
|---|---|
| Frontend | 172.22.0.5 |
| Backend | 172.22.0.4 |
| Database | 172.22.0.3 |
| Worker | 172.22.0.2 |

Practical tests confirmed that the frontend could
directly access the Redis TCP port and the worker
could access the backend HTTP server.

![Connectivity before remediation](../screenshots/07-network-connectivity-before.png)

## Security Impact

Insufficient network segmentation increases the
potential impact of container compromise, including:

- Lateral movement between services.
- Unauthorized access to internal services.
- Exposure of database services to unrelated containers.
- Increased internal attack surface.

## Remediation

The shared network was replaced with three dedicated
Docker bridge networks.

| Network | Connected Services | Internal |
|---|---|---|
| front-tier | Frontend, Backend | false |
| db-tier | Backend, Database | true |
| worker-tier | Worker | true |

The backend is connected to both front-tier and
db-tier to support the simulated communication
requirements.

The database and worker networks were configured
as internal networks to restrict external connectivity.

All changes were implemented in hardening/compose.yaml
while preserving previous security controls.

## Evidence After Remediation

![Segmented network architecture](../screenshots/08-network-segmentation.png)

The resulting network configuration separates
the frontend, database and worker into distinct
network zones.

## Security and Functionality Validation

| Source | Destination | Expected | Actual Result | Status |
|---|---|---|---|---|
| Frontend | Backend:8000 | Allowed | HTTP 200 | PASS |
| Backend | Database:6379 | Allowed | Port open | PASS |
| Frontend | Database IP:6379 | Blocked | Operation timed out | PASS |
| Worker | Backend front-tier IP:8000 | Blocked | Network unreachable | PASS |
| Worker | Backend db-tier IP:8000 | Blocked | Network unreachable | PASS |
| Host | Frontend:8095 | Allowed | HTTP 200 | PASS |

Direct-IP testing was performed to confirm that
blocked connections were not simply caused by
Docker DNS resolution failures.

![Connectivity after remediation](../screenshots/09-network-connectivity-after.png)

## Residual Risks and Limitations

- Containers sharing a network can generally
  communicate in both directions.
- Network segmentation does not replace application
  authentication or authorization.
- The backend remains connected to two network zones
  and represents a potential lateral movement path
  if compromised.
- Communication requirements are simulated for
  educational purposes.
- The assessment does not implement directional
  firewall rules or comprehensive egress filtering.

## Lessons Learned

- Docker bridge networks define container
  communication boundaries.
- Docker DNS supports service-name resolution
  on shared user-defined networks.
- ICMP reachability does not guarantee application
  accessibility.
- Connection refusal does not necessarily indicate
  network isolation.
- DNS resolution failure alone is insufficient
  evidence of network isolation.
- Direct-IP tests provide stronger isolation evidence.
- Network segmentation reduces the potential
  impact of lateral movement.
- YAML indentation determines configuration hierarchy.
