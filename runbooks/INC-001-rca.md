# RCA: INC-001 High CPU on application servers

**Status:** Draft (fill after the simulation)
**Severity:** SEV-2
**Date:** <fill>
**Author:** <your name>
**Environment:** dev (fictional logistics platform, simulated incident)

## 1. Summary
<2-3 lines: what happened, how long, what was the impact>

## 2. Detection
- How was it detected? (alarm name, SNS email, dashboard)
- Time of first alert:
- Time to detect (from start of issue):

## 3. Impact
- Customer impact (slow tracking, errors, none):
- Peak CPU:
- 5xx count / latency during incident:

## 4. Timeline
| Time | Event |
|---|---|
| hh:mm | Load started (stress-ng) |
| hh:mm | Alarm asg-cpu-high fired, email received |
| hh:mm | ASG scale-out triggered, new instance launched |
| hh:mm | New instance healthy in target group |
| hh:mm | CPU back below 60 percent, alarm OK |

## 5. Root cause
<What actually caused it. In this simulation: CPU stress on the app servers, standing in for a peak-season tracking spike.>

## 6. Resolution
<Steps taken: verified scale-out, checked processes, stopped load.>

## 7. What went well / what did not
- Went well:
- Did not go well:

## 8. Prevention (action items)
| Action | Owner | Priority |
|---|---|---|
| Add target tracking scaling policy | Platform | High |
| Add scale-in policy | Platform | Medium |
| Load test before peak season | App team | High |
| Raise ASG max size for peak | Platform | Medium |

## 9. Evidence
- Screenshots: `docs/screenshots/inc-001-*.png`