# Demo 3: Initialize Vault Server

## Description
This demo walks through the process of initializing a new Vault server with 5 key shares and a threshold of 3. Initialization is a one-time operation that generates the master key and root token. The master key is split into key shares using Shamir's Secret Sharing algorithm.

## Prerequisites
- Vault server running (see Demo 2)
- Vault CLI installed
- VAULT_ADDR environment variable set
- Vault must be uninitialized (first time setup)

## Understanding Shamir's Secret Sharing
- **Key Shares**: The total number of key shares to split the master key into
- **Key Threshold**: The minimum number of key shares needed to reconstruct the master key
- In this demo: 5 shares generated, 3 required to unseal

## Step-by-Step Instructions

### Step 0: Run commands inside the Docker container (if applicable)
If your Vault server is running in a Docker container named `vault`, you can either open a shell in the container and run all commands there, or prefix each command with a one-off exec:

```bash
# Open an interactive shell in the container
docker exec -it vault sh
```

### Step 1: Verify Vault is Running
Check that Vault server is running and uninitialized:
```bash
vault status
```

Expected output should show:
```
Initialized        false
Sealed             true
```

### Step 2: Set Vault Address
Ensure the Vault address is set:
```bash
export VAULT_ADDR='http://127.0.0.1:8200'
```

### Step 3: Initialize Vault with Custom Parameters
Initialize Vault with 5 key shares and a threshold of 3:
```bash
vault operator init -key-shares=5 -key-threshold=3
```

### Step 4: Save the Output
The initialization will produce output similar to:
```
Unseal Key 1: AbCdEfGhIjKlMnOpQrStUvWxYz1234567890AbCdEf
Unseal Key 2: BcDeFgHiJkLmNoPqRsTuVwXyZ2345678901BcDeFg
Unseal Key 3: CdEfGhIjKlMnOpQrStUvWxYz3456789012CdEfGh
Unseal Key 4: DeFgHiJkLmNoPqRsTuVwXyZ4567890123DeFgHi
Unseal Key 5: EfGhIjKlMnOpQrStUvWxYz5678901234EfGhIj

Initial Root Token: hvs.AbCdEfGhIjKlMnOpQrStUvWx

Vault initialized with 5 key shares and a key threshold of 3. Please securely
distribute the key shares printed above. When the Vault is re-sealed,
restarted, or stopped, you must supply at least 3 of these keys to unseal it
before it can start servicing requests.

Vault does not store the generated root key. Without at least 3 keys to
reconstruct the root key, Vault will remain permanently sealed!

It is possible to generate new unseal keys, provided you have a quorum of
existing unseal keys shares. See "vault operator rekey" for more information.
```

**⚠️ CRITICAL**: Save these keys securely! You will need:
- At least 3 unseal keys to unseal Vault after restarts
- The root token for initial configuration


### Step 5: Verify Initialization Status
Check Vault status again:
```bash
vault status
```

Expected output:
```
Initialized        true
Sealed             true
Total Shares       5
Threshold          3
Unseal Progress    0/3
```

Note that:
- Initialized is now `true`
- Vault is still `sealed`
- Total Shares: 5
- Threshold: 3

### Step 6: Unseal Vault (First Key)
Provide the first unseal key:
```bash
vault operator unseal
```

When prompted, enter the first unseal key. Or provide it directly:
```bash
vault operator unseal <unseal-key-1>
```

Check progress:
```
Unseal Progress    1/3
```

### Step 7: Unseal Vault (Second Key)
Provide the second unseal key:
```bash
vault operator unseal <unseal-key-2>
```

Check progress:
```
Unseal Progress    2/3
```

### Step 8: Unseal Vault (Third Key)
Provide the third unseal key:
```bash
vault operator unseal <unseal-key-3>
```

After the third key, Vault should be unsealed:
```
Sealed             false
```

### Step 9: Verify Unsealed Status
Check the final status:
```bash
vault status
```

Expected output:
```
Key             Value
---             -----
Seal Type       shamir
Initialized     true
Sealed          false
Total Shares    5
Threshold       3
Version         1.15.0
...
```

### Step 10: Authenticate with Root Token
Set the root token as environment variable:
```bash
export VAULT_TOKEN='<your-root-token>'
```

Or login manually:
```bash
vault login
```

Enter the root token when prompted.

### Step 11: Verify Access
Test that you have access to Vault:
```bash
vault secrets list
```

You should see the default secret engines:
```
Path          Type         Description
----          ----         -----------
cubbyhole/    cubbyhole    per-token private secret storage
identity/     identity     identity store
sys/          system       system endpoints used for control, policy and debugging
```

## Alternative: Initialize with Output to File
You can initialize and save output directly to a file:
```bash
vault operator init \
  -key-shares=5 \
  -key-threshold=3 \
  -format=json > ~/vault-keys/init-output.json
```

Extract specific keys from JSON:
```bash
# Get unseal key 1
cat ~/vault-keys/init-output.json | jq -r '.unseal_keys_b64[0]'

# Get root token
cat ~/vault-keys/init-output.json | jq -r '.root_token'
```

## Testing Seal/Unseal Cycle

### Seal Vault
```bash
vault operator seal
```

### Check status (should be sealed)
```bash
vault status
```

### Unseal again with 3 keys
```bash
vault operator unseal <key-1>
vault operator unseal <key-2>
vault operator unseal <key-3>
```

## Understanding the Output

### Unseal Keys
- Generated using Shamir's Secret Sharing
- Each key is a Base64-encoded string
- No single key can unseal Vault alone
- Need threshold (3) keys to reconstruct master key

### Root Token
- Provides superuser access to Vault
- Should be revoked after initial setup
- Used for initial configuration and policy setup

### Seal Status
- **Sealed**: Vault cannot read encrypted data
- **Unsealed**: Vault can read and write encrypted data
- Vault seals automatically on restart

## Summary
You have successfully:
- ✅ Initialized Vault with 5 key shares
- ✅ Set threshold to 3 keys required
- ✅ Saved unseal keys securely
- ✅ Unsealed Vault using 3 keys
- ✅ Authenticated with root token
- ✅ Verified Vault access

## Key Takeaways
- Initialization is a one-time operation
- 5 key shares provide redundancy
- 3 key threshold balances security and availability
- Keys must be stored securely and separately
- Vault must be unsealed after every restart
- Root token should be protected and eventually revoked
- Lost keys = permanently sealed Vault!

## Security Best Practices
1. **Distribute keys**: Give each key to a different trusted person
2. **Secure storage**: Use password managers or HSMs
3. **Never store together**: Don't keep all keys in one location
4. **Revoke root token**: Create more restricted tokens for daily use
5. **Regular backups**: Back up Vault data regularly
6. **Document process**: Document who has which keys

