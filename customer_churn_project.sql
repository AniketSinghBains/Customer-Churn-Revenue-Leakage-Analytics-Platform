CREATE DATABASE customer_churn_db;
USE customer_churn_db;

CREATE TABLE customer_churn (
    CustomerID INT,
    Age INT,
    Gender VARCHAR(20),
    Tenure INT,
    MonthlyCharges DECIMAL(10,2),
    Contract VARCHAR(50),
    PaymentMethod VARCHAR(50),
    TotalCharges DECIMAL(10,2),
    Churn VARCHAR(10)
);

select * from customer_churn limit 10;

SELECT COUNT(*)
FROM customer_churn;

SELECT *
FROM customer_churn
LIMIT 5;

SELECT Churn,
COUNT(*)
FROM customer_churn
GROUP BY Churn;

/* checking for null values */

SELECT
COUNT(*) AS TotalRows,
COUNT(CustomerID) AS CustomerID_Count,
COUNT(Age) AS Age_Count,
COUNT(Gender) AS Gender_Count,
COUNT(Tenure) AS Tenure_Count,
COUNT(MonthlyCharges) AS MonthlyCharges_Count,
COUNT(Contract) AS Contract_Count,
COUNT(PaymentMethod) AS PaymentMethod_Count,
COUNT(TotalCharges) AS TotalCharges_Count,
COUNT(Churn) AS Churn_Count
FROM customer_churn;

/* checking duplicacy in data */

SELECT
CustomerID,
COUNT(*) AS Frequency
FROM customer_churn
GROUP BY CustomerID
HAVING COUNT(*) > 1;

/* churn KPI rate */

SELECT
ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate
FROM customer_churn;

/* revenue lost by company when churn customer gone */

SELECT
ROUND(
SUM(TotalCharges),
2
) AS RevenueLost
FROM customer_churn
WHERE Churn='Yes';

/* which contract cause less churn customer*/

SELECT
Contract,
COUNT(*) AS Customers,
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,
ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate
FROM customer_churn
GROUP BY Contract
ORDER BY ChurnRate DESC;

/* which payment method churn customer more */
SELECT
PaymentMethod,
COUNT(*) AS Customers,
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,
ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate
FROM customer_churn
GROUP BY PaymentMethod
ORDER BY ChurnRate DESC;

/* create the view */
CREATE VIEW customer_segments AS
SELECT *,
CASE
WHEN Tenure <= 12 THEN 'New Customer'
WHEN Tenure <= 36 THEN 'Regular Customer'
ELSE 'Loyal Customer'
END AS CustomerSegment
FROM customer_churn;

SELECT *
FROM customer_segments
LIMIT 10;

/* segment churn analysis */
SELECT
CustomerSegment,
COUNT(*) AS Customers,
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,
ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate
FROM customer_segments
GROUP BY CustomerSegment
ORDER BY ChurnRate DESC;

/* age segmentation */
SELECT
CASE
WHEN Age < 25 THEN 'Below 25'
WHEN Age BETWEEN 25 AND 40 THEN '25-40'
WHEN Age BETWEEN 41 AND 60 THEN '41-60'
ELSE '60+'
END AS AgeGroup,

COUNT(*) AS Customers,

SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,

ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate

FROM customer_churn

GROUP BY AgeGroup
ORDER BY ChurnRate DESC;

/* Tenure Segmentation */

SELECT
CASE
WHEN Tenure <= 12 THEN 'New Customer'
WHEN Tenure <= 36 THEN 'Regular Customer'
ELSE 'Loyal Customer'
END AS CustomerSegment,

COUNT(*) AS Customers,

SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,

ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate

FROM customer_churn

GROUP BY CustomerSegment
ORDER BY ChurnRate DESC;

/* revenue segmentation */
SELECT
CASE
WHEN TotalCharges > 7000 THEN 'High Value'
WHEN TotalCharges > 3000 THEN 'Medium Value'
ELSE 'Low Value'
END AS RevenueSegment,

COUNT(*) AS Customers,

SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,

ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate

FROM customer_churn

GROUP BY RevenueSegment
ORDER BY ChurnRate DESC;

/* window function */

SELECT
CustomerID,
TotalCharges,

RANK() OVER(
ORDER BY TotalCharges DESC
) AS RevenueRank

FROM customer_churn
LIMIT 20;

/* top revenue lost segments */

SELECT
Contract,
ROUND(SUM(TotalCharges),2) AS RevenueLost
FROM customer_churn
WHERE Churn='Yes'
GROUP BY Contract
ORDER BY RevenueLost DESC;

