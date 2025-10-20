# Userpass Auth, KV v2 `db`, Policies with `*` and `+`

This demo enables `userpass`, sets up KV v2 secrets under `db/`, and applies policies:
- `bob`: read/write to all `db/*` secrets.
- `alice`: read-only to first-level `db/+/credentials` secrets (e.g., `dev/credentials`, `qa/credentials`).

Prerequisites
- Vault running; you have a privileged token.

Environment
```bash
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<your-root-or-privileged-token>"
```

Enable userpass auth
```bash
vault auth enable userpass
```

Enable kv v2 at path `db`
```bash
vault secrets enable -version=2 -path=db kv
```

Seed secrets
```bash
vault kv put db/dev/credentials username="devuser" password="devpass"
vault kv put db/qa/credentials  username="qauser"  password="qapass"
vault kv put db/root_credentials username="root" password="supersecret"
```

Policies
- KV v2 note: data endpoints are under `db/data/...` and metadata under `db/metadata/...`.

`bob` policy (read/write/list everything under `db/*`)
```bash
vault policy write bob - <<'HCL'
# Allow list on all metadata
path "db/metadata/*" {
  capabilities = ["list", "read"]
}

# Allow read/write/delete on all data
path "db/data/*" {
  capabilities = ["create", "update", "read", "delete"]
}
HCL
```

`alice` policy (read-only `db/+/credentials` where `+` matches a single path segment)
```bash
vault policy write alice - <<'HCL'
# Allow read of credentials one level below root (e.g., dev/credentials, qa/credentials)
path "db/data/+/credentials" {
  capabilities = ["read"]
}

# Optional: allow list/read metadata to discover subpaths
path "db/metadata" {
  capabilities = ["read"]
}
path "db/metadata/*" {
  capabilities = ["list", "read"]
}
HCL
```

Create users
```bash
vault write auth/userpass/users/bob   password="bobpass"   policies="bob"
vault write auth/userpass/users/alice password="alicepass" policies="alice"
```

Test with bob (read/write anywhere under db)
```bash
vault login -method=userpass username="bob" password="bobpass"
vault kv put db/dev/credentials username="devuser2" password="newpass"
vault kv get db/qa/credentials
```

Test with alice (read-only dev/credentials and qa/credentials; cannot write)
```bash
vault login -method=userpass username="alice" password="alicepass"
vault kv get db/dev/credentials
vault kv get db/qa/credentials
vault kv put db/dev/credentials username="should-fail" password="nope"   # expect permission denied
```

Explaining `*` vs `+` in paths (policy globbing)
- `*` matches zero or more path segments, recursively.
- `+` matches exactly one path segment.

Examples referencing above policies
- `db/data/*` allows operations on any nested path under `db`.
- `db/data/+/credentials` allows reading only the `credentials` key under exactly-one-level subpaths (e.g., `dev/credentials`, not `dev/app/credentials`).


