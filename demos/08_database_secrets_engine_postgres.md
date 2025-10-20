# Database Secrets Engine (Postgres): Dynamic Credentials

This demo configures the Database secrets engine for PostgreSQL and retrieves dynamic credentials using the Vault CLI only.

Environment and Prerequisites
- Vault and Postgres are running via Docker Compose in the same `vault` network.
- Postgres service name: `postgres`, port `5432`, user/password/db: `vault`.
- You have a privileged Vault token.

Environment
```bash
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<your-root-or-privileged-token>"
```

Enable Database engine
```bash
vault secrets enable database
```

Configure Postgres connection
```bash
vault write database/config/vault \
  plugin_name="postgresql-database-plugin" \
  allowed_roles="readonly" \
  connection_url="postgresql://{{username}}:{{password}}@postgres:5432/vault?sslmode=disable" \
  username="vault" \
  password="vault"
```

Create a role that generates read-only users
```bash
vault write database/roles/readonly \
  db_name="vault" \
  creation_statements="CREATE ROLE \"{{name}}\" WITH LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; \
    GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";" \
  default_ttl="1h" \
  max_ttl="24h"
```

Generate dynamic credentials
```bash
vault read database/creds/readonly
# Output includes username, password, and lease_id
```

Test the credentials (optional from host with psql)
```bash
psql -h localhost -U <username> -d vault
```

Observe and manage leases
```bash
# Look up lease details (replace <lease_id>)
vault lease lookup <lease_id>

# Renew the lease (up to role max_ttl)
vault lease renew <lease_id>

# Revoke the lease immediately
vault lease revoke <lease_id>
```

Rotate the root credentials used by Vault (optional)
```bash
vault write -f database/rotate-root/postgres
```

Cleanup (optional)
```bash
vault delete database/roles/readonly
vault delete database/config/postgres
vault secrets disable database
```

Troubleshooting
- If Vault cannot reach Postgres, ensure both services are up and in the same network and that the host `postgres` resolves from the Vault container.
- Check database engine logs via Vault logs if available.


