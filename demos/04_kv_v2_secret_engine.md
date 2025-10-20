# Demo 4: Enable KV v2 Secret Engine with Versioning

## Description
This demo demonstrates how to enable and use the Key-Value version 2 (KV v2) secret engine in HashiCorp Vault. KV v2 provides versioning capabilities, allowing you to track and restore previous versions of secrets.

## Prerequisites
- Vault server running and unsealed
- Vault CLI installed
- Authentication token with appropriate permissions
- VAULT_ADDR and VAULT_TOKEN environment variables set

## Understanding KV v2
- **KV v1**: Simple key-value storage, no versioning
- **KV v2**: Adds versioning, soft deletes, and metadata
- Each secret can have multiple versions
- Old versions can be retrieved or restored
- Deleted versions can be undeleted (unless permanently destroyed)

## Step-by-Step Instructions

### Step 1: Verify Authentication
Ensure you're authenticated to Vault:
```bash
vault token lookup
```

### Step 2: Enable KV v2 Secret Engine
Enable KV v2 at the path `kv`:
```bash
vault secrets enable -version=2 kv
```

Expected output:
```
Success! Enabled the kv secrets engine at: kv/
```

### Step 3: Verify the Secret Engine
List all enabled secret engines:
```bash
vault secrets list
```

You should see `kv/` in the list with type `kv`:
```
Path          Type         Description
----          ----         -----------
cubbyhole/    cubbyhole    per-token private secret storage
identity/     identity     identity store
kv/           kv           n/a
sys/          system       system endpoints used for control, policy and debugging
```

Get detailed information about the KV engine:
```bash
vault secrets list -detailed
```

## Working with Secrets

### Step 4: Add a Secret (Version 1)
Create your first secret with multiple key-value pairs:
```bash
vault kv put kv/my-app/config \
  username="admin" \
  password="supersecret123" \
  api_key="abc-def-ghi"
```

Expected output:
```
====== Secret Path ======
kv/data/my-app/config

======= Metadata =======
Key                Value
---                -----
created_time       2024-10-17T10:30:00.123456Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            1
```

### Step 5: List Secrets
List secrets at the root of `kv/`:
```bash
vault kv list kv/
```

Output:
```
Keys
----
my-app/
```

List secrets in the `my-app/` directory:
```bash
vault kv list kv/my-app
```

Output:
```
Keys
----
config
```

### Step 6: Read the Secret
Read the current version of the secret:
```bash
vault kv get kv/my-app/config
```

Expected output:
```
====== Secret Path ======
kv/data/my-app/config

======= Metadata =======
Key                Value
---                -----
created_time       2024-10-17T10:30:00.123456Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            1

====== Data ======
Key         Value
---         -----
api_key     abc-def-ghi
password    supersecret123
username    admin
```

### Step 7: Get Secret in JSON Format
Get the secret in JSON format for parsing:
```bash
vault kv get -format=json kv/my-app/config
```

Get only the data field:
```bash
vault kv get -field=password kv/my-app/config
```

Output:
```
supersecret123
```

### Step 8: Update the Secret (Version 2)
Update the secret with new values:
```bash
vault kv put kv/my-app/config \
  username="admin" \
  password="newsecret456" \
  api_key="xyz-uvw-rst" \
  database_url="postgres://localhost:5432/mydb"
```

Expected output:
```
======= Metadata =======
Key                Value
---                -----
created_time       2024-10-17T10:35:00.789012Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            2
```

Notice the version is now `2`.

### Step 9: Create Another Secret
Add another secret for demonstration:
```bash
vault kv put kv/my-app/db \
  host="localhost" \
  port="5432" \
  database="myapp"
```

### Step 10: Update the Secret Again (Version 3)
Make another update:
```bash
vault kv put kv/my-app/config \
  username="superadmin" \
  password="anothersecret789" \
  api_key="xyz-uvw-rst" \
  database_url="postgres://db.example.com:5432/mydb"
```

Version is now `3`.

## Working with Versions

### Step 11: Show Secret Metadata
Get metadata showing all versions:
```bash
vault kv metadata get kv/my-app/config
```

Expected output:
```
========== Metadata ==========
Key                     Value
---                     -----
cas_required            false
created_time            2024-10-17T10:30:00.123456Z
current_version         3
custom_metadata         <nil>
delete_version_after    0s
max_versions            0
oldest_version          0
updated_time            2024-10-17T10:40:00.345678Z

====== Version 1 ======
Key              Value
---              -----
created_time     2024-10-17T10:30:00.123456Z
deletion_time    n/a
destroyed        false

====== Version 2 ======
Key              Value
---              -----
created_time     2024-10-17T10:35:00.789012Z
deletion_time    n/a
destroyed        false

====== Version 3 ======
Key              Value
---              -----
created_time     2024-10-17T10:40:00.345678Z
deletion_time    n/a
destroyed        false
```

### Step 12: Count Versions
Count how many versions exist:
```bash
vault kv metadata get kv/my-app/config | grep "current_version"
```

Or use JSON format:
```bash
vault kv metadata get -format=json kv/my-app/config | jq -r '.current_version'
```

Output:
```
3
```

### Step 13: Read a Specific Version
Read version 1 of the secret:
```bash
vault kv get -version=1 kv/my-app/config
```

Read version 2:
```bash
vault kv get -version=2 kv/my-app/config
```

Compare the differences between versions.

### Step 14: Show All Versions
Get all versions in JSON format:
```bash
vault kv get -format=json kv/my-app/config | jq '.data.metadata'
```

## Deleting Secrets

### Step 15: Soft Delete a Secret Version
Delete version 2 (soft delete):
```bash
vault kv delete -versions=2 kv/my-app/config
```

