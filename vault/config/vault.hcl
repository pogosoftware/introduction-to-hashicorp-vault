# Vault Server Configuration File

# Storage backend configuration
# Using integrated storage (Raft) for production-like setup
# storage "raft" {
#   path    = "/vault/data"
#   node_id = "vault-node-1"
# }
storage "file" {
  path = "/vault/data"
}

# HTTP listener configuration
listener "tcp" {
  address       = "0.0.0.0:8200"
  tls_disable   = 1
}

# Enable the Vault UI
ui = true

# Disable memory locking (can be enabled in production with proper permissions)
disable_mlock = true


# Log level: trace, debug, info, warn, error
log_level = "info"

# Log format: standard or json
log_format = "standard"

# Maximum request duration
max_lease_ttl = "768h"

# Default lease TTL
default_lease_ttl = "768h"
