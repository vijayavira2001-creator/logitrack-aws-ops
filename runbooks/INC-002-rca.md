# RCA: INC-002 Database connection exhaustion

**Status:** Draft (fill after the simulation)
**Severity:** SEV-1
**Date:** <fill>
**Author:** <your name>
**Environment:** dev (fictional logistics platform, simulated incident)

## 1. Summary
<2-3 lines: what happened, duration, impact>

## 2. Detection
- Alarm that fired:
- Time of first alert:
- Time to detect:

## 3. Impact
- Scan events failing / tracking unavailable:
- Peak DB connections:
- 5xx count, unhealthy hosts:

## 4. Timeline
| Time | Event |
|---|---|
| hh:mm | LEAK_CONNECTIONS enabled, traffic started |
| hh:mm | Connections crossed 30, alarm fired |
| hh:mm | "too many clients" errors in app log |
| hh:mm | Mitigation: flag disabled, service restarted |
| hh:mm | Connections dropped, alarm OK |

## 5. Root cause
<Application did not release DB connections, exhausting max_connections. Simulated via LEAK_CONNECTIONS flag, standing in for a connection leak bug or scanner burst.>

## 6. Resolution
<Steps taken>

## 7. What went well / what did not
- Went well:
- Did not go well:

## 8. Prevention (action items)
| Action | Owner | Priority |
|---|---|---|
| Add connection pooling (PgBouncer or app pool) | App team | High |
| Set idle connection timeout | Platform | Medium |
| Alarm at 70 percent of max_connections | Platform | Medium |
| Load test scan burst traffic | App team | High |

## 9. Evidence
- Screenshots: `docs/screenshots/inc-002-*.png`