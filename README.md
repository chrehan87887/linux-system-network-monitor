# Linux System & Network Monitoring Tool

A medium-level Bash shell scripting project for Ubuntu that monitors important system and network information from the terminal.

**Course:** Operating Systems (CSC 355) – BSCS, Arid Agriculture University Rawalpindi (Barani Institute of Sciences, Burewala Campus)
**Submitted by:** M. Rehan (24-ARID-5015)

## Features

- CPU usage (read from `/proc/stat`)
- RAM and swap usage, disk usage, system uptime
- Top 5 processes by CPU usage
- Local IP, network interfaces, default gateway, internet connectivity
- Ping test and DNS resolution check
- Network traffic counters (received / sent bytes)
- Timestamped system and network reports saved in `reports/`

## Requirements

- Ubuntu Linux (or a VM) with Bash
- `iproute2`, `iputils-ping`, `procps`, `coreutils`, `awk`

## Usage

```bash
chmod +x monitor.sh
./monitor.sh help
```

| Command | Purpose |
| --- | --- |
| `cpu` | Show CPU usage percentage |
| `memory` | Show RAM and swap usage |
| `disk` | Show root disk usage |
| `uptime` | Show system uptime |
| `processes` | Top five processes by CPU usage |
| `network` | IP, interfaces, gateway and connectivity |
| `ping [host]` | Test reachability (default: 8.8.8.8) |
| `dns [domain]` | Check DNS resolution (default: google.com) |
| `traffic` | Cumulative received and sent bytes |
| `report` | Create system and network text reports |
| `all` | Run the main system and network checks |
| `help` | Display available commands |

Examples:

```bash
./monitor.sh cpu
./monitor.sh ping google.com
./monitor.sh dns google.com
./monitor.sh report
./monitor.sh all
```

## Notes

- CPU usage is an approximation over a one-second sample.
- Traffic values are cumulative since the interface came up, not live speed.
- Some networks block ping, so a failed ping does not always mean no internet.
