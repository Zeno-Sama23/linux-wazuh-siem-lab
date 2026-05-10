#!/bin/bash
# SSH Brute Force Simulation
# MITRE ATT&CK: T1110.001 - Brute Force: Password Spraying
# Purpose: Generate SSH authentication failure events for Wazuh detection

TARGET_IP="${1:-127.0.0.1}"
ATTEMPTS="${2:-10}"
FAKE_USER="fakeuser"

echo "[*] Starting SSH brute force simulation"
echo "[*] Target: $TARGET_IP | Attempts: $ATTEMPTS | User: $FAKE_USER"
echo "[*] Expected Wazuh rule: 5710 (T1110.001)"
echo ""

for i in $(seq 1 $ATTEMPTS); do
    echo "[$(date '+%H:%M:%S')] Attempt $i/$ATTEMPTS..."
    ssh -o StrictHostKeyChecking=no \
        -o BatchMode=yes \
        -o ConnectTimeout=3 \
        ${FAKE_USER}@${TARGET_IP} 2>/dev/null
    sleep 1
done

echo ""
echo "[+] Simulation complete. Check Wazuh dashboard for rule 5710 alerts."
