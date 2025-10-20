# Demo 2: Run Vault as a Service

## Description
This demo demonstrates how to run HashiCorp Vault as a system service with proper configuration. This setup is suitable for production-like environments where Vault needs to persist data and run continuously.

## Prerequisites
- HashiCorp Vault installed on your system
- Root/sudo access to create system services
- A directory for Vault data storage
- Basic understanding of systemd (Linux) or launchd (macOS)

## Step-by-Step Instructions

### Step 1: Create Vault Configuration Directory
Create a directory for Vault configuration:
```bash
sudo mkdir -p /etc/vault.d
sudo chmod 700 /etc/vault.d
```

### Step 2: Create Vault Data Directory
Create a directory for Vault data storage:
```bash
sudo mkdir -p /opt/vault/data
sudo chmod 700 /opt/vault/data
```

### Step 3: Create Vault Configuration File
Create a configuration file at `/etc/vault.d/vault.hcl`:

```bash
sudo tee /etc/vault.d/vault.hcl > /dev/null <<EOF
# Storage configuration - file backend for this demo
storage "file" {
  path = "/opt/vault/data"
}

# HTTP listener
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = 1
}

# API address
api_addr = "http://127.0.0.1:8200"

# Cluster address
cluster_addr = "https://127.0.0.1:8201"

# UI
ui = true

# Disable mlock warning for demo purposes
disable_mlock = true

# Log level
log_level = "Info"
EOF
```

### Step 4: Verify Configuration File
Check the configuration file:
```bash
sudo cat /etc/vault.d/vault.hcl
```

Validate the configuration:
```bash
vault server -config=/etc/vault.d/vault.hcl -verify-only
```

### Step 5: Create Systemd Service (Linux)

Create a systemd service file at `/etc/systemd/system/vault.service`:

```bash
sudo tee /etc/systemd/system/vault.service > /dev/null <<EOF
[Unit]
Description=HashiCorp Vault - A tool for managing secrets
Documentation=https://www.vaultproject.io/docs/
Requires=network-online.target
After=network-online.target
ConditionFileNotEmpty=/etc/vault.d/vault.hcl

[Service]
Type=notify
User=root
Group=root
ProtectSystem=full
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
SecureBits=keep-caps
AmbientCapabilities=CAP_IPC_LOCK
CapabilityBoundingSet=CAP_SYSLOG CAP_IPC_LOCK
NoNewPrivileges=yes
ExecStart=/usr/local/bin/vault server -config=/etc/vault.d/vault.hcl
ExecReload=/bin/kill --signal HUP \$MAINPID
KillMode=process
KillSignal=SIGINT
Restart=on-failure
RestartSec=5
TimeoutStopSec=30
LimitNOFILE=65536
LimitMEMLOCK=infinity

[Install]
WantedBy=multi-user.target
EOF
```

### Step 6: Reload Systemd and Enable Service (Linux)

Reload systemd daemon:
```bash
sudo systemctl daemon-reload
```

Enable Vault service to start on boot:
```bash
sudo systemctl enable vault
```

Start the Vault service:
```bash
sudo systemctl start vault
```

### Step 7: Verify Service Status
```bash
sudo systemctl status vault
```

Check if Vault is listening:
```bash
curl http://127.0.0.1:8200/v1/sys/health
```

### Step 8: Set Environment Variables
Set the Vault address for CLI operations:
```bash
export VAULT_ADDR='http://127.0.0.1:8200'
```

### Step 9: Check Vault Status
Check the Vault status (it should be sealed and uninitialized):
```bash
vault status
```

Expected output:
```
Key                Value
---                -----
Seal Type          shamir
Initialized        false
Sealed             true
...
```

### Step 10: Manage the Service

**Start the service:**
```bash
sudo systemctl start vault
```

**Stop the service:**
```bash
sudo systemctl stop vault
```

**Restart the service:**
```bash
sudo systemctl restart vault
```

**View logs:**
```bash
sudo journalctl -u vault -f
```

## Configuration File Explanation

### Storage Backend
```hcl
storage "file" {
  path = "/opt/vault/data"
}
```
- Uses file-based storage (not recommended for production clustering)
- Data persists between restarts

### Listener
```hcl
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = 1
}
```
- Listens on all interfaces on port 8200
- TLS disabled for demo (should be enabled in production)

### API and Cluster Addresses
```hcl
api_addr = "http://127.0.0.1:8200"
cluster_addr = "https://127.0.0.1:8201"
```
- API address for client communication
- Cluster address for Vault node communication

### UI
```hcl
ui = true
```
- Enables web UI at http://127.0.0.1:8200/ui

## Summary
You have successfully:
- ✅ Created Vault configuration files
- ✅ Set up Vault data directory
- ✅ Created a system service definition
- ✅ Started Vault as a service
- ✅ Verified the service is running

## Next Steps
- Initialize the Vault (see Demo 3)
- Configure TLS for production use
- Consider using Consul or integrated storage for clustering
- Set up proper user permissions and security

## Key Takeaways
- Vault can run as a system service for production use
- Configuration files define storage, listeners, and other settings
- Service management varies by operating system
- Data persists between restarts with file storage backend
- Vault starts sealed and uninitialized by default

