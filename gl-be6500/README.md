# GL.iNet BE6500 Router - KI Enterprise Administration Documentation

## Overview
- **Model**: GL-BE6500 (BadWolf Series)
- **Firmware**: OpenWRT 23.05-SNAPSHOT
- **LuCI Version**: git-26.149.26518-b3c9e26
- **IP Address**: 192.168.8.1

## Access Methods

### 1. Web Interface (LuCI)
```
URL: https://192.168.8.1:8443/cgi-bin/luci/
Username: root
Password: <REDACTED>
```

### 2. SSH Access
```bash
ssh root@192.168.8.1
# Default password: <REDACTED>
```

## Network Services (Nmap Scan)
- Port 22/tcp: SSH (open)
- Port 80/tcp: HTTP (open)  
- Port 443/tcp: HTTPS (open)
- Port 8443/tcp: HTTPS LuCI (open)

## Initial Router Configuration

### System Information
```bash
# Via SSH:
cat /etc/openwrt_release
uname -a
free
df -h
```

### Wireless Configuration
```bash
# Current wireless status:
uci show wireless
iw dev
cat /etc/config/wireless

# Wireless interfaces:
wifi detect
```

### Network Interfaces
```bash
ip addr show
ip link show
brctl show
uci show network
```

## GL.iNet Specific Commands
```bash
glinfo                    # Display GL.iNet router info
firstboot && reboot       # Factory reset
glconfig show             # GL.iNet config
/etc/init.d/gl-kiswarm restart  # Restart KISWARM service (if installed)
```

## OpenWRT Package Management
```bash
opkg update                    # Update package lists
opkg list-installed           # List installed packages
opkg install <package>        # Install package
opkg remove <package>         # Remove package
```

## KISWARM Integration Points

### Check for KISWARM Components
```bash
# Via SSH:
ps | grep -E "(ki|swarm|hermes)"
ls -la /usr/bin/ | grep -i ki
ls -la /etc/init.d/ | grep -i ki
find /etc -name "*ki*" -o -name "*swarm*" 2>/dev/null
cat /etc/config/kiswarm 2>/dev/null
```

### Configuration Files
- `/etc/config/wireless` - Wireless settings
- `/etc/config/network` - Network configuration
- `/etc/config/kiswarm` - KISWARM specific config (if exists)
- `/etc/init.d/` - Init scripts

## UBUS API Access

### Wireless Status via UBUS
```bash
ubus call network.wireless status
ubus call network.interfaces
ubus call system.info
```

### LuCI Session Token
- Session ID: `<REDACTED>`
- Token: <REDACTED>`

## Mesh Networking
```bash
# Check 802.11s mesh:
iw dev | grep mesh
ubus call network.mesh status
cat /etc/config/mesh 2>/dev/null
```

## Security Notes
- SSH access enabled on default port 22
- LuCI HTTPS on port 8443
- Default credentials should be changed

## Files Created
- This documentation: `~/Dokumente/GL-BE6500/README.md`

