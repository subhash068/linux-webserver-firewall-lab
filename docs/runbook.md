\# Incident Response Runbook: Blocking Malicious HTTP Traffic on Apache2 (Debian)



\## Scope

\- \*\*Target Server:\*\* Debian Apache2 Web Server (`192.168.1.44`, ports `80/tcp`, `443/tcp`)

\- \*\*Tools:\*\* `awk`, `grep`, `tail`, `ufw`, `curl`



---



\## 1. Detection \& Log Triage

Identify the top requesting source IPs in the Apache2 access log:

```bash

awk '{print $1}' /var/log/apache2/access.log | sort | uniq -c | sort -nr | head

```



Inspect suspicious requests (e.g., `404` probes for `/admin`, `wp-login.php`, `.env`) from the suspect IP:

```bash

grep "<SUSPECT\_IP>" /var/log/apache2/access.log | grep " 404 "

tail -n 20 /var/log/apache2/error.log

```



---



\## 2. Containment (UFW Firewall)

Insert a `deny` rule at \*\*position 1\*\* so it is evaluated before general `ALLOW` rules:

```bash

sudo ufw insert 1 deny from <SUSPECT\_IP> to any

sudo ufw status numbered

```



---



\## 3. Verification

1\. \*\*Confirm the hostile IP is blocked\*\* (from the test/attacking machine, should time out):

&nbsp;  ```bash

&nbsp;  curl -v --max-time 5 http://192.168.1.44

&nbsp;  ```

2\. \*\*Confirm zero downtime\*\* (from a legitimate client, should return `HTTP/1.1 200 OK`):

&nbsp;  ```bash

&nbsp;  curl -I http://192.168.1.44

&nbsp;  ```



---



\## 4. Rollback (If False Positive)

Remove the block rule by its rule number from `sudo ufw status numbered`:

```bash

sudo ufw delete 1

```

