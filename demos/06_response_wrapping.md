# Response Wrapping: Cubbyhole and KV v2

This demo shows two response-wrapping scenarios using the Vault CLI only:
- A: Put a secret into `cubbyhole` and retrieve it via response wrapping.
- B: Wrap a read of an existing secret in `kv v2` mounted at `db`.

Prerequisites
- Vault server is running, initialized, and unsealed.
- You have a privileged token (root or equivalent).
- Ubuntu shell with `vault` CLI available.

Environment
```bash
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<your-root-or-privileged-token>"
```

Notes
- Response wrapping produces a single-use token that expires after its TTL.
- Unwrap happens against the currently authenticated identity; you can also unwrap by passing the wrapping token explicitly.

Scenario A) Cubbyhole + Response Wrapping
1) Write a secret to cubbyhole
```bash
vault write cubbyhole/mysecret password="p@ssw0rd" note="stored in cubbyhole"
```

2) Request a wrapped read of that secret (copy the wrapping_token from output)
```bash
vault read -wrap-ttl=60s cubbyhole/mysecret
# Copy the value of "wrapping_token"
```

3) Unwrap to retrieve the secret (single-use, TTL-limited)
```bash
# Option 1: use current token context (you will be prompted if CLI needs it)
vault unwrap

# Option 2: pass the wrapping token directly
# vault unwrap <wrapping_token>
```

4) Verify single-use behavior
```bash
vault unwrap <same_wrapping_token>
# Expect an error: wrapping token already used or expired
```

Scenario B) KV v2 (db) + Response Wrapping
If the `db` kv v2 engine is not mounted, mount it now:
```bash
vault secrets enable -version=2 -path=db kv
```

1) Create an example secret (if not present)
```bash
vault kv put db/dev/credentials username="devuser" password="devpass"
```

2) Wrap a read of the secret
```bash
vault kv get -wrap-ttl=60s db/dev/credentials
# Copy the "wrapping_token" from the output
```

3) Unwrap to get the credentials
```bash
vault unwrap
# Or: vault unwrap <wrapping_token>
```

Cleanup (optional)
```bash
vault delete cubbyhole/mysecret

# For kv v2, the delete endpoint is version-aware; to remove current data version:
vault kv delete db/dev/credentials
```


