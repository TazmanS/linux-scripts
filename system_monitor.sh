#!/bin/bash

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

send_alert() {
    echo "$(tput setaf 1)ALERT: $1 usage exceeded threshold! Current value: $2%$(tput sgr0)"
}

while true; do
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
    cpu_usage=${cpu_usage%.*}
    echo "Current CPU usage: $cpu_usage%"

    if ((cpu_usage >= CPU_THRESHOLD)); then
        send_alert "CPU" "$cpu_usage"
    fi

    memory_usage=$(free | awk '/Mem/ {printf("%3.1f", ($3/$2) * 100)}')
    echo "Current memory usage: $memory_usage%"
    memory_usage=${memory_usage%.*}
    if((memory_usage >= MEMORY_THRESHOLD)); then
        send_alert "Memory" "$memory_usage"
    fi

    disk_usage=$(df -h / | awk '/\// {print $(NF -1)}')
    disk_usage=${disk_usage%?}
    echo "Current disk usage: $disk_usage%"

    if ((disk_usage >= DISK_THRESHOLD)); then
        send_alert "Disk" "$disk_usage"
    fi

    clear
    echo "Resource Usage:"
    echo "CPU: $cpu_usage%"
    echo "Memory: $memory_usage%"
    echo "Disk: $disk_usage%"

    echo "$(date '+%Y-%m-%d %H:%M:%S') CPU: $cpu_usage% Memory: $memory_usage% Disk: $disk_usage%" >> resource_usage.log

    sleep 2

done
