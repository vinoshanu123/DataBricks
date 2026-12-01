DECLARE OR REPLACE VARIABLE catalog STRING DEFAULT 'dev';
DECLARE OR REPLACE VARIABLE schema  STRING DEFAULT 'practice_billing_schema';

CREATE SCHEMA IF NOT EXISTS IDENTIFIER(catalog || '.' || schema);

CREATE TABLE IF NOT EXISTS IDENTIFIER(catalog || '.' || schema || '.tutorial_databricks_product_spend') (billing_origin_product STRING, usage_date DATE, total_dollar_cost DECIMAL(12, 2));

-- Process the last :lookback_days days, ending on :data_interval_end
INSERT INTO TABLE IDENTIFIER(catalog || '.' || schema || '.tutorial_databricks_product_spend')
  REPLACE WHERE
    usage_date >= date_add(try_cast(:data_interval_end AS DATE), - CAST(:lookback_days AS INT)) AND usage_date < try_cast(:data_interval_end AS DATE)
  SELECT
    usage.billing_origin_product,
    usage.usage_date,
    SUM(usage.usage_quantity * list_prices.pricing.effective_list.default) AS total_dollar_cost
  FROM
    dev.practice_billing_schema.mock_usage AS usage
      JOIN dev.practice_billing_schema.mock_list_prices AS list_prices
        ON usage.sku_name = list_prices.sku_name
        AND usage.usage_end_time >= list_prices.price_start_time
        AND (
          list_prices.price_end_time IS NULL
          OR usage.usage_end_time < list_prices.price_end_time
        )
  WHERE
    usage.usage_date >=
      date_add(:data_interval_end, -CAST(:lookback_days AS INT))
    AND usage.usage_date <
      :data_interval_end
  GROUP BY
    usage.billing_origin_product ,
    usage.usage_date
