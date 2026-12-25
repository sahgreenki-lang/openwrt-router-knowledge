# GL-BE6500 Router - KI Enterprise Command Reference

## Authentication
- **Username**: root
- **Password**: <REDACTED>
- **IP**: 192.168.8.1
- **Web UI**: https://192.168.8.1:8443/cgi-bin/luci/

## System Commands
| Command | Description |
|---------|-------------|
| `uname -a` | System information |
| `cat /etc/openwrt_release` | OpenWRT version |
| `free` | Memory usage |
| `df -h` | Disk usage |
| `glinfo` | GL.iNet router info |
| `logread` | System logs |
| `dmesg` | Kernel messages |

## Network Commands
| Command | Description |
|---------|-------------|
| `ip addr show` | Interface addresses |
| `ip link show` | Interface status |
| `brctl show` | Bridge configuration |
| `uci show network` | Network config |
| `uci show wireless` | Wireless config |
| `wifi status` | WiFi status |
| `wifi detect` | Detect WiFi hardware |

## Wireless Commands
| Command | Description |
|---------|-------------|
| `iw dev` | Wireless devices |
| `iwinfo` | Wireless info |
| `ubus call network.wireless status` | Wireless via ubus |
| `wifi down/up` | Disable/enable WiFi |

## Package Management
| Command | Description |
|---------|-------------|
| `opkg update` | Update packages |
| `opkg list-installed` | List installed |
| `opkg install <pkg>` | Install package |
| `opkg remove <pkg>` | Remove package |

## Service Management
| Command | Description |
|---------|-------------|
| `/etc/init.d/<service> start/stop/restart` | Control services |
| `ps` | Running processes |
| `top` | Process view |

## KISWARM Check Commands
```bash
# KISWARM service
/etc/init.d/kiswarm status 2>/dev/null

# Mesh interfaces
iw dev | grep mesh

# Custom binaries
ls -la /usr/bin/ | grep -E "(ki|swarm|hermes)"

# Configuration
uci show kiswarm 2>/dev/null
cat /etc/config/kiswarm 2>/dev/null
```
