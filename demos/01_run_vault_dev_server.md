# Demo 1: Run Vault as a Dev Server Locally

## Description
This demo shows how to run HashiCorp Vault in development mode on your local machine. Dev mode is useful for testing and development purposes. It runs entirely in-memory and starts unsealed with a single unseal key.

⚠️ **Warning**: Dev mode should NEVER be used in production. All data is stored in memory and will be lost when the server is stopped.

## Prerequisites
- HashiCorp Vault installed on your system
- Terminal/Command line access

## Step-by-Step Instructions

### Step 1: Verify Vault Installation
Check that Vault is installed correctly:
```bash
vault version
```

Expected output should show the installed Vault version.

### Step 2: Start Vault in Dev Mode
Start the Vault dev server:
```bash
vault server -dev -dev-root-token-id=root
```

You should see output similar to:
```
==> Vault server configuration:

             Api Address: http://127.0.0.1:8200
                     Cgo: disabled
         Cluster Address: https://127.0.0.1:8201
              Go Version: go1.21.0
              Listener 1: tcp (addr: "127.0.0.1:8200", cluster address: "127.0.0.1:8201", max_request_duration: "1m30s", max_request_size: "33554432", tls: "disabled")
               Log Level: info
                   Mlock: supported: false, enabled: false
           Recovery Mode: false
                 Storage: inmem
                 Version: Vault v1.15.0
```

**Important**: Note the following from the output:
- Root Token (you'll need this for authentication)
- Unseal Key (dev mode is already unsealed)
- API Address (default: http://127.0.0.1:8200)

### Step 3: Open a New Terminal
Keep the first terminal running with Vault server. Open a new terminal for running Vault commands.

### Step 4: Set Environment Variables
In the new terminal, set the Vault address:
```bash
export VAULT_ADDR='http://127.0.0.1:8200'
```

Set the root token (replace with your actual token from Step 2):
```bash
export VAULT_TOKEN='<your-root-token>'
```

### Step 5: Verify Vault Status
Check the status of your Vault server:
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
Total Shares    1
Threshold       1
Version         1.15.0
Storage Type    inmem
Cluster Name    vault-cluster-xxxxx
Cluster ID      xxxxx-xxxx-xxxx-xxxx-xxxxx
HA Enabled      false
```

### Step 6: Test Basic Operations
Write a test secret:
```bash
vault kv put secret/hello foo=world
```

Read the secret back:
```bash
vault kv get secret/hello
```

### Step 7: Explore Vault UI (Optional)
Open your web browser and navigate to:
```
http://127.0.0.1:8200/ui
```

Login with the root token from Step 2.

### Step 8: Stop the Vault Server
To stop the Vault server, go back to the first terminal and press `Ctrl+C`.

## Summary
You have successfully:
- ✅ Started Vault in dev mode
- ✅ Configured environment variables
- ✅ Verified Vault status
- ✅ Performed basic secret operations
- ✅ Accessed the Vault UI

## Key Takeaways
- Dev mode is for development/testing only
- The server runs unsealed by default
- All data is stored in memory
- Root token provides full access to Vault
- Data is lost when the server stops

