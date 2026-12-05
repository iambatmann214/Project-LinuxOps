#!/bin/bash

echo "======================================"
echo "       LINUX SYSTEM HEALTH CHECK"
echo "======================================"

echo ""
echo "1. HOSTNAME"
hostname

echo ""
echo "2. CURRENT DATE AND TIME"
date

echo ""
echo "3. SYSTEM UPTIME"
uptime -p

echo ""
echo "4. MEMORY USAGE"
free -h

echo ""
echo "5. DISK USAGE"
df -h /

echo ""
echo "6. TOP 5 PROCESSES BY CPU USAGE"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo ""
echo "======================================"
echo "          CHECK COMPLETED"
echo "======================================"
