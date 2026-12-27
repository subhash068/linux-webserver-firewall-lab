\# 🛡️ Linux Web Server Administration, Monitoring \& Firewall Lab



!\[Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?style=flat\&logo=ubuntu\&logoColor=white)

!\[Kali Linux](https://img.shields.io/badge/Kali\_Linux-557C94?style=flat\&logo=kalilinux\&logoColor=white)

!\[Apache](https://img.shields.io/badge/Apache2-D22128?style=flat\&logo=apache\&logoColor=white)

!\[UFW](https://img.shields.io/badge/Firewall-UFW-blue?style=flat)



An isolated multi-VM Linux lab simulating production web server support, HTTP log-based threat detection, and host-based firewall enforcement using open-source tooling.



---



\## 🏗️ Lab Architecture



| VM Role | OS | IP Address | Purpose |

| :--- | :--- | :--- | :--- |

| \*\*Web Server\*\* | Ubuntu Server | `192.168.56.10` | Hosts Apache2 web service and enforces UFW rules |

| \*\*Attacker / Auditor\*\* | Kali Linux | `192.168.56.20` | Runs Nmap service scans \& simulated HTTP probing |

| \*\*Legitimate Client\*\* | Ubuntu / Host | `192.168.56.30` | Verifies continuous web availability via `curl` |



!\[Network Setup](screenshots/01-network-setup.png)



---



\## 🚀 Step-by-Step Implementation



\### Step 1: Web Server \& Baseline Firewall Setup (Ubuntu)

Installed Apache2, enabled it on boot, and configured UFW with a default-deny incoming policy:

```bash

sudo apt update \&\& sudo apt install -y apache2 ufw

sudo systemctl enable --now apache2

sudo ufw default deny incoming

sudo ufw default allow outgoing

sudo ufw allow OpenSSH

sudo ufw allow 'Apache'

sudo ufw enable

```



\### Step 2: Reconnaissance \& Traffic Simulation (Kali Linux)

Performed an authorized service audit and simulated abnormal HTTP probing against common sensitive endpoints:

```bash

nmap -sT -sV 192.168.56.10



for path in admin login wp-admin .env config.php; do

&nbsp; curl -s -o /dev/null -w "%{http\_code}\\n" http://192.168.56.10/$path

done

```

!\[Nmap Scan](screenshots/02-nmap-scan.png)



\### Step 3: Log Analysis \& Threat Isolation (Ubuntu)

Analyzed `/var/log/apache2/access.log` using `tail`, `grep`, and `awk` to identify the source IP generating `404` spikes:

```bash

sudo grep " 404 " /var/log/apache2/access.log

sudo awk '$9 == 404 {print $1, $7}' /var/log/apache2/access.log | sort | uniq -c | sort -nr

```

!\[Log Analysis](screenshots/03-log-analysis.png)



\### Step 4: Firewall Enforcement (Ubuntu)

Blocked the hostile IP at the \*\*top\*\* of the UFW rule chain so it takes precedence over the `Apache` allow rule:

```bash

sudo ufw insert 1 deny from 192.168.56.20 to any

sudo ufw status numbered

```

!\[UFW Block](screenshots/04-ufw-block.png)



\### Step 5: Availability Verification

\* \*\*Attacker VM (`192.168.56.20`):\*\* `curl --connect-timeout 5 http://192.168.56.10` → \*\*Timed out\*\*

\* \*\*Legitimate Client (`192.168.56.30`):\*\* `curl -I http://192.168.56.10` → \*\*`HTTP/1.1 200 OK`\*\*



!\[Verification](screenshots/05-verification.png)



---



\## 📂 Repository Structure

```text

├── README.md

├── docs/

│   └── runbook.md          # Incident response \& UFW blocking procedure

├── scripts/

│   └── log-analyzer.sh     # Reusable Apache2 log analysis script

└── screenshots/            # Lab execution \& verification screenshots

```



\## 💡 Key Takeaways

\* \*\*Rule Ordering Matters:\*\* Inserting `deny` rules at index `1` in UFW ensures they override broader `allow` rules.

\* \*\*Fast Triage:\*\* Native Linux CLI tools (`grep`, `awk`, `tail`) provide immediate visibility into web server anomalies.

\* \*\*Zero-Downtime Mitigation:\*\* Always verify legitimate client access (`curl -I`) immediately after applying firewall changes.