Expected output:
```
Success! Data deleted (if it existed) at: kv/data/my-app/config
```

### Step 16: Verify Deletion
Try to read version 2:
```bash
vault kv get -version=2 kv/my-app/config
```

You'll see:
```
====== Secret Path ======
kv/data/my-app/config

======= Metadata =======
Key                Value
---                -----
created_time       2024-10-17T10:35:00.789012Z
custom_metadata    <nil>
deletion_time      2024-10-17T10:45:00.567890Z
destroyed          false
version            2
```

Notice `deletion_time` is set and no data is shown.

### Step 17: Check Metadata After Deletion
Check metadata to see the deleted version:
```bash
vault kv metadata get kv/my-app/config
```

Version 2 will show a `deletion_time`.

### Step 18: Undelete a Version
Restore the deleted version 2:
```bash
vault kv undelete -versions=2 kv/my-app/config
```

Expected output:
```
Success! Data written to: kv/undelete/my-app/config
```

### Step 19: Verify Undelete
Read version 2 again:
```bash
vault kv get -version=2 kv/my-app/config
```

The secret data should now be visible again, and `deletion_time` should be `n/a`.

## Reverting to a Previous Version

### Step 20: Revert to a Specific Version
To "revert" to version 1, you need to read version 1 and write it as a new version:

First, get version 1 data:
```bash
vault kv get -version=1 -format=json kv/my-app/config | jq -r '.data.data'
```

Then write it back (this creates version 4):
```bash
vault kv put kv/my-app/config \
  username="admin" \
  password="supersecret123" \
  api_key="abc-def-ghi"
```

### Step 21: Alternative - Rollback Command
Use the rollback command to revert to a specific version:
```bash
vault kv rollback -version=1 kv/my-app/config
```

Expected output:
```
Key                Value
---                -----
created_time       2024-10-17T10:50:00.123456Z
custom_metadata    <nil>
deletion_time      n/a
destroyed          false
version            5
```

This creates a new version (5) with the data from version 1.

### Step 22: Verify Rollback
Read the current version:
```bash
vault kv get kv/my-app/config
```

The data should match version 1, but the version number will be higher (5).

## Advanced Operations

### Step 23: Delete Latest Version
Delete the current (latest) version:
```bash
vault kv delete kv/my-app/config
```

This deletes the latest version (soft delete).

### Step 24: Delete Multiple Versions
Delete multiple versions at once:
```bash
vault kv delete -versions=1,3 kv/my-app/config
```

### Step 25: Permanently Destroy Versions
Permanently destroy versions (cannot be undeleted):
```bash
vault kv destroy -versions=2 kv/my-app/config
```

Expected output:
```
Success! Data written to: kv/destroy/my-app/config
```

### Step 26: Verify Destroyed Version
Check metadata:
```bash
vault kv metadata get kv/my-app/config
```

Version 2 will show `destroyed: true` and cannot be recovered.

### Step 27: Delete All Versions and Metadata
Delete the entire secret path with all versions:
```bash
vault kv metadata delete kv/my-app/config
```

This removes all versions and metadata permanently.

## Configuration Options

### Step 28: Set Maximum Versions
Limit the number of versions stored:
```bash
vault kv metadata put -max-versions=5 kv/my-app/db
```

Now only the 5 most recent versions will be kept. Older versions are automatically deleted.

### Step 29: Set Auto-Delete
Configure automatic deletion after a time period:
```bash
vault kv metadata put -delete-version-after=1h kv/my-app/db
```

Versions will be automatically deleted 1 hour after creation.

### Step 30: Require Check-and-Set
Enable Check-and-Set (CAS) for concurrent write protection:
```bash
vault kv metadata put -cas-required=true kv/my-app/db
```

Now all writes must include the correct version number:
```bash
vault kv put -cas=1 kv/my-app/db \
  host="localhost" \
  port="5432" \
  database="newdb"
```

## Summary Commands

### List All Secrets
```bash
vault kv list kv/
vault kv list kv/my-app
```

### Get Secret Metadata
```bash
vault kv metadata get kv/my-app/config
```

### Get Specific Version
```bash
vault kv get -version=2 kv/my-app/config
```

### Delete Version (Soft)
```bash
vault kv delete -versions=2 kv/my-app/config
```

### Undelete Version
```bash
vault kv undelete -versions=2 kv/my-app/config
```

### Destroy Version (Permanent)
```bash
vault kv destroy -versions=2 kv/my-app/config
```

### Rollback to Version
```bash
vault kv rollback -version=1 kv/my-app/config
```

## Summary
You have successfully:
- ✅ Enabled KV v2 secret engine
- ✅ Created and listed secrets
- ✅ Updated secrets creating multiple versions
- ✅ Viewed secret metadata and version information
- ✅ Read specific versions of secrets
- ✅ Soft deleted and undeleted versions
- ✅ Reverted secrets to previous versions
- ✅ Permanently destroyed versions
- ✅ Configured versioning options

## Key Takeaways
- KV v2 provides automatic versioning of secrets
- Each update creates a new version
- Old versions remain accessible
- Soft delete allows recovery with undelete
- Destroy permanently removes versions
- Rollback creates a new version with old data
- Metadata tracks all version history
- Configuration options control retention and CAS

## Best Practices
1. **Use KV v2 for important secrets** that may need rollback
2. **Set max-versions** to limit storage usage
3. **Use delete-version-after** for temporary secrets
4. **Enable CAS** for secrets updated by multiple clients
5. **Regular audits** of secret versions and access
6. **Document rollback procedures** for your team
7. **Test restore process** regularly

