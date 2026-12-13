# F-007 — Automated Security Validation

## Status
Completed

## Objective

Automate container security validation to detect
security regressions introduced by future changes.

## Implementation

Two components were created:

- scripts/validate-security.sh
- .github/workflows/security-validation.yml

The Bash script automatically verifies runtime
security controls and application availability.

GitHub Actions automates image builds, vulnerability
scanning, deployment and runtime validation.

## Automated Security Checks

| Security Control | Result |
|---|---|
| Docker Compose configuration | PASS |
| Non-root execution | PASS |
| Read-only root filesystems | PASS |
| Linux capability restrictions | PASS |
| Seccomp filtering | PASS |
| Network segmentation | PASS |
| CPU, memory and swap limits | PASS |
| Application availability | PASS |
| Trivy vulnerability scanning | PASS |

## Security Gate

The pipeline is configured to fail when Trivy
detects HIGH or CRITICAL vulnerabilities.

The workflow runs automatically on pushes and
pull requests targeting the main branch.

Manual execution is also supported.

## Validation Results

- Local security validation: Successful.
- GitHub Actions execution: Successful.
- Pipeline execution time: 1 minute and 4 seconds.
- Fresh environment deployment: Successful.
- Temporary environment cleanup: Successful.

![GitHub Actions security validation](../screenshots/12-github-actions-security-validation.png)

## Limitations

The automated checks cover the defined lab security
controls and do not constitute a comprehensive
production security audit.

Deliberate security regression and pipeline failure
scenarios were not tested.

Vulnerability scanning results may change as new
security advisories become available.

## Conclusion

The project successfully integrates container
hardening, vulnerability management and automated
security validation into a reproducible DevSecOps
workflow.
