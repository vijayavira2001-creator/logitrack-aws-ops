# Runbook: INC-002 Database connection exhaustion

**Alarm:** logitrack-dev-rds-connections-high
**Severity:** SEV-1 if /scan or /track fail, otherwise SEV-2

## 1. Acknowledge
- Acknowledge the SNS alert and note the start time.

## 2. Triage
- Dashboard: "Database: connections" graph near max_connections (40)?
- ALB 5xx rising? Healthy host count dropping?
- Impact: scan events not recorded, tracking unavailable.

## 3. Identify the cause
- Connect with SSM Session Manager to an app server.
- `sudo tail -n 100 /var/log/logitrack/app.log`
  - Look for: "too many clients already", "connection timeout".
- Check which app version or config change happened recently.
- Check `/etc/logitrack.env` for unexpected flags.

## 4. Mitigate (service first)
- Restart the app service on each server (releases connections):
  - `sudo systemctl restart logitrack`
- If a config flag or release caused it, roll it back first.
- Verify DatabaseConnections drops on the dashboard.

## 5. Verify recovery
- Connections well below 30, alarm OK, /health returns 200, targets healthy.

## 6. Follow-up
- Write RCA (`incidents/INC-002-rca.md`).
- Prevention: connection pooling, idle timeouts, app-side connection limits, alarm at 70 percent of max, load test scan traffic.