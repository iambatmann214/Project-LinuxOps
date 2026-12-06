#!/usr/bin/env bash

# Warning thresholds
CPU_WARNING_THRESHOLD=80
MEMORY_WARNING_THRESHOLD=80
DISK_WARNING_THRESHOLD=80


# Function 1: Display application header
print_header() {

    echo "========================================"
    echo "         LINUX SYSTEM HEALTH CHECK"
    echo "========================================"

}


# Function 2: Collect system information
collect_system_info() {

    HOSTNAME=$(hostname)

    CURRENT_TIME=$(date '+%Y-%m-%d %H:%M:%S')

    UPTIME=$(uptime -p)

    CPU_USAGE=$(LC_ALL=C top -bn1 | awk -F'[, ]+' '
        /Cpu\(s\)/ {
            for (i = 1; i <= NF; i++) {
                if ($i == "id") {
                    printf "%.0f", 100 - $(i - 1)
                    exit
                }
            }
        }'
    )

    MEMORY_USAGE=$(free | awk '/Mem:/ {
        printf "%.0f", ($3 / $2) * 100
    }')

    DISK_USAGE=$(df -P / | awk 'NR==2 {
        gsub("%", "", $5)
        print $5
    }')

    TOP_PROCESSES=$(ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6)

}


# Function 3: Display resource status
show_metric() {

    local metric_name="$1"
    local metric_value="$2"
    local warning_threshold="$3"

    if [[ ! "$metric_value" =~ ^[0-9]+$ ]]; then

        printf "%-12s: %s\n" "$metric_name" "$metric_value"

    elif (( metric_value >= warning_threshold )); then

        printf "%-12s: %s%% [WARNING]\n" "$metric_name" "$metric_value"

    else

        printf "%-12s: %s%% [NORMAL]\n" "$metric_name" "$metric_value"

    fi

}


# Function 4: Display final report
display_report() {

    print_header

    echo ""
    echo "SYSTEM INFORMATION"
    echo "----------------------------------------"

    printf "Hostname     : %s\n" "$HOSTNAME"
    printf "Date & Time  : %s\n" "$CURRENT_TIME"
    printf "Uptime       : %s\n" "$UPTIME"

    echo ""
    echo "RESOURCE UTILIZATION"
    echo "----------------------------------------"

    show_metric "CPU Usage" "$CPU_USAGE" "$CPU_WARNING_THRESHOLD"

    show_metric "Memory" "$MEMORY_USAGE" "$MEMORY_WARNING_THRESHOLD"

    show_metric "Disk Usage" "$DISK_USAGE" "$DISK_WARNING_THRESHOLD"

    echo ""
    echo "TOP 5 PROCESSES BY CPU USAGE"
    echo "----------------------------------------"

    printf "%s\n" "$TOP_PROCESSES"

    echo ""
    echo "========================================"
    echo "        HEALTH CHECK COMPLETED"
    echo "========================================"

}


# Main function
main() {

    collect_system_info

    display_report

}


# Execute the main function
main
