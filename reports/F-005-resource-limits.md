# F-005 — Missing Container Resource Limits

## Severity
Medium

## Status
Remediated

## Finding

All four containers initially had no explicit CPU or memory
limits, increasing the risk of resource exhaustion and
denial of service affecting other containers.

Docker inspection confirmed Memory and NanoCPUs values of 0.

## Remediation

Resource limits were configured in hardening/compose.yaml.

| Container | Memory Limit | CPU Limit |
|---|---|---|
| Frontend | 128 MiB | 0.50 |
| Backend | 128 MiB | 0.50 |
| Database | 128 MiB | 0.50 |
| Worker | 64 MiB | 0.25 |

Additional swap usage was disabled by setting memswap_limit
equal to mem_limit.

Limits were selected based on observed resource consumption
and the lightweight nature of the lab services.

## Validation

- Docker inspection confirmed the configured limits.
- Docker stats confirmed memory usage remained below the limits.
- Frontend and backend returned HTTP 200.
- Redis returned PONG.
- All four containers remained running.

![Resource limits validation](../screenshots/10-resource-limits-validation.png)

## Limitations

Resource exhaustion tests were intentionally avoided to
protect other workloads running on the shared Docker host.

The selected limits are suitable starting values for this lab,
not validated production sizing recommendations.
