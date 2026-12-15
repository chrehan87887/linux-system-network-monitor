#!/bin/bash

# ==========================================
# LINUX SYSTEM & NETWORK MONITORING TOOL
# ==========================================

REPORT_DIR="reports"

# 1. CPU MONITORING
cpu_monitor() {
    echo "========== CPU MONITORING =========="

    read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle1=$((idle + iowait))

    sleep 1

    read cpu user nice system idle iowait irq softirq steal rest < /proc/stat
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle2=$((idle + iowait))

    total_diff=$((total2 - total1))
    idle_diff=$((idle2 - idle1))

    if [ "$total_diff" -gt 0 ]; then
        usage=$(awk "BEGIN {printf \"%.2f\", (1 - $idle_diff / $total_diff) * 100}")
        echo "CPU Usage: $usage%"
    else
        echo "CPU Usage: Unable to calculate"
    fi
}

# 2. RAM MONITORING
memory_monitor() {
    echo "========== RAM MONITORING =========="
    free -h
}

# 3. DISK MONITORING
disk_monitor() {
    echo "========== DISK MONITORING =========="
    df -h /
}

# 4. SYSTEM UPTIME
uptime_monitor() {
    echo "========== SYSTEM UPTIME =========="
    uptime -p
}

# 5. PROCESS MONITORING
process_monitor() {
    echo "========== TOP 5 PROCESSES =========="
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
}

# 6. NETWORK INFORMATION
network_monitor() {
    echo "========== NETWORK MONITORING =========="

    echo ""
    echo "Local IP Address:"
    hostname -I

    echo ""
    echo "Network Interfaces:"
    ip -br addr

    echo ""
    echo "Default Gateway:"
    gateway=$(ip route | awk '/default/ {print $3; exit}')

    if [ -n "$gateway" ]; then
        echo "$gateway"
    else
        echo "Gateway not found"
    fi

    echo ""
    echo "Internet Connectivity:"
    if ping -c 1 -W 2 8.8.8.8 > /dev/null 2>&1; then
        echo "Internet is Connected"
    else
        echo "Internet is Not Connected (or ping is blocked)"
    fi
}

# 7. PING TEST
ping_test() {
    target="${2:-8.8.8.8}"

    echo "========== PING TEST =========="
    echo "Testing: $target"
    ping -c 4 -W 2 "$target"
}

# 8. DNS CHECK
dns_check() {
    domain="${2:-google.com}"

    echo "========== DNS CHECK =========="
    echo "Checking domain: $domain"

    if getent hosts "$domain"; then
        echo "DNS Resolution Successful"
    else
        echo "DNS Resolution Failed"
    fi
}

# 9. NETWORK TRAFFIC
network_traffic() {
    echo "========== NETWORK TRAFFIC =========="

    interface=$(ip route | awk '/default/ {print $5; exit}')

    if [ -z "$interface" ]; then
        echo "No active default network interface found"
        return
    fi

    rx="/sys/class/net/$interface/statistics/rx_bytes"
    tx="/sys/class/net/$interface/statistics/tx_bytes"

    echo "Interface: $interface"
    echo "Total Data Received:"
    numfmt --to=iec "$(cat "$rx")"B

    echo "Total Data Sent:"
    numfmt --to=iec "$(cat "$tx")"B
}

# 10. GENERATE REPORTS
generate_report() {
    mkdir -p "$REPORT_DIR"

    timestamp=$(date +%Y%m%d_%H%M%S)
    system_file="$REPORT_DIR/system_report_$timestamp.txt"
    network_file="$REPORT_DIR/network_report_$timestamp.txt"

    {
        echo "LINUX SYSTEM MONITORING REPORT"
        echo "Date: $(date)"
        echo "================================"
        cpu_monitor
        echo ""
        memory_monitor
        echo ""
        disk_monitor
        echo ""
        uptime_monitor
        echo ""
        process_monitor
    } > "$system_file"

    {
        echo "NETWORK MONITORING REPORT"
        echo "Date: $(date)"
        echo "================================"
        network_monitor
        echo ""
        ping_test
        echo ""
        dns_check
        echo ""
        network_traffic
    } > "$network_file"

    echo "System report saved: $system_file"
    echo "Network report saved: $network_file"
}

# 11. COMPLETE MONITORING
show_all() {
    cpu_monitor
    echo ""
    memory_monitor
    echo ""
    disk_monitor
    echo ""
    uptime_monitor
    echo ""
    process_monitor
    echo ""
    network_monitor
    echo ""
    network_traffic
}

# 12. COMMAND SELECTION
case "$1" in
    cpu)       cpu_monitor ;;
    memory)    memory_monitor ;;
    disk)      disk_monitor ;;
    uptime)    uptime_monitor ;;
    processes) process_monitor ;;
    network)   network_monitor ;;
    ping)      ping_test "$@" ;;
    dns)       dns_check "$@" ;;
    traffic)   network_traffic ;;
    report)    generate_report ;;
    all)       show_all ;;
    help|"")
        echo "LINUX SYSTEM & NETWORK MONITORING TOOL"
        echo ""
        echo "Available Commands:"
        echo "cpu        - CPU monitoring"
        echo "memory     - RAM monitoring"
        echo "disk       - Disk monitoring"
        echo "uptime     - System uptime"
        echo "processes  - Running processes"
        echo "network    - Network information"
        echo "ping       - Ping test (default: 8.8.8.8)"
        echo "dns        - DNS resolution test (default: google.com)"
        echo "traffic    - Network traffic counters"
        echo "report     - Generate system and network reports"
        echo "all        - Complete monitoring"
        echo "help       - Show commands"
        ;;
    *)
        echo "Invalid command!"
        echo "Use: ./monitor.sh help"
        ;;
esac
