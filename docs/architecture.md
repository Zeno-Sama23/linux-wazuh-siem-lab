# Lab Architecture

## Network Topology

```
Internet
    │
    ▼
Windows 11 Host (192.168.1.132)
├── WSL2 (172.31.146.8)
│   └── Wazuh Manager 4.7.5
│       ├── Port 1514 (agent events)
│       ├── Port 1515 (agent enrollment)
│       └── Port 443  (dashboard)
│
└── VirtualBox (Bridged Adapter)
    └── Ubuntu 22.04 VM (192.168.1.83)
        └── Wazuh Agent 4.7.5
```

## Port Forwarding (Windows → WSL2)

Windows acts as a bridge between the VirtualBox network and WSL2:

| Windows Port | WSL2 Destination | Purpose |
|-------------|-----------------|---------|
| 1514 | 172.31.146.8:1514 | Agent log forwarding |
| 1515 | 172.31.146.8:1515 | Agent enrollment |

Commands used:
```powershell
netsh interface portproxy add v4tov4 listenport=1514 listenaddress=0.0.0.0 connectport=1514 connectaddress=172.31.146.8
netsh interface portproxy add v4tov4 listenport=1515 listenaddress=0.0.0.0 connectport=1515 connectaddress=172.31.146.8
```

## Agent Configuration

The agent on the Ubuntu VM is configured to send events to the Windows host IP (192.168.1.132), which then forwards them to the Wazuh manager in WSL2.

Key config file: `/var/ossec/etc/ossec.conf`

## Log Sources Monitored

| Log | Path | Events |
|-----|------|--------|
| Auth log | `/var/log/auth.log` | SSH, sudo, PAM events |
| Syslog | `/var/log/syslog` | System events |
| dpkg log | `/var/log/dpkg.log` | Package installations |

## Wazuh Rules Triggered

| Rule ID | Description | Severity |
|---------|-------------|----------|
| 5710 | SSH login attempt - non-existent user | 5 |
| 5712 | SSH brute force - multiple failures | 10 |
| 5402 | Successful sudo to ROOT | 3 |
| 5501 | PAM session opened | 3 |
| 5502 | PAM session closed | 3 |
