# 📊 Parent Monitoring Stack (LGTM) – Secure Setup

This stack runs a **secure parent monitoring server** for collecting and visualizing logs and metrics from **multiple child nodes**.
It includes:

* **Nginx reverse proxy** (with Basic Auth and SSL from Let’s Encrypt)
* **Certbot** for automatic certificate renewal
* **Grafana** for dashboards
* **Loki** for log storage
* **Promtail** for log collection
* **Prometheus** for metrics storage
* **Node Exporter** for system metrics of the parent

---

## 🚀 Components

| Service              | Purpose                                                                              |
| -------------------- | ------------------------------------------------------------------------------------ |
| **monitoring-proxy** | Nginx reverse proxy securing Grafana, Prometheus, and Loki behind HTTPS + Basic Auth |
| **certbot**          | Automated SSL certificate issuance & renewal                                         |
| **loki**             | Log aggregation backend                                                              |
| **promtail**         | Collects logs (local & forwarded) and sends to Loki                                  |
| **grafana**          | Visualization and dashboard UI                                                       |
| **prometheus**       | Metrics database & scraper                                                           |
| **node\_exporter**   | Host metrics exporter                                                                |

---

## 📂 Project Structure

```
.
├── nginx/
│   ├── nginx.conf        # Nginx reverse proxy configuration
│   ├── .htpasswd         # Basic Auth credentials
├── certs/                # SSL certificates (created by Certbot)
├── promtail/
│   └── promtail-config.yml
├── prometheus/
│   └── prometheus.yml
├── logs/                 # Custom application logs
├── docker-compose.yml
└── README.md
```

---

## ⚙️ How It Works

1. **Nginx Reverse Proxy**

   * Listens on ports 80 & 443
   * Uses **Basic Auth** (`.htpasswd`) to protect endpoints
   * Serves traffic over HTTPS using Let’s Encrypt SSL certificates

2. **Certbot**

   * Uses **webroot method** for certificate issuance
   * Automatically renews certificates every 12 hours

3. **Loki & Promtail**

   * Promtail reads:

     * `/var/log` (system logs)
     * `/var/lib/docker/containers` (container logs)
     * `./logs` (custom app logs — **update as needed**)
   * Sends logs to Loki

4. **Prometheus & Node Exporter**

   * Node Exporter exposes server metrics on `:9100`
   * Prometheus scrapes these metrics and can be configured to scrape child nodes

5. **Grafana**

   * Visualizes data from Loki and Prometheus
   * Accessible through **Nginx proxy** with HTTPS

---

## 🛠️ Setup

### 1️⃣ Clone the Repository

```bash
git clone <repo-url>
cd <repo-folder>
```

### 2️⃣ Configure Nginx Basic Auth

```bash
sudo apt install apache2-utils
htpasswd -c ./nginx/.htpasswd myuser
```

### 3️⃣ Update Promtail Log Directory

In `docker-compose.yml`:

```yaml
- ./logs:/app/logs:ro
```

Replace `./logs` with the actual path to your app logs.
Also update `promtail/promtail-config.yml` to match.

### 4️⃣ Configure Prometheus Scrape Targets

In `prometheus/prometheus.yml`:

```yaml
scrape_configs:
  - job_name: 'node_exporters'
    static_configs:
      - targets:
        - "parent-ip:9100"
        - "child1-ip:9100"
        - "child2-ip:9100"
```

### 5️⃣ Start the Stack

```bash
docker-compose up -d
```

### 6️⃣ Obtain SSL Certificates

Run once after starting:

```bash
docker-compose run --rm certbot certonly --webroot -w /var/www/certbot --email you@example.com --agree-tos --no-eff-email -d yourdomain.com
```

Replace `yourdomain.com` with your domain name.

---

## 🔗 Accessing Services

All services are behind **HTTPS + Basic Auth** via Nginx:

* Grafana → `https://yourdomain.com/grafana`
* Prometheus → `https://yourdomain.com/prometheus`
* Loki API → `https://yourdomain.com/loki`

(Default Grafana credentials: `admin` / `admin`, change immediately.)

---

## 📌 Notes

* Update `nginx.conf` to match your subpaths or domain structure
* Ensure DNS is pointing to the **parent server**
* Child nodes must send logs to `parent-loki-ip:3100` and metrics to `parent-prometheus-ip:9090`
