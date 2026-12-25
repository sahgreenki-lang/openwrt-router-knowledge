# GL-BE6500 - API and Programmatic Access

## LuCI RPC API

### Authentication
```bash
# Get session token via curl
curl -k -c /tmp/cookies -b /tmp/cookies \
  -X POST -d "luci_username=root&luci_password=<REDACTED>" \
  https://192.168.8.1:8443/cgi-bin/luci
```

### UBUS Calls
Endpoint: `https://192.168.8.1:8443/ubus/`

JSON-RPC format:
```json
{
  "id": 1,
  "method": "call",
  "params": ["<token>", "<module>", "<function>", {}]
}
```

Available modules:
- `network.wireless` - Wireless configuration
- `network.interfaces` - Network interfaces  
- `system.info` - System information
- `system.board` - Board information

## SSH Access for Automation

### Commands for KISWARM Integration
```bash
# Wireless status
ssh root@192.168.8.1 "iw dev; uci show wireless"

# Network status  
ssh root@192.168.8.1 "ip addr show; ubus call network.interfaces"

# Mesh check
ssh root@192.168.8.1 "iw dev | grep -i mesh"

# Run commands
ssh root@192.168.8.1 "<command>"
```

### SSH Key Setup (Recommended)
```bash
# Generate key on admin machine
ssh-keygen -t ed25519 -f ~/.ssh/gl-be6500-key

# Install public key on router
ssh root@192.168.8.1 "mkdir -p /etc/dropbear; cat >> /etc/dropbear/authorized_keys"
```

## KISWARM Router Integration Points

### Expected Files/Services
- `/usr/bin/kiswarm-agent` - Main agent binary
- `/etc/init.d/kiswarm` - Init script
- `/etc/config/kiswarm` - Configuration file

### Check Commands
```bash
# Via SSH:
ls -la /usr/bin/ | grep ki
ls -la /etc/init.d/ | grep ki
opkg list-installed | grep -i swarm
ps | grep -E "(kiswarm|mesh|node)"
```
