# F-001 — Excessive Container User Privileges

## Severity
Medium

## Status
Remediated for affected application processes.

## Affected Containers
- Worker (Alpine Linux)
- Frontend (Nginx)
- Backend (Python HTTP Server)

## Description
Three containers executed their main application
processes as root without requiring elevated
privileges for their intended functionality.

## Investigation Methodology

The assessment combined Docker configuration
inspection with runtime process analysis.

Commands used:

- `docker container inspect <container>`
- `docker exec <container> id`
- `docker exec <container> ps`
- `docker exec <container> cat /etc/passwd`

## Evidence Before Remediation

| Container | Process identity |
|---|---|
| Worker | root (UID 0) |
| Frontend | root master, nginx workers |
| Backend | root (UID 0) |
| Database | redis (UID 999) |

## Security Impact

Running applications as root increases the potential
impact of application compromise, including unauthorized
file modifications and access to sensitive resources.

## Remediation

The Principle of Least Privilege was applied:

- Worker: configured UID/GID 65534:65534.
- Backend: configured UID/GID 65534:65534.
- Frontend: replaced the standard Nginx image with
  an unprivileged Nginx image and adapted the port mapping.
- Database: retained the existing configuration because
  the Redis server process already runs as non-root.

All configuration changes were implemented in
hardening/compose.yaml.

## Evidence After Remediation

| Container | Runtime identity | Validation |
|---|---|---|
| Worker | nobody (65534) | Container running |
| Frontend | nginx (101) | HTTP 200 OK |
| Backend | nobody (65534) | HTTP response successful |
| Database | redis (999) | Non-root process verified |

### Runtime Verification

The following screenshot shows the non-root execution
of all four containers after the implementation of
F-001 and F-003.

![Non-root container users](../screenshots/02-non-root-users.png)

## Residual Risks and Limitations

- Redis initially required root execution during
  initialization. This limitation was subsequently
  addressed in [F-003](F-003-capabilities-seccomp-security.md)
  by enforcing direct non-root startup.
- Mounted-volume permissions require further assessment.
- The Nginx image version changed during remediation
  and requires review during image vulnerability scanning.
- Non-root execution alone does not guarantee complete
  container isolation.

## Lessons Learned

- Privileged mode and root execution are different concepts.
- Configuration inspection alone is insufficient.
- Runtime process analysis provides stronger evidence.
- Remediation must consider application-specific requirements.
- Security improvements must preserve functionality.
