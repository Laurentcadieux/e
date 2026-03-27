# PostgreSQL + pgvector (Ubuntu) — RAG helpers

Small toolkit to install **PostgreSQL** with the **pgvector** extension on **Ubuntu**, for storing embeddings and similarity search in **RAG** (retrieval-augmented generation) workflows.

## Contents

| File | Description |
|------|-------------|
| `install_postgres_pgvector_ubuntu.sh` | One-shot install: PostgreSQL, matching `postgresql-*-pgvector`, enables the `vector` extension on database `postgres`. |
| `STEP_BY_STEP_UBUNTU_POSTGRES_PGVECTOR.md` | Full walkthrough: verify install, create an app database, example table, optional remote access, troubleshooting. |

## Quick start (on the Ubuntu server)

1. Copy this repo (or the script) to the server.
2. Run:

   ```bash
   chmod +x install_postgres_pgvector_ubuntu.sh
   sudo bash install_postgres_pgvector_ubuntu.sh
   ```

3. Follow **STEP_BY_STEP_UBUNTU_POSTGRES_PGVECTOR.md** to create your RAG database, run `CREATE EXTENSION vector`, and define `vector(N)` columns (match **N** to your embedding model).

## Requirements

- Ubuntu Server (e.g. 22.04 / 24.04 LTS) with `sudo`
- Internet access for `apt` (and `universe` if the pgvector package is missing)

## References

- [pgvector](https://github.com/pgvector/pgvector) — extension documentation and SQL examples
