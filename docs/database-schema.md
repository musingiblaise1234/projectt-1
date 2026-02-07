# Database Design: Cyber-Green Terminal & System Dashboard

## 1. Relational Schema (PostgreSQL)

### Identity & Access

- `users`: operator identity, auth metadata, role binding.
- `roles`: admin/developer/guest policy tier.
- `user_sessions`: login history and source tracking.

### Device & Runtime State

- `devices`: tracked endpoints and hardware profile.
- `process_snapshots`: current/polled process state per device.
- `system_logs`: informational/error/security events.
- `security_events`: intrusion and encryption-related events.
- `network_activity`: connection-level metadata and status.

### Dashboard Configuration

- `dashboards`: per-user dashboard definitions.
- `widgets`: widget instances, placement, and JSON settings.
- `theme_profiles`: theme tokens for neon UI customization.

## 2. Time-Series Schema

Use either:
- **TimescaleDB hypertables** in PostgreSQL, or
- Dedicated TSDB (InfluxDB/QuestDB/ClickHouse) with compatible metric model.

### Metric Model

`metric_points` fields:
- `device_id`
- `metric_name` (cpu_usage, memory_used_mb, net_in_kbps, battery_percent, etc.)
- `metric_value`
- `labels` (JSONB: interface, process_group, sensor)
- `captured_at`

Recommended indexes/partitions:
- Partition by time + device.
- Secondary index on `(device_id, metric_name, captured_at DESC)`.
- Retention policy for raw points (e.g., 30 days) + downsampled aggregates.

## 3. Example Query Patterns

### Latest device health panel
```sql
SELECT d.device_name,
       max(CASE WHEN m.metric_name = 'cpu_usage' THEN m.metric_value END) AS cpu_usage,
       max(CASE WHEN m.metric_name = 'memory_used_mb' THEN m.metric_value END) AS memory_used_mb,
       max(CASE WHEN m.metric_name = 'battery_percent' THEN m.metric_value END) AS battery_percent
FROM devices d
JOIN metric_points m ON m.device_id = d.id
WHERE m.captured_at > now() - interval '2 minutes'
GROUP BY d.device_name;
```

### Active security incidents
```sql
SELECT event_type, severity, source_ip, occurred_at, details
FROM security_events
WHERE status IN ('open', 'investigating')
ORDER BY occurred_at DESC
LIMIT 50;
```

### Dashboard widgets for a user
```sql
SELECT w.widget_type, w.position_x, w.position_y, w.width, w.height, w.settings
FROM dashboards d
JOIN widgets w ON w.dashboard_id = d.id
WHERE d.user_id = $1
ORDER BY w.z_index, w.id;
```

## 4. Ingestion Guidelines

- Telemetry ingestion should be batched (e.g., every 1–5 seconds).
- Use idempotent upserts for mutable entities (`devices`, `dashboards`).
- Keep security events append-only for auditability.
- Validate role permissions before allowing process-kill or console execution actions.

## 5. Operational Recommendations

- Enable row-level audit trails for sensitive tables.
- Encrypt at rest and in transit; rotate credentials regularly.
- Add anomaly detection jobs over `metric_points` and `network_activity`.
- Separate write-heavy telemetry workloads from read-heavy dashboard APIs via replicas/materialized views.
