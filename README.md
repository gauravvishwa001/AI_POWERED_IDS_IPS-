# AI-Powered IDS/IPS (Lab Project)

A mini Intrusion Detection and Prevention System built on Kali Linux using Suricata, Bash, firewalld and a local AI model (Ollama).

Suricata monitors network traffic with custom rules. A Bash script reads the alerts in real time, asks the AI model to explain them in simple language, and is designed to block port-scanning IPs for 5 minutes.

## Features
- Ping (ICMP) detection
- TCP port scan detection
- Automatic temporary IP blocking with firewalld
- Whitelist for the host and gateway IPs
- Local AI alert explanation, so no logs leave the machine
- Alert report saved to `report.txt`

## Workflow
Network Traffic → Suricata → eve.json → Bash Script → firewalld + Ollama

## Tech Stack
Suricata 8 · Bash · firewalld · Ollama (llama3.2:1b) · jq · curl

## Usage
Place the project in `~/ai-ids` and run as root.

Terminal 1:
```bash
mkdir -p ~/ai-ids/logs
cd ~/ai-ids
systemctl start ollama firewalld
suricata -c /etc/suricata/suricata.yaml -S local.rules -i eth0 -l logs -k none
```

Terminal 2:
```bash
cd ~/ai-ids
bash analyze.sh
```

Replace `eth0` with your network interface.

## Limitations
- Learning project, not for production use
- Only two detection rules
- Spoofed source IPs could cause wrong blocks
- AI explanations may be inaccurate

# Here is screenshots for alerts and report.txt logs 

<img width="1364" height="605" alt="Screenshot_2026-12-30_02_12_22" src="https://github.com/user-attachments/assets/cdcd2f23-2fc7-4408-bafd-396d042bd327" />
<img width="1364" height="605" alt="Screenshot_2026-12-30_02_09_57" src="https://github.com/user-attachments/assets/081a3576-6597-450d-aac4-226aa9b6e61d" />

