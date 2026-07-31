# список клиентов с непрерывной историей за год период с 01.06.2015 по 01.06.2016:

SELECT ID_client, COUNT(Id_check) AS total_transactions_count,
    AVG(Sum_payment) AS AVG_ticket_period,
    SUM(Sum_payment) / 13.0 AS AVG_monthly_spend
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY ID_client
HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 13;

# средняя сумма чека в месяц

SELECT DATE_FORMAT(date_new, '%Y-%m') AS transaction_month,
    AVG(Sum_payment) AS AVG_ticket_monthly
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(date_new, '%Y-%m')
ORDER BY transaction_month;

# среднее количество операций в месяц;

SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS transaction_month,
    AVG(Sum_payment) AS AVG_ticket_monthly,
    COUNT(Id_check) AS total_transactions_this_month -- Количество операций в конкретный месяц
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(date_new, '%Y-%m')
ORDER BY transaction_month;

# среднее количество клиентов, которые совершали операции;

SELECT DATE_FORMAT(date_new, '%Y-%m') AS transaction_month,
    COUNT(DISTINCT ID_client) AS active_customers_count,
    AVG(Sum_payment) AS AVG_ticket_monthly,
    COUNT(Id_check) AS total_transactions_count
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(date_new, '%Y-%m')
ORDER BY transaction_month;

# долю от общего количества операций за год и долю в месяц от общей суммы операций;

SELECT DATE_FORMAT(date_new, '%Y-%m') AS transaction_month,
    COUNT(Id_check) AS monthly_transactions,
    SUM(Sum_payment) AS monthly_revenue,
    (COUNT(Id_check) * 100.0) / SUM(COUNT(Id_check)) OVER() AS share_of_total_transactions_pct,
    (SUM(Sum_payment) * 100.0) / SUM(SUM(Sum_payment)) OVER() AS share_of_total_revenue_pct
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(date_new, '%Y-%m')
ORDER BY transaction_month;

# вывести % соотношение M/F/NA в каждом месяце с их долей затрат;

WITH monthly_gender_stats AS (SELECT DATE_FORMAT(t.date_new, '%Y-%m') AS transaction_month,
	CASE 
    WHEN c.Gender IS NULL OR TRIM(c.Gender) = '' THEN 'NA'
	ELSE c.Gender 
	END AS gender_group,COUNT(t.Id_check) AS transactions_count,
    SUM(t.Sum_payment) AS total_spend
    FROM transactions t
    LEFT JOIN customers c ON t.ID_client = c.Id_client
    WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY DATE_FORMAT(t.date_new, '%Y-%m'), gender_group
)
SELECT transaction_month, gender_group, transactions_count,
    (transactions_count * 100.0) / SUM(transactions_count) OVER(PARTITION BY transaction_month) AS operations_share_pct,
    total_spend,
    (total_spend * 100.0) / SUM(total_spend) OVER(PARTITION BY transaction_month) AS spend_share_pct
FROM monthly_gender_stats
ORDER BY transaction_month, gender_group;

# возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.

SELECT 
    CASE 
        WHEN c.Age IS NULL OR c.Age = 0 THEN 'Нет данных'
        WHEN c.Age < 20 THEN 'До 20 лет'
        WHEN c.Age BETWEEN 20 AND 29 THEN '20-29 лет'
        WHEN c.Age BETWEEN 30 AND 39 THEN '30-39 лет'
        WHEN c.Age BETWEEN 40 AND 49 THEN '40-49 лет'
        WHEN c.Age BETWEEN 50 AND 59 THEN '50-59 лет'
        ELSE '60 лет и старше'
    END AS age_group,
    COUNT(t.Id_check) AS total_transactions_count,
    SUM(t.Sum_payment) AS total_spend_amount
FROM transactions t
LEFT JOIN customers c ON t.ID_client = c.Id_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY age_group
ORDER BY age_group;
