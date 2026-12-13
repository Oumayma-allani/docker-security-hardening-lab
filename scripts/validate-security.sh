#!/usr/bin/env bash

set -euo pipefail

COMPOSE="hardening/compose.yaml"

pass() {
    echo "[PASS] $1"
}

fail() {
    echo "[FAIL] $1"
    exit 1
}

echo "=== Docker Security Validation ==="

docker compose -f "$COMPOSE" config -q
pass "Valid Compose configuration"

for service in frontend backend database worker; do

    echo ""
    echo "=== Checking $service ==="

    container=$(docker compose -f "$COMPOSE" ps -q "$service")

    # F-001: Non-root execution
    uid=$(docker exec "$container" id -u)

    [[ "$uid" != "0" ]] || fail "$service runs as root"
    pass "Non-root execution (UID: $uid)"

    # F-002: Read-only root filesystem
    readonly=$(docker inspect --format \
        '{{.HostConfig.ReadonlyRootfs}}' "$container")

    [[ "$readonly" == "true" ]] || fail "Writable root filesystem"
    pass "Read-only root filesystem"

    # F-003: Linux capabilities
    capabilities=$(docker exec "$container" \
        awk '/^CapBnd:/ {print $2}' /proc/1/status)

    [[ "$capabilities" == "0000000000000000" ]] \
        || fail "Unexpected Linux capabilities"

    pass "All capabilities dropped"

    # F-003: Seccomp
    seccomp=$(docker exec "$container" \
        awk '/^Seccomp:/ {print $2}' /proc/1/status)

    [[ "$seccomp" == "2" ]] || fail "Seccomp filtering inactive"
    pass "Seccomp filtering active"

    # F-005: Resource restrictions
    memory=$(docker inspect --format \
        '{{.HostConfig.Memory}}' "$container")

    cpu=$(docker inspect --format \
        '{{.HostConfig.NanoCpus}}' "$container")

    swap=$(docker inspect --format \
        '{{.HostConfig.MemorySwap}}' "$container")

    if [[ "$service" == "worker" ]]; then
        expected_memory=67108864
        expected_cpu=250000000
    else
        expected_memory=134217728
        expected_cpu=500000000
    fi

    [[ "$memory" == "$expected_memory" ]] \
        || fail "Incorrect memory limit"

    [[ "$cpu" == "$expected_cpu" ]] \
        || fail "Incorrect CPU limit"

    [[ "$swap" == "$memory" ]] \
        || fail "Incorrect swap limit"

    pass "CPU, memory and swap limits configured"

done

# F-004: Network segmentation
echo ""
echo "=== Network Security ==="

frontend=$(docker compose -f "$COMPOSE" ps -q frontend)
backend=$(docker compose -f "$COMPOSE" ps -q backend)
database=$(docker compose -f "$COMPOSE" ps -q database)
worker=$(docker compose -f "$COMPOSE" ps -q worker)

database_ip=$(docker inspect --format \
    '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' \
    "$database")

backend_front_ip=$(docker inspect --format \
    '{{(index .NetworkSettings.Networks "docker-hardening-lab_front-tier").IPAddress}}' \
    "$backend")

backend_db_ip=$(docker inspect --format \
    '{{(index .NetworkSettings.Networks "docker-hardening-lab_db-tier").IPAddress}}' \
    "$backend")

# Verify allowed communication

docker exec "$frontend" curl -fsS --max-time 5 \
    http://backend:8000 > /dev/null

pass "Frontend to backend allowed"

docker exec "$backend" nc -z -w 3 database 6379
pass "Backend to database allowed"

# Verify blocked communication using direct IPs

if docker exec "$frontend" nc -z -w 3 "$database_ip" 6379; then
    fail "Frontend can access database"
fi

pass "Frontend to database blocked"

for ip in "$backend_front_ip" "$backend_db_ip"; do
    if docker exec "$worker" nc -z -w 3 "$ip" 8000; then
        fail "Worker can access backend"
    fi
done

pass "Worker to backend blocked"

# Functionality validation
echo ""
echo "=== Application Functionality ==="

curl -fsS --max-time 5 http://127.0.0.1:8095 > /dev/null
pass "Frontend HTTP available"

[[ "$(docker exec "$database" redis-cli ping)" == "PONG" ]] \
    || fail "Redis unavailable"

pass "Redis available"

echo ""
echo "=== ALL SECURITY CHECKS PASSED ==="
