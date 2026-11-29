# Olist analysis - Harini Ganesan
# 1. Load packages
library(sqldf)
library(ggplot2)
# 2. Load the data
orders <- read.csv("olis/olist_orders_dataset.csv")
payments <- read.csv("olis/olist_order_payments_dataset.csv")
customers <- read.csv("olis/olist_customers_dataset.csv")
items <- read.csv("olis/olist_order_items_dataset.csv")
# 3. Check the data
nrow(orders)
nrow(payments)
nrow(customers)
nrow(items)
names(orders)
# 4. SQL: orders by status
sqldf("SELECT order_status, COUNT(*) AS n_orders FROM orders GROUP BY order_status")
# 5. SQL: orders per month
monthly <- sqldf("SELECT substr(order_purchase_timestamp, 1, 7) AS month,
                         COUNT(*) AS n_orders
                  FROM orders
                  WHERE order_status = 'delivered'
                  GROUP BY month
                  ORDER BY month")
monthly <- sqldf("SELECT substr(o.order_purchase_timestamp, 1, 7) AS month,
                         COUNT(DISTINCT o.order_id) AS n_orders,
                         ROUND(SUM(p.payment_value), 2) AS revenue,
                         ROUND(SUM(p.payment_value) / COUNT(DISTINCT o.order_id), 2) AS aov
                  FROM orders o
                  JOIN payments p ON o.order_id = p.order_id
                  WHERE o.order_status = 'delivered'
                  GROUP BY month
                  ORDER BY month")
# 7. Keep complete months only
clean <- subset(monthly, month >= "2017-01" & month <= "2018-08")
nrow(clean)
# 8. Chart: monthly orders
ggplot(clean, aes(x = month, y = n_orders, group = 1)) +
  geom_line(colour = "#1F4E79") +
  geom_point(colour = "#1F4E79") +
  labs(title = "Monthly delivered orders, Jan 2017 to Aug 2018",
       x = "Month", y = "Orders") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("monthly-orders.png", width = 9, height = 5)
# 9. Chart: monthly revenue
ggplot(clean, aes(x = month, y = revenue, group = 1)) +        # ⬅ revenue instead of n_orders
  geom_line(colour = "#1F4E79") +
  geom_point(colour = "#1F4E79") +
  labs(title = "Monthly revenue (BRL), Jan 2017 to Aug 2018",  # ⬅ new title
       x = "Month", y = "Revenue (BRL)") +                     # ⬅ new axis name
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("monthly-revenue.png", width = 9, height = 5)
# 10. SQL: orders per customer:
buyers <- sqldf("SELECT c.customer_unique_id,
                        COUNT(DISTINCT o.order_id) AS n_orders
                 FROM orders o
                 JOIN customers c ON o.customer_id = c.customer_id
                 WHERE o.order_status = 'delivered'
                 GROUP BY c.customer_unique_id")
nrow(buyers)
sum(buyers$n_orders > 1)
round(2801 / 93358 * 100, 1)
# 11. Monthly report: Aug vs Jul 2018:
report <- subset(clean, month >= "2018-07")
report
round((6351 - 6159) / 6159 * 100, 1)
round((985414.3 - 1027903.9) / 1027903.9 * 100, 1)
round((155.16 - 166.89) / 166.89 * 100, 1)