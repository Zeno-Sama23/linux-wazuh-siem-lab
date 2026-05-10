# Linux Log Analysis + Wazuh SIEM Lab

A hands-on SIEM lab using **Wazuh** to monitor a Linux endpoint, detect real attack patterns, and map findings to the **MITRE ATT&CK** framework.

---

## Architecture

```
┌─────────────────────┐         ┌──────────────────────────┐
│   Windows 11 Host   │         │   VirtualBox Ubuntu VM   │
│                     │         │   (wazuh-agent-lab)      │
│  WSL2 Ubuntu        │◄────────│                          │
│  Wazuh Manager      │  :1514  │  Wazuh Agent 4.7.5       │
│  v4.7.5             │  :1515  │  IP: 192.168.1.83        │
│  IP: 172.31.146.8   │         │                          │
└─────────────────────┘         └──────────────────────────┘
         │
         ▼
  Wazuh Dashboard
  (localhost:443)
```

**Components:**
- **Wazuh Manager** — installed on WSL2 Ubuntu (Windows host)
- **Wazuh Agent** — installed on VirtualBox Ubuntu VM (separate endpoint)
- **Port forwarding** — Windows bridges WSL2 ports 1514/1515 to VirtualBox network

---

## MITRE ATT&CK Coverage

| Technique | ID | Rule IDs | Description |
|-----------|-----|----------|-------------|
| Brute Force: Password Spraying | T1110.001 | 5710, 5712 | SSH login attempts with non-existent user |
| Remote Services: SSH | T1021.004 | 5710 | SSH lateral movement attempts |
| Abuse Elevation Control: Sudo | T1548.003 | 5402 | Successful sudo to ROOT executed |
| Valid Accounts | T1078 | 5501, 5502 | PAM session opened/closed |

---

## Attack Simulations

### 1. SSH Brute Force (T1110.001)

Simulated multiple SSH login attempts with a non-existent user account to trigger Wazuh brute force detection rules.

```bash
for i in {1..10}; do
    ssh -o StrictHostKeyChecking=no -o BatchMode=yes -o ConnectTimeout=3 fakeuser@127.0.0.1 2>/dev/null
    sleep 1
done
```

**Result:** Rule 5710 triggered — `sshd: Attempt to login using a non-existent user`

---

### 2. Privilege Escalation via Sudo (T1548.003)

Simulated privilege escalation by running sensitive commands as root via sudo.

```bash
sudo -l                        # List sudo privileges
sudo cat /etc/shadow           # Access sensitive credential file
sudo useradd hacker-test       # Create backdoor user
```

**Result:** Rule 5402 triggered — `Successful sudo to ROOT executed`

---

## Alerts Generated

| Timestamp | Rule | Technique | Description | Severity |
|-----------|------|-----------|-------------|----------|
| 2026-05-10 23:16:52 | 5710 | T1110.001 / T1021.004 | SSH login attempt - non-existent user | 5 |
| 2026-05-10 23:16:53 | 5710 | T1110.001 / T1021.004 | SSH login attempt - non-existent user | 5 |
| 2026-05-10 22:55:52 | 5402 | T1548.003 | Successful sudo to ROOT executed | 3 |
| 2026-05-10 22:55:52 | 5501 | T1078 | PAM: Login session opened | 3 |
| 2026-05-10 22:55:52 | 5502 | T1078 | PAM: Login session closed | 3 |

---

## Setup

### Prerequisites
- Windows 11 with WSL2 enabled
- VirtualBox installed
- Ubuntu 22.04 VM

### Wazuh Manager (WSL2)
```bash
curl -sO https://packages.wazuh.com/4.7/wazuh-install.sh
sudo bash wazuh-install.sh -a -i
```

### Wazuh Agent (Ubuntu VM)
```bash
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --dearmor -o /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt update
sudo apt install wazuh-agent=4.7.5-1
```

### Port Forwarding (Windows — required for WSL2 ↔ VirtualBox)
```powershell
# Allow Wazuh agent communication through Windows to WSL2
netsh interface portproxy add v4tov4 listenport=1514 listenaddress=0.0.0.0 connectport=1514 connectaddress=172.31.146.8
netsh interface portproxy add v4tov4 listenport=1515 listenaddress=0.0.0.0 connectport=1515 connectaddress=172.31.146.8
```

---

## Key Findings

- **406+ security alerts** generated across the lab session
- **3 MITRE ATT&CK techniques** successfully detected and alerted
- Wazuh real-time correlation identified brute force pattern within seconds
- Privilege escalation via sudo captured with full command context

---

## Tools Used

| Tool | Version | Purpose |
|------|---------|---------|
| Wazuh Manager | 4.7.5 | SIEM / Log correlation |
| Wazuh Agent | 4.7.5 | Endpoint monitoring |
| Ubuntu | 22.04 LTS | Target endpoint |
| WSL2 | Windows 11 | Manager host |
| VirtualBox | Latest | VM isolation |

---

## Certifications Context

This lab supports preparation for:
- **SC-200** — Microsoft Security Operations Analyst
- **SC-100** — Microsoft Cybersecurity Architect

*Techniques mapped to MITRE ATT&CK Enterprise Matrix v14*
