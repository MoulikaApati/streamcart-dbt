Welcome to your new dbt project!

### Using the starter project

Try running the following commands:
- dbt run
- dbt test


### Resources:
- Learn more about dbt [in the docs](https://docs.getdbt.com/docs/introduction)
- Check out [Discourse](https://discourse.getdbt.com/) for commonly asked questions and answers
- Join the [chat](https://community.getdbt.com/) on Slack for live discussions and support
- Find [dbt events](https://events.getdbt.com) near you
- Check out [the blog](https://blog.getdbt.com/) for the latest news on dbt's development and best practices
# StreamCart dbt Project

## Project Overview

This project demonstrates an end-to-end analytics engineering pipeline using dbt Core and Snowflake.

The pipeline transforms raw JSON e-commerce data into clean dimensional models and fact tables following modern analytics engineering best practices.

---

## Warehouse

- Snowflake
- dbt Core 1.11
- Snowflake Adapter

---

## Project Structure

```
models/
    staging/
    intermediate/
    marts/
snapshots/
seeds/
macros/
tests/
```

---

## Setup

### Install dependencies

```bash
dbt deps
```

### Configure Snowflake

Create a local **profiles.yml** file inside:

```
~/.dbt/
```

Example:

```yaml
streamcart_dbt:
  target: dev

  outputs:

    dev:
      type: snowflake
      account: <account>
      user: <username>
      password: <password>
      role: ACCOUNTADMIN
      warehouse: COMPUTE_WH
      database: STREAMCART_DB
      schema: STREAMCART_SCHEMA
```

> profiles.yml is intentionally excluded from Git.

---

## Running the Project

Run all models

```bash
dbt run
```

Run tests

```bash
dbt test
```

Run snapshots

```bash
dbt snapshot
```

Load seed data

```bash
dbt seed
```

Generate documentation

```bash
dbt docs generate
dbt docs serve
```

---

## Mart Models

### fct_orders

Fact table containing one row per order line.

Includes

- revenue
- discounts
- margin
- channel
- payment information

Supports incremental loading and clustering.

---

### dim_customers

Customer dimension containing

- customer information
- country
- region
- average order value
- loyalty tier

Reference data is loaded from seed files.

---

## Features Implemented

- Sources
- Incremental Models
- Jinja Macros
- dbt-utils
- dbt-expectations
- Seeds
- Snapshots (SCD Type 2)
- Generic Tests
- Singular Tests
- Custom Generic Tests
- Source Freshness
- Hooks
- Documentation
- Lineage
