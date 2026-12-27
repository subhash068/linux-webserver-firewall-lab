#!/usr/bin/env bash
# ==============================================================================
# Apache2 Access Log Analyzer
# Summarizes top client IPs, HTTP status codes, and 404 probing activity.
# Usage: sudo ./log-analyzer.sh [path_to_access_log]
# ==============================================================================

LOG_FILE="${1:-/var/log/apache2/access.log}"

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Error: Log file not found at $LOG_FILE" >&2
  exit 1
fi

echo "=== Analyzing: $LOG_FILE ==="
echo ""

echo "[1] Top 10 Client IPs:"
awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -nr | head -n 10
echo ""

echo "[2] HTTP Status Code Summary:"
awk '{print $9}' "$LOG_FILE" | sort | uniq -c | sort -nr
echo ""

echo "[3] Top 404 Offenders (IP + Requested Path):"
awk '$9 == 404 {print $1, $7}' "$LOG_FILE" | sort | uniq -c | sort -nr | head -n 15
echo ""

echo "[4] Last 10 Log Entries:"
tail -n 10 "$LOG_FILE"