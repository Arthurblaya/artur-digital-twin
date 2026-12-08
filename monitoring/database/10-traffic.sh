#!/bin/sh
set -eu
psql --set=ON_ERROR_STOP=1 --username="$POSTGRES_USER" --dbname="$POSTGRES_DB" <<'SQL'
\getenv writer_password TRAFFIC_WRITER_PASSWORD
\getenv reader_password TRAFFIC_READER_PASSWORD
CREATE ROLE traffic_writer LOGIN PASSWORD :'writer_password';
CREATE ROLE traffic_reader LOGIN PASSWORD :'reader_password';
REVOKE ALL ON DATABASE traffic FROM PUBLIC;
GRANT CONNECT ON DATABASE traffic TO traffic_writer, traffic_reader;
CREATE SCHEMA private;
CREATE SCHEMA reporting;
CREATE EXTENSION pgcrypto WITH SCHEMA private;
CREATE TABLE private.secret (key bytea NOT NULL);
INSERT INTO private.secret VALUES (private.gen_random_bytes(32));
CREATE TABLE private.buckets (
    grain text NOT NULL,
    bucket timestamptz NOT NULL,
    requests bigint NOT NULL DEFAULT 0,
    visitors bigint NOT NULL DEFAULT 0,
    PRIMARY KEY (grain, bucket)
);
CREATE TABLE private.visitors (
    grain text NOT NULL,
    bucket timestamptz NOT NULL,
    digest bytea NOT NULL,
    PRIMARY KEY (grain, bucket, digest),
    FOREIGN KEY (grain, bucket) REFERENCES private.buckets ON DELETE CASCADE
);

CREATE FUNCTION reporting.record_submission(address text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog AS $$
DECLARE
    period text;
    start_at timestamptz;
    newly_counted integer;
    seen_key bytea;
BEGIN
    FOREACH period IN ARRAY ARRAY['hour','day'] LOOP
        start_at := date_trunc(period, statement_timestamp(), 'UTC');
        INSERT INTO private.buckets (grain, bucket, requests) VALUES (period, start_at, 1)
        ON CONFLICT (grain, bucket) DO UPDATE SET requests = private.buckets.requests + 1;
        IF address IS NOT NULL THEN
            SELECT private.hmac(convert_to(period || ':' || extract(epoch FROM start_at) || ':' || address, 'UTF8'), key, 'sha256')
            INTO seen_key FROM private.secret;
            INSERT INTO private.visitors VALUES (period, start_at, seen_key) ON CONFLICT DO NOTHING;
            GET DIAGNOSTICS newly_counted = ROW_COUNT;
            IF newly_counted = 1 THEN
                UPDATE private.buckets SET visitors = visitors + 1 WHERE grain = period AND bucket = start_at;
            END IF;
        END IF;
    END LOOP;
    DELETE FROM private.visitors WHERE bucket < date_trunc('day', statement_timestamp(), 'UTC') - interval '30 days';
END;
$$;

REVOKE ALL ON FUNCTION reporting.record_submission(text) FROM PUBLIC;
CREATE VIEW reporting.traffic AS SELECT grain, bucket, requests, visitors FROM private.buckets;
GRANT USAGE ON SCHEMA reporting TO traffic_writer, traffic_reader;
GRANT EXECUTE ON FUNCTION reporting.record_submission(text) TO traffic_writer;
GRANT SELECT ON reporting.traffic TO traffic_reader;
SQL
