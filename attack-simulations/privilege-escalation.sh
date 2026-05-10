#!/bin/bash
# Privilege Escalation Simulation via Sudo
# MITRE ATT&CK: T1548.003 - Abuse Elevation Control Mechanism: Sudo and Sudo Caching
# Purpose: Generate sudo privilege escalation events for Wazuh detection

echo "[*] Starting privilege escalation simulation"
echo "[*] Expected Wazuh rule: 5402 (T1548.003)"
echo ""

echo "[$(date '+%H:%M:%S')] Step 1 - Listing sudo privileges..."
sudo -l

echo ""
echo "[$(date '+%H:%M:%S')] Step 2 - Accessing sensitive file /etc/shadow..."
sudo cat /etc/shadow > /dev/null 2>&1 && echo "[+] /etc/shadow accessed" || echo "[-] Access denied"

echo ""
echo "[$(date '+%H:%M:%S')] Step 3 - Creating backdoor user account..."
sudo useradd hacker-test 2>/dev/null && echo "[+] User hacker-test created" || echo "[-] User already exists"

echo ""
echo "[+] Simulation complete. Check Wazuh dashboard for rule 5402 alerts."
