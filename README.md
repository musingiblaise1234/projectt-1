# Cyber-Green Terminal & System Dashboard

Cyber-Green Terminal & System Dashboard is a cyberpunk-inspired monitoring and control platform that combines real-time system telemetry, security workflows, and a highly customizable dashboard UI.

## Product Goals

- Provide **real-time system observability** for CPU, memory, storage, battery, and connectivity.
- Enable **operator control** for process management, command execution, and incident response.
- Deliver **security visibility** through encryption/audit events, intrusion indicators, and network tracing.
- Support **user personalization** through configurable widgets, theme settings, and layout persistence.
- Maintain a **futuristic HUD aesthetic** (black background, neon green highlights, red warnings).

## Core Modules

### 1) System Monitoring & Console
- Live telemetry cards and timeline graphs.
- Process viewer with PID, status, priority, CPU%, memory usage.
- Terminal console integration for authorized commands.
- Optional keyboard-overlay/HUD interaction mode.

### 2) Security & Encryption Center
- Encryption action logs (operation type, target, actor, status).
- Intrusion detection event stream with severity and source metadata.
- System integrity checks and memory/process anomaly surfacing.

### 3) Network & Password Tooling
- Connection/session tracking with source/destination, protocol, and throughput.
- Neural-style network tracing visualization from event/edge telemetry.
- Password testing module for **authorized** penetration testing only.
- Alert pipeline for suspicious activity and threshold breaches.

### 4) Dashboard / Home Interface
- Modular widgets: battery, memory, connectivity, map, clock, camera, file manager.
- Circular trackers, line connectors, and neon iconography.
- Role-aware widget availability and per-user placement.

### 5) Customization & Navigation
- Tabbed navigation: apps, themes, car mode, status, storage access.
- Theme presets and user-defined style tokens.
- Widget settings (refresh interval, color, data source bindings).

## Hybrid Database Architecture

This platform is designed around a **hybrid persistence model**:

- **PostgreSQL (relational SQL)** for users, permissions, devices, process snapshots, alerts, audit trails, widget layouts, and config metadata.
- **Time-series storage** (TimescaleDB extension on PostgreSQL or a dedicated TSDB) for high-frequency telemetry such as CPU/memory/network/battery metrics.

### Why hybrid?

- Relational models handle identity, joins, integrity, and policy rules.
- Time-series storage handles fast ingest, retention policies, downsampling, and efficient trend queries.

## Data Flow Overview

1. Agents collect telemetry and send it to ingestion APIs.
2. High-frequency metrics are written to time-series tables.
3. Operational metadata (users, devices, widgets, logs, alerts) is written to SQL tables.
4. Dashboard APIs aggregate current status + historical trends for UI rendering.
5. Console/security actions generate auditable events in log/security tables.

## Repository Structure

- `README.md` — product and architecture overview.
- `docs/database-schema.md` — SQL + time-series schema and query patterns.
- `sql/schema.sql` — executable PostgreSQL schema baseline.

## Security Notice

Password cracking/testing and invasive network tools must only be used in authorized, controlled environments with explicit legal permission.
