-- Main email metrics calculations
WITH email_metrics AS (
    SELECT
        DATE_ADD(s.date, INTERVAL es.sent_date DAY) AS sent_date,
        sp.country AS country,
        acc.send_interval AS send_interval,
        acc.is_verified AS is_verified,
        acc.is_unsubscribed AS is_unsubscribed,
        COUNT(DISTINCT es.id_message) AS sent_msg,
        COUNT(DISTINCT eo.id_message) AS open_msg,
        COUNT(DISTINCT ev.id_message) AS visit_msg
    FROM `DA.email_sent` es
    JOIN `DA.account_session` acs
        ON es.id_account = acs.account_id
    JOIN `DA.session` s
        ON s.ga_session_id = acs.ga_session_id
    JOIN `DA.session_params` sp
        ON sp.ga_session_id = s.ga_session_id
    JOIN `DA.account` acc
        ON acc.id = acs.account_id
    LEFT JOIN `DA.email_open` eo
        ON es.id_message = eo.id_message
    LEFT JOIN `DA.email_visit` ev
        ON es.id_message = ev.id_message
    GROUP BY
        DATE_ADD(s.date, INTERVAL es.sent_date DAY),
        sp.country,
        acc.send_interval,
        acc.is_verified,
        acc.is_unsubscribed
),

-- Main account metrics calculations
account_metrics AS (
    SELECT
        s.date AS sent_date,
        sp.country AS country,
        acc.send_interval AS send_interval,
        acc.is_verified AS is_verified,
        acc.is_unsubscribed AS is_unsubscribed,
        COUNT(DISTINCT acc.id) AS account_cnt
    FROM `DA.account` acc
    JOIN `DA.account_session` acs
        ON acc.id = acs.account_id
    JOIN `DA.session` s
        ON acs.ga_session_id = s.ga_session_id
    JOIN `DA.session_params` sp
        ON sp.ga_session_id = s.ga_session_id
    GROUP BY
        s.date,
        sp.country,
        acc.send_interval,
        acc.is_verified,
        acc.is_unsubscribed
),

-- Combining email and account metrics into a unified stream
union_data AS (
    SELECT
        sent_date,
        country,
        send_interval,
        is_verified,
        is_unsubscribed,
        sent_msg,
        open_msg,
        visit_msg,
        0 AS account_cnt
    FROM email_metrics

    UNION ALL

    SELECT
        sent_date,
        country,
        send_interval,
        is_verified,
        is_unsubscribed,
        0 AS sent_msg,
        0 AS open_msg,
        0 AS visit_msg,
        account_cnt
    FROM account_metrics
),

-- Aggregating metrics by date and user attributes
data_grouping AS (
    SELECT
        sent_date,
        country,
        send_interval,
        is_verified,
        is_unsubscribed,
        SUM(sent_msg) AS sent_msg,
        SUM(open_msg) AS open_msg,
        SUM(visit_msg) AS visit_msg,
        SUM(account_cnt) AS account_cnt
    FROM union_data
    GROUP BY
        sent_date,
        country,
        send_interval,
        is_verified,
        is_unsubscribed
),

-- Calculating total accounts and sent emails per country
totals AS (
    SELECT
        *,
        SUM(account_cnt) OVER (PARTITION BY country) AS total_country_account_cnt,
        SUM(sent_msg) OVER (PARTITION BY country) AS total_country_sent_cnt
    FROM data_grouping
),

-- Ranking countries by account volume and email sends
ranks AS (
    SELECT
        *,
        DENSE_RANK() OVER (ORDER BY total_country_account_cnt DESC) AS rank_total_country_account_cnt,
        DENSE_RANK() OVER (ORDER BY total_country_sent_cnt DESC) AS rank_total_country_sent_cnt
    FROM totals
)

-- Final filtered dataset for top 10 countries
SELECT
    sent_date AS date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    account_cnt,
    sent_msg,
    open_msg,
    visit_msg,
    total_country_account_cnt,
    total_country_sent_cnt,
    rank_total_country_account_cnt,
    rank_total_country_sent_cnt
FROM ranks
WHERE rank_total_country_account_cnt <= 10
   OR rank_total_country_sent_cnt <= 10;
