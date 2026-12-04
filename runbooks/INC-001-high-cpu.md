# Runbook: INC-001 High CPU on application servers

**Alarm:** logitrack-dev-asg-cpu-high
**Severity:** SEV-2 (SEV-1 if 5xx alarm also fires)

## 1. Acknowledge
- Acknowledge the SNS alert and note the start time.

## 2. Triage (is the customer impacted?)
- Open the CloudWatch dashboard `logitrack-dev-overview`.
- Check: ALB 5xx count, response time, healthy host count.
- Impact = none / slow responses / errors.

## 3. Identify the cause
- Is it real traffic? Compare ALB RequestCount with the previous hour.
- Connect with SSM Session Manager (no SSH) to a busy instance:
  - `top` or `ps aux --sort=-%cpu | head`
  - `sudo tail -n 50 /var/log/logitrack/app.log`
- Real traffic spike, or a runaway process?

## 4. Mitigate (restore service first, root cause later)
- The alarm already triggered scale-out (+1 server). Verify in ASG activity history.
- If still high and max capacity not reached: increase ASG desired capacity.
- If a runaway process: kill it, or terminate the instance (ASG replaces it).

## 5. Verify recovery
- CPU below 60 percent, alarm returns to OK, healthy host count normal, /health returns 200.

## 6. Follow-up
- Write the RCA (`incidents/INC-001-rca.md`).
- Prevention ideas: target tracking scaling policy, scale-in policy, load testing before peak season, raise max size.