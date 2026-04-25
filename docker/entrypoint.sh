#!/bin/bash
set -e

echo "Waiting for PostgreSQL DW to be healthy..."
while ! nc -z postgres-dw 5432; do
  sleep 1
done

echo "PostgreSQL DW is up!"
exec /entrypoint.sh "$@"