/* top revenue lost by customer segment */

SELECT
CASE
WHEN Tenure <=12 THEN 'New Customer'
WHEN Tenure <=36 THEN 'Regular Customer'
ELSE 'Loyal Customer'
END AS CustomerSegment,

ROUND(SUM(TotalCharges),2) AS RevenueLost

FROM customer_churn

WHERE Churn='Yes'

GROUP BY CustomerSegment

ORDER BY RevenueLost DESC;

/* first cte query */

WITH HighRiskCustomers AS
(
SELECT *
FROM customer_churn
WHERE Churn='Yes'
AND Contract='Month-to-month'
AND TotalCharges > 7000
)

SELECT
COUNT(*) AS HighRiskCustomerCount,
ROUND(AVG(TotalCharges),2) AS AvgRevenueAtRisk
FROM HighRiskCustomers;

/* executive kpi query */

SELECT
COUNT(*) AS TotalCustomers,

SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,

ROUND(
SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END)
*100.0/COUNT(*),
2
) AS ChurnRate,

ROUND(SUM(TotalCharges),2) AS TotalRevenue,

ROUND(
SUM(CASE WHEN Churn='Yes' THEN TotalCharges ELSE 0 END),
2
) AS RevenueLost
FROM customer_churn;


/* create main analysis view */

CREATE VIEW churn_analysis_view AS
SELECT
    CustomerID,
    Age,
    Gender,
    Tenure,
    MonthlyCharges,
    Contract,
    PaymentMethod,
    TotalCharges,
    Churn,

    CASE
        WHEN Age < 25 THEN 'Below 25'
        WHEN Age BETWEEN 25 AND 40 THEN '25-40'
        WHEN Age BETWEEN 41 AND 60 THEN '41-60'
        ELSE '60+'
    END AS AgeGroup,

    CASE
        WHEN Tenure <= 12 THEN 'New Customer'
        WHEN Tenure <= 36 THEN 'Regular Customer'
        ELSE 'Loyal Customer'
    END AS CustomerSegment,

    CASE
        WHEN TotalCharges > 7000 THEN 'High Value'
        WHEN TotalCharges > 3000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS RevenueSegment,

    CASE
        WHEN Churn = 'Yes' 
             AND Contract = 'Month-to-month' 
             AND TotalCharges > 7000
        THEN 'High Risk'
        WHEN Churn = 'Yes' 
             AND Contract = 'Month-to-month'
        THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS RiskSegment
FROM customer_churn;

SELECT * FROM churn_analysis_view LIMIT 10;

/* top churnned customer by revenue lost */

SELECT
    ROW_NUMBER() OVER(ORDER BY TotalCharges DESC) AS RowNum,
    CustomerID,
    Contract,
    CustomerSegment,
    RevenueSegment,
    TotalCharges,
    Churn
FROM churn_analysis_view
WHERE Churn = 'Yes'
LIMIT 20;

/* revenue rank overall */

SELECT
    CustomerID,
    TotalCharges,
    Churn,
    RANK() OVER(ORDER BY TotalCharges DESC) AS RevenueRank
FROM churn_analysis_view
LIMIT 20;

/* rank customer within each contract type */

SELECT
    CustomerID,
    Contract,
    TotalCharges,
    DENSE_RANK() OVER(
        PARTITION BY Contract
        ORDER BY TotalCharges DESC
    ) AS ContractRevenueRank
FROM churn_analysis_view
LIMIT 30;

/* cte - high risk revenue at risk */

WITH HighRiskCustomers AS (
    SELECT *
    FROM churn_analysis_view
    WHERE RiskSegment = 'High Risk'
)

SELECT
    COUNT(*) AS HighRiskCustomers,
    ROUND(SUM(TotalCharges), 2) AS RevenueAtRisk,
    ROUND(AVG(TotalCharges), 2) AS AvgRevenueAtRisk
FROM HighRiskCustomers;

/* stored procedure */

DELIMITER //

CREATE PROCEDURE GetChurnByContract()
BEGIN
    SELECT
        Contract,
        COUNT(*) AS TotalCustomers,
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS ChurnedCustomers,
        ROUND(
            SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
            2
        ) AS ChurnRate,
        ROUND(SUM(CASE WHEN Churn = 'Yes' THEN TotalCharges ELSE 0 END), 2) AS RevenueLost
    FROM churn_analysis_view
    GROUP BY Contract
    ORDER BY ChurnRate DESC;
END //

DELIMITER ;

select * from customer_churn limit 10 ;








