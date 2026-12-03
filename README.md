# Accounts & Email Metrics Dynamics

SQL data modeling and BI reporting project tracking account creation trends and email engagement funnel performance (sends, opens, clicks) segmented by country, sending interval, verification, and subscription status.

🔗 Links: [Looker Studio Dashboard](https://datastudio.google.com/s/v_lGKe6q2mI) • [Project Documentation](https://docs.google.com/document/d/1F1NRPyAaLyZJ9kIuFbPrbTYetn88lhovmjgRJAtQhTc/edit?tab=t.0)

---
### 🛠 Tech Stack & Methodology
* **SQL (Google BigQuery):** Engineered a multi-stage query using 6 CTEs (`WITH`), multi-table `JOIN`s across 7 tables (`account`, `account_session`, `session`, `session_params`, `email_sent`, `email_open`, `email_visit`), `UNION ALL` stream merging, and window functions (`SUM() OVER`, `DENSE_RANK()`) to isolate Top-10 markets by account volume and email sends.
* **Looker Studio:** Built an interactive dashboard visualizing daily registration dynamics, email funnel conversion rates (Open Rate, Click-to-Open Rate), and segment breakdowns.

---

### 📊 Key Analytical Capabilities & Business Value
* **Unified Top-10 Market Dataset:** Combined distinct account registrations and email funnel events (`sent_msg`, `open_msg`, `visit_msg`) aligned by date and user attributes (`send_interval`, `is_verified`, `is_unsubscribed`) to pinpoint funnel drop-offs and prioritize Top-10 markets by registration and email volume.

---

### 📁 Repository Structure
```text
accounts-email-metrics-analysis/
├── README.md        # Project overview, SQL architecture & BI dashboard preview
├── queries.sql      # Production BigQuery SQL query (CTEs, UNION ALL, window functions)
└── dashboard.png    # Looker Studio dashboard snapshot
