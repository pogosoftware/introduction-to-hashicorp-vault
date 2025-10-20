# Tokens: Service, Batch, Orphan, Root; TTLs, Renew, Revoke

This demo shows creating tokens of different types, inspecting TTLs, renewing, and revoking, using Vault CLI only.

Prerequisites
- Vault is running; you’re logged in with a privileged token.

Environment
```bash
export VAULT_ADDR="http://127.0.0.1:8200"
export VAULT_TOKEN="<your-root-or-privileged-token>"
```

Check default and max token TTLs
```bash
vault read sys/mounts/auth/token/tune
```

Service token (default type)
```bash
vault token create -policy=default -ttl=30m
# Copy value as SERVICE_TOKEN
vault token lookup <SERVICE_TOKEN>
vault token renew <SERVICE_TOKEN>
vault token renew -increment=30m <SERVICE_TOKEN>
vault token revoke <SERVICE_TOKEN>
```

Batch token (non-renewable, lightweight)
```bash
vault token create -type=batch -policy=default -ttl=15m
# Copy value as BATCH_TOKEN
vault token lookup <BATCH_TOKEN>         # renewable=false
vault token renew <BATCH_TOKEN>          # expect failure: not renewable
vault token revoke <BATCH_TOKEN>
```

Orphan token (no parent, independent lifecycle)
```bash
vault token create -orphan -policy=default -ttl=1h
# Copy value as ORPHAN_TOKEN
vault token lookup <ORPHAN_TOKEN>
vault token revoke <ORPHAN_TOKEN>
```

Root-equivalent token (policy=root)
```bash
vault token create -orphan -policy=root -ttl=1h
# Copy value as ROOT_LIKE_TOKEN (full privileges)
vault token lookup <ROOT_LIKE_TOKEN>
vault token revoke <ROOT_LIKE_TOKEN>
```

Self revoke (current token)
```bash
# WARNING: This revokes the token you're currently using.
# vault token revoke -self
```


