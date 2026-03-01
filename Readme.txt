Ecommerce Sales & Cancellation Analysis Dashboard

Project Overview

This Business Intelligence project analyzes ecommerce transactional data to evaluate **sales performance, cancellation behavior, operational efficiency, and revenue distribution**.

The project follows a complete analytics workflow from **SQL data cleaning and analysis** to **interactive Power BI dashboard visualization**.

---

Project Objectives

* Clean raw ecommerce order data
* Remove duplicate transactions
* Analyze shipment and cancellation trends
* Identify high-performing categories and cities
* Monitor revenue and operational KPIs

---

Data Cleaning & Transformation (SQL)

Performed using MySQL:

 Duplicate Removal

* Used `ROW_NUMBER()` window function
* Deduplicated order and advertising datasets

 Data Standardization

* Converted text fields into DATE format
* Verified order integrity
* Checked null and inconsistent records

 Validation Checks

* Unique order analysis
* Product and city distribution checks
* Revenue verification

---

 Analytical Workflow

 Order Status Analysis

* Shipment vs Cancellation Rate
* Cancellation behavior by order source

 Time-Based Analysis

* Daily revenue trends
* Monthly performance tracking
* Quantity and sales movement
* Monthly cancellation rate analysis

 Source Performance

* Revenue by order source
* Cancellation rate comparison
* Average Order Value (AOV)

 Revenue Insights

* Revenue contribution by category
* Pareto (80/20) revenue analysis
* Category performance comparison

 High & Low Performers

* Top revenue-generating categories
* Best-performing cities
* High cancellation risk segments
* Revenue vs cancellation risk analysis

 Advanced BI Analysis

* Category × Source performance
* City × Category revenue matrix
* Moving revenue trends using window functions
* Cumulative revenue contribution analysis

---

 Power BI Dashboard Features

 Key KPIs

*  Total Revenue
*  Total Orders
*  Cancellation Rate

 Visualizations

* Revenue Trend by Order Date
* Cancellation Rate by Category
* Revenue by Category
* Revenue by Order Source
* Interactive Monthly Slicer

 Dashboard Capabilities

* Dynamic filtering
* Cross-visual interaction
* Executive-level performance monitoring

---

 Tools & Technologies

 MySQL

  * Window Functions
  * CTEs
  * Aggregations
  * Data Cleaning
 
Power BI

  * Data Modeling
  * DAX Measures
  * Interactive Dashboards


---

 Key Insights

* Certain order sources experience higher cancellation rates
* Revenue concentration exists within limited categories
* Some cities generate high revenue alongside higher cancellations
* Time-based patterns reveal operational peak periods

---

 Project Outcome

This project demonstrates:

* End-to-End Business Intelligence Workflow
* SQL Analytics & Data Cleaning
* Exploratory Data Analysis (EDA)
* KPI Development
* Interactive Dashboard Design

---

