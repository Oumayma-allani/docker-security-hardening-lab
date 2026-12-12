# F-003 — Unnecessary Linux Capabilities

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

All four containers retained Docker's default capability
bounding set despite their application processes running
without effective capabilities.

This introduced an unnecessary potential privilege surface.

Seccomp filtering was already active on all assessed
application processes.

## Investigation Methodology

The assessment combined Docker configuration inspection,
Linux runtime process analysis, capability decoding,
and application startup analysis.

Commands used:

- docker inspect <container> | grep -E 'CapAdd|CapDrop|SecurityOpt'
- docker exec <container> cat /proc/1/status
- docker exec <container> cat /proc/1/status | grep -E 'Cap|Seccomp'
- capsh --decode=00000000a80425fb
- docker exec <container> cat /usr/local/bin/docker-entrypoint.sh
- docker exec <container> ls -la /data

## Evidence Before Remediation

All four application processes returned:

    CapPrm: 0000000000000000
    CapEff: 0000000000000000
    CapBnd: 00000000a80425fb
    Seccomp: 2
    Seccomp_filters: 2

The bounding set contained 14 capabilities:

- CAP_CHOWN
- CAP_DAC_OVERRIDE
- CAP_FOWNER
- CAP_FSETID
- CAP_KILL
- CAP_SETGID
- CAP_SETUID
- CAP_SETPCAP
- CAP_NET_BIND_SERVICE
- CAP_NET_RAW
- CAP_SYS_CHROOT
- CAP_MKNOD
- CAP_AUDIT_WRITE
- CAP_SETFCAP

## Security Impact

Unnecessary capabilities in the bounding set increase
the potential privilege surface of container processes.

Although the application processes had no effective
capabilities, retaining unnecessary capabilities was
inconsistent with strict least-privilege hardening.

## Remediation

All four services were configured with:

    cap_drop:
      - ALL

For Redis, the entrypoint script was investigated before
implementing capability restrictions.

The script normally starts as root, adjusts file
ownership, and switches to the Redis user.

The persistent data directory and dump.rdb were
confirmed to belong to the Redis user.

Redis was therefore configured to start directly
with UID 999 and GID 1000, eliminating the need
for privileged initialization.

Existing Seccomp filtering was preserved.

All changes were implemented in hardening/compose.yaml.

## Evidence After Remediation

All four application processes returned:

    CapInh: 0000000000000000
    CapPrm: 0000000000000000
    CapEff: 0000000000000000
    CapBnd: 0000000000000000
    CapAmb: 0000000000000000
    Seccomp: 2
    Seccomp_filters: 2

### Runtime Capability and Seccomp Verification

![Capabilities and Seccomp verification](../screenshots/05-capabilities-seccomp.png)

## Functionality Validation

| Container | Validation | Result |
|---|---|---|
| Worker | Main process running as nobody | PASS |
| Backend | HTTP response successful | PASS |
| Frontend | HTTP 200 OK | PASS |
| Database | Redis PING | PASS |
| Database | SET and GET operations | PASS |
| Database | Persistence snapshot | PASS |
| Database | Data recovery after restart | PASS |

Temporary Redis test data was removed and the updated
database state was saved.

### Application Availability Evidence

![Application functionality validation](../screenshots/06-functionality-validation.png)

## Residual Risks and Limitations

- Seccomp filtering was verified, but individual
  system call rules were not audited.
- No custom Seccomp profile was implemented.
- Redis initialization depends on suitable data
  volume ownership and permissions.
- Fresh-volume deployment requires separate validation.
- Capability restrictions do not replace other
  container isolation and security mechanisms.

## Lessons Learned

- Effective capabilities and bounding capabilities
  represent different security properties.
- Docker configuration must be compared with actual
  runtime process security.
- Normal network communication does not require
  special Linux capabilities.
- Security assessments must consider application
  initialization as well as normal execution.
- Eliminating the need for privileges is preferable
  to granting unnecessary privileges.
- Security controls must be validated alongside
  application functionality.
