#!/usr/bin/env bash
# Install PostgreSQL + pgvector on Ubuntu (AI / RAG embeddings).
# Run on the Ubuntu server: sudo bash install_postgres_pgvector_ubuntu.sh
set -euo pipefail

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y postgresql postgresql-contrib

# Match pgvector package to installed server major version (e.g. 16 -> postgresql-16-pgvector)
PG_VER=$(pg_lsclusters --no-header 2>/dev/null | awk '{print $1}' | head -n1 || true)
if [[ -z "${PG_VER}" ]]; then
  echo "Could not detect PostgreSQL version from pg_lsclusters." >&2
  exit 1
fi

if ! apt-get install -y "postgresql-${PG_VER}-pgvector"; then
  echo "Package postgresql-${PG_VER}-pgvector not found. Enable 'universe' and retry:" >&2
  echo "  add-apt-repository -y universe && apt-get update -y" >&2
  echo "Or install from PostgreSQL PGDG: https://wiki.postgresql.org/wiki/Apt" >&2
  exit 1
fi

systemctl enable --now postgresql

# Enable extension in default cluster (database: postgres, user: postgres)
sudo -u postgres psql -d postgres -v ON_ERROR_STOP=1 -c "CREATE EXTENSION IF NOT EXISTS vector;"

echo "Done. PostgreSQL ${PG_VER} is running with extension 'vector' (pgvector)."
echo "Verify: sudo -u postgres psql -d postgres -c \"SELECT extversion FROM pg_extension WHERE extname = 'vector';\""
