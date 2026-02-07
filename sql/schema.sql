-- Cyber-Green Terminal & System Dashboard
-- PostgreSQL baseline schema

CREATE TABLE IF NOT EXISTS roles (
    id              BIGSERIAL PRIMARY KEY,
    name            TEXT UNIQUE NOT NULL,
    description     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
    id              BIGSERIAL PRIMARY KEY,
    username        TEXT UNIQUE NOT NULL,
    email           TEXT UNIQUE NOT NULL,
    password_hash   TEXT NOT NULL,
    role_id         BIGINT NOT NULL REFERENCES roles(id),
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_sessions (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id),
    ip_address      INET,
    user_agent      TEXT,
    logged_in_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    logged_out_at   TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS devices (
    id                  BIGSERIAL PRIMARY KEY,
    user_id             BIGINT REFERENCES users(id),
    device_name         TEXT NOT NULL,
    hostname            TEXT,
    os_name             TEXT,
    cpu_model           TEXT,
    memory_total_mb     INTEGER,
    storage_total_gb    INTEGER,
    status              TEXT NOT NULL DEFAULT 'online',
    last_seen_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS process_snapshots (
    id              BIGSERIAL PRIMARY KEY,
    device_id       BIGINT NOT NULL REFERENCES devices(id),
    pid             INTEGER NOT NULL,
    process_name    TEXT NOT NULL,
    status          TEXT NOT NULL,
    priority        INTEGER,
    cpu_percent     NUMERIC(5,2),
    memory_mb       NUMERIC(10,2),
    captured_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_process_snapshots_device_time
    ON process_snapshots(device_id, captured_at DESC);

CREATE TABLE IF NOT EXISTS system_logs (
    id              BIGSERIAL PRIMARY KEY,
    device_id       BIGINT REFERENCES devices(id),
    log_type        TEXT NOT NULL,
    severity        TEXT NOT NULL,
    message         TEXT NOT NULL,
    metadata        JSONB,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_system_logs_device_time
    ON system_logs(device_id, created_at DESC);

CREATE TABLE IF NOT EXISTS security_events (
    id              BIGSERIAL PRIMARY KEY,
    device_id       BIGINT REFERENCES devices(id),
    event_type      TEXT NOT NULL,
    severity        TEXT NOT NULL,
    status          TEXT NOT NULL DEFAULT 'open',
    source_ip       INET,
    details         JSONB,
    occurred_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_security_events_status_time
    ON security_events(status, occurred_at DESC);

CREATE TABLE IF NOT EXISTS network_activity (
    id                  BIGSERIAL PRIMARY KEY,
    device_id           BIGINT NOT NULL REFERENCES devices(id),
    protocol            TEXT,
    src_ip              INET,
    src_port            INTEGER,
    dest_ip             INET,
    dest_port           INTEGER,
    bytes_sent          BIGINT,
    bytes_received      BIGINT,
    connection_status   TEXT,
    recorded_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_network_activity_device_time
    ON network_activity(device_id, recorded_at DESC);

CREATE TABLE IF NOT EXISTS dashboards (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id),
    name            TEXT NOT NULL,
    is_default      BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS widgets (
    id              BIGSERIAL PRIMARY KEY,
    dashboard_id    BIGINT NOT NULL REFERENCES dashboards(id) ON DELETE CASCADE,
    widget_type     TEXT NOT NULL,
    position_x      INTEGER NOT NULL DEFAULT 0,
    position_y      INTEGER NOT NULL DEFAULT 0,
    width           INTEGER NOT NULL DEFAULT 2,
    height          INTEGER NOT NULL DEFAULT 2,
    z_index         INTEGER NOT NULL DEFAULT 0,
    settings        JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS theme_profiles (
    id              BIGSERIAL PRIMARY KEY,
    user_id         BIGINT NOT NULL REFERENCES users(id),
    name            TEXT NOT NULL,
    theme_tokens    JSONB NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Optional time-series table (for TimescaleDB, convert to hypertable after creation)
CREATE TABLE IF NOT EXISTS metric_points (
    device_id       BIGINT NOT NULL REFERENCES devices(id),
    metric_name     TEXT NOT NULL,
    metric_value    DOUBLE PRECISION NOT NULL,
    labels          JSONB,
    captured_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (device_id, metric_name, captured_at)
);

CREATE INDEX IF NOT EXISTS idx_metric_points_lookup
    ON metric_points(device_id, metric_name, captured_at DESC);
