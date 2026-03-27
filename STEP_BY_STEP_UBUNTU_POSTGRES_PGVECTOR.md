# Step-by-step: Ubuntu + PostgreSQL + pgvector (for AI / RAG)

This guide installs PostgreSQL and the **pgvector** extension so you can store embedding vectors and run similarity search for RAG (retrieval-augmented generation).

---

## Before you start

1. **Use a supported Ubuntu server** (e.g. 22.04 LTS or 24.04 LTS) with SSH access.
2. **Use a user that can run `sudo`** (administrator).
3. **Know your goal**: pgvector adds a `vector` type and distance operators; your embedding model fixes the **dimension** (e.g. 1536 for many OpenAI models).

---

## Step 1 — Connect to the server

From your workstation (PowerShell, Terminal, or PuTTY):

```bash
ssh your_user@YOUR_SERVER_IP
```

Replace `your_user` and `YOUR_SERVER_IP` with your values.

---

## Step 2 — Update package lists

```bash
sudo apt-get update
```

---

## Step 3 — Install PostgreSQL (choose one path)

### Path A — Automated (recommended)

1. Copy `install_postgres_pgvector_ubuntu.sh` to the server (SCP, Git, or paste the file).
2. Make it executable and run as root:

```bash
chmod +x install_postgres_pgvector_ubuntu.sh
sudo bash install_postgres_pgvector_ubuntu.sh
```

The script installs PostgreSQL, installs the matching `postgresql-<major>-pgvector` package, starts the service, and runs `CREATE EXTENSION vector` on the default `postgres` database.

### Path B — Manual commands

1. Install the server and contrib packages:

```bash
sudo apt-get install -y postgresql postgresql-contrib
```

2. See which major version is active:

```bash
pg_lsclusters
```

Note the **Ver** column (e.g. `16`).

3. Install pgvector for that version (replace `16` if yours differs):

```bash
sudo apt-get install -y postgresql-16-pgvector
```

If the package is not found:

```bash
sudo add-apt-repository -y universe
sudo apt-get update
sudo apt-get install -y postgresql-16-pgvector
```

(Again, replace `16` with your major version.)

4. Enable and start PostgreSQL:

```bash
sudo systemctl enable --now postgresql
```

---

## Step 4 — Verify PostgreSQL is running

```bash
sudo systemctl status postgresql
```

You should see **active (running)**.

---

## Step 5 — Verify pgvector is installed and enabled

Check the extension in the default database:

```bash
sudo -u postgres psql -d postgres -c "SELECT extname, extversion FROM pg_extension WHERE extname = 'vector';"
```

You should see one row for `vector` with a version string.

---

## Step 6 — Create a database for your RAG application (recommended)

Do not put app data only in `postgres`; create a dedicated database:

```bash
sudo -u postgres psql -d postgres -c "CREATE DATABASE my_rag_db;"
```

Replace `my_rag_db` with your chosen name.

---

## Step 7 — Enable pgvector in your application database

```bash
sudo -u postgres psql -d my_rag_db -c "CREATE EXTENSION vector;"
```

Every **new database** needs `CREATE EXTENSION vector` once (unless you template it from a DB that already has it).

---

## Step 8 — Example: table and index for embeddings

Connect interactively:

```bash
sudo -u postgres psql -d my_rag_db
```

Run SQL (adjust **1536** to match your embedding model dimension):

```sql
CREATE TABLE documents (
  id bigserial PRIMARY KEY,
  content text NOT NULL,
  embedding vector(1536)
);

-- Optional: cosine similarity index (build after you have enough rows for IVFFlat lists)
-- CREATE INDEX ON documents USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);
```

Type `\q` to exit `psql`.

For index types and operators, see the [pgvector documentation](https://github.com/pgvector/pgvector).

---

## Step 9 — (Optional) Allow remote connections

Only if clients connect from another machine:

1. Edit `postgresql.conf` and set `listen_addresses` (often `'*'` or a specific IP).
2. Edit `pg_hba.conf` to allow your client subnets with `scram-sha-256` or `md5`.
3. Open the PostgreSQL port in the firewall (default **5432**).
4. Restart: `sudo systemctl restart postgresql`.

Prefer VPN or private networks for production; avoid exposing Postgres to the public internet without strict controls.

---

## Step 10 — Quick troubleshooting

| Issue | What to try |
|--------|-------------|
| `postgresql-XX-pgvector` not found | Enable `universe`, run `apt-get update`, or use [PostgreSQL APT (PGDG)](https://wiki.postgresql.org/wiki/Apt). |
| `could not open extension control file` | Package not installed for your server major version; install `postgresql-<major>-pgvector`. |
| Wrong dimension in `vector(N)` | `N` must match the model output size; change column or re-embed. |

---

## Reference

- **pgvector**: [https://github.com/pgvector/pgvector](https://github.com/pgvector/pgvector)  
- **PostgreSQL APT**: [https://wiki.postgresql.org/wiki/Apt](https://wiki.postgresql.org/wiki/Apt)
