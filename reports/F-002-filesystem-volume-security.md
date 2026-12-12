# F-002 — Unnecessary Filesystem Write Access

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

All four containers initially had writable root
filesystems. The backend and worker also had writable
volume configurations despite not requiring write
access for their current functionality.

## Investigation Methodology

The assessment combined configuration inspection
with practical filesystem write tests.

Commands used:

- `docker inspect <container> | grep ReadonlyRootfs`
- `docker inspect <container> | grep -A 15 '"Mounts"'`
- `docker exec <container> touch <path>`
- `docker exec <container> id`
- `docker exec --user redis <container> touch <path>`

## Evidence Before Remediation

| Container | Root filesystem | Volume |
|---|---|---|
| Frontend | RW | None |
| Backend | RW | RW |
| Database | RW | RW |
| Worker | RW | RW |

Non-root execution already prevented the backend
and worker users from writing to their mounted
volumes through Linux permissions.

However, their Docker mount configurations still
permitted write access.

Practical tests confirmed that the backend and
worker could write to /tmp. The Redis application
user could write to /data.

## Security Impact

Unnecessary filesystem write access increases
the potential impact of application compromise,
including:

- Unauthorized file modification.
- Modification of application data.
- Creation of malicious files.
- Persistence within writable storage.

## Remediation

The following controls were implemented in
hardening/compose.yaml:

- Enabled read_only for all four containers.
- Restricted the backend volume to read-only.
- Restricted the worker volume to read-only.
- Preserved Redis volume write access for persistence.
- Configured a writable tmpfs at /tmp for Nginx.

## Evidence After Remediation

| Container | Root filesystem | Volume |
|---|---|---|
| Frontend | RO | Temporary tmpfs |
| Backend | RO | RO |
| Database | RO | RW |
| Worker | RO | RO |

All four containers returned:

    "ReadonlyRootfs": true

Unauthorized write attempts returned:

    touch: /app/test.txt: Read-only file system
    touch: /opt/data/test.txt: Read-only file system
    touch: /tmp/test.txt: Read-only file system

Authorized writes to the Redis data volume and
Nginx temporary storage remained successful.

### Root Filesystem Protection

![Read-only root filesystems](../screenshots/03-readonly-filesystems.png)

### Practical Write Protection Tests

![Filesystem write protection](../screenshots/04-filesystem-write-protection.png)

## Functionality Validation

- Frontend: HTTP 200 OK.
- Backend: HTTP response successful.
- Redis: PONG and successful persistence snapshot.
- Worker: Main process remains running.

## Residual Risks and Limitations

- Redis requires writable persistent storage.
- Nginx requires writable temporary storage.
- Read-only root filesystems do not automatically
  protect separately mounted filesystems.
- Redis recovery after restart was not tested during
  this assessment but was subsequently validated
  in [F-003](F-003-capabilities-seccomp-security.md).
- Additional security controls remain necessary.

## Lessons Learned

- Root filesystems and mounted volumes are distinct.
- Linux permissions and Docker access modes are
  independent security controls.
- Application requirements must be evaluated before
  restricting write access.
- Temporary writable storage can preserve functionality
  without exposing the entire root filesystem.
- Combining non-root execution and read-only
  filesystems implements Defense in Depth.
