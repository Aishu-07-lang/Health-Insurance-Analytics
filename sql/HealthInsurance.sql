USE HealthInsuranceDB;
GO

USE HealthInsuranceDB;
GO

SELECT DB_NAME() AS CurrentDatabase;

SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

SELECT COUNT(*) AS Total_Records
FROM dbo.Claims;

SELECT TOP 10 *
FROM dbo.Claims;

SELECT 
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Claims'
ORDER BY ORDINAL_POSITION;


SELECT
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount,
    MAX(ClaimAmount) AS Maximum_Claim_Amount,
    MIN(ClaimAmount) AS Minimum_Claim_Amount
FROM dbo.Claims;

SELECT
    ClaimStatus,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Amount,
    AVG(ClaimAmount) AS Average_Amount
FROM dbo.Claims
GROUP BY ClaimStatus
ORDER BY Total_Claims DESC;

SELECT
    ProviderSpecialty,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY ProviderSpecialty
ORDER BY Total_Claim_Amount DESC;


SELECT
    YEAR(ClaimDate) AS Claim_Year,
    MONTH(ClaimDate) AS Claim_Month,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY
    YEAR(ClaimDate),
    MONTH(ClaimDate)
ORDER BY
    Claim_Year,
    Claim_Month;

SELECT
    ClaimType,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY ClaimType
ORDER BY Total_Claims DESC;



SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Claims'
ORDER BY ORDINAL_POSITION;

SELECT
    ClaimSubmissionMethod,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY ClaimSubmissionMethod
ORDER BY Total_Claims DESC;


SELECT
    AgeGroup,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY AgeGroup
ORDER BY Total_Claims DESC;


SELECT
    PatientGender,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY PatientGender
ORDER BY Total_Claims DESC;

SELECT
    COUNT(*) AS Total_Claims,

    SUM(CASE
        WHEN ClaimStatus = 'Approved' THEN 1
        ELSE 0
    END) AS Approved_Claims,

    SUM(CASE
        WHEN ClaimStatus = 'Denied' THEN 1
        ELSE 0
    END) AS Denied_Claims,

    SUM(CASE
        WHEN ClaimStatus = 'Pending' THEN 1
        ELSE 0
    END) AS Pending_Claims,

    CAST(
        SUM(CASE WHEN ClaimStatus = 'Approved' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*) AS DECIMAL(10,2)
    ) AS Approved_Percentage

FROM dbo.Claims;


WITH ClaimAnalysis AS
(
    SELECT
        ClaimStatus,
        COUNT(*) AS Total_Claims,
        SUM(ClaimAmount) AS Total_Amount,
        AVG(ClaimAmount) AS Average_Amount
    FROM dbo.Claims
    GROUP BY ClaimStatus
)
SELECT
    ClaimStatus,
    Total_Claims,
    Total_Amount,
    Average_Amount
FROM ClaimAnalysis
ORDER BY Total_Claims DESC;


SELECT
    ProviderSpecialty,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,

    RANK() OVER (
        ORDER BY SUM(ClaimAmount) DESC
    ) AS Specialty_Rank,

    DENSE_RANK() OVER (
        ORDER BY SUM(ClaimAmount) DESC
    ) AS Dense_Specialty_Rank

FROM dbo.Claims
GROUP BY ProviderSpecialty;

SELECT
    ClaimID,
    PatientID,
    ClaimAmount,
    ClaimStatus,
    ROW_NUMBER() OVER (
        ORDER BY ClaimAmount DESC
    ) AS Row_Num
FROM dbo.Claims;

WITH ClaimRanking AS
(
    SELECT
        ClaimID,
        PatientID,
        ClaimAmount,
        ClaimStatus,
        ROW_NUMBER() OVER (
            ORDER BY ClaimAmount DESC
        ) AS Row_Num
    FROM dbo.Claims
)
SELECT *
FROM ClaimRanking
WHERE Row_Num <= 10;


CREATE VIEW vw_ClaimStatusSummary
AS
SELECT
    ClaimStatus,
    COUNT(*) AS Total_Claims,
    SUM(ClaimAmount) AS Total_Claim_Amount,
    AVG(ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims
GROUP BY ClaimStatus;
GO

SELECT *
FROM vw_ClaimStatusSummary;

SELECT *
FROM vw_ClaimStatusSummary
WHERE ClaimStatus = 'Approved';

CREATE PROCEDURE sp_GetClaimsByStatus
    @ClaimStatus VARCHAR(50)
AS
BEGIN
    SELECT
        ClaimID,
        PatientID,
        ClaimAmount,
        ClaimDate,
        ClaimStatus,
        ClaimType
    FROM dbo.Claims
    WHERE ClaimStatus = @ClaimStatus
    ORDER BY ClaimDate DESC;
END;
GO


EXEC sp_GetClaimsByStatus
    @ClaimStatus = 'Approved';


EXEC sp_GetClaimsByStatus
    @ClaimStatus = 'Denied';

EXEC sp_GetClaimsByStatus
    @ClaimStatus = 'Pending';


    SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Claims'
AND COLUMN_NAME = 'ClaimStatus';

ALTER TABLE dbo.Claims
ADD ClaimStatus_Index AS
CAST(ClaimStatus AS VARCHAR(50)) PERSISTED;
GO

CREATE NONCLUSTERED INDEX IX_Claims_ClaimStatus
ON dbo.Claims (ClaimStatus_Index);
GO

EXEC sp_helpindex 'dbo.Claims';


USE HealthInsuranceDB;
GO

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

CREATE TABLE dbo.Patients
(
    PatientID VARCHAR(100) PRIMARY KEY,
    PatientAge INT,
    PatientGender VARCHAR(20),
    PatientIncome DECIMAL(18,2),
    PatientMaritalStatus VARCHAR(50),
    PatientEmploymentStatus VARCHAR(100)
);

INSERT INTO dbo.Patients
SELECT DISTINCT
    PatientID,
    PatientAge,
    PatientGender,
    PatientIncome,
    PatientMaritalStatus,
    PatientEmploymentStatus
FROM dbo.Claims;

SELECT COUNT(*) AS Total_Patients
FROM dbo.Patients;

SELECT TOP 5 *
FROM dbo.Patients;

CREATE TABLE dbo.Providers
(
    ProviderID VARCHAR(100) PRIMARY KEY,
    ProviderSpecialty VARCHAR(100),
    ProviderLocation VARCHAR(100)
);

INSERT INTO dbo.Providers
SELECT DISTINCT
    ProviderID,
    ProviderSpecialty,
    ProviderLocation
FROM dbo.Claims;

SELECT COUNT(*) AS Total_Providers
FROM dbo.Providers;

SELECT TOP 5 *
FROM dbo.Providers;

SELECT
    C.ClaimID,
    C.PatientID,
    P.PatientAge,
    P.PatientGender,
    P.PatientIncome,
    C.ClaimAmount,
    C.ClaimStatus,
    C.ClaimType
FROM dbo.Claims C
INNER JOIN dbo.Patients P
    ON C.PatientID = P.PatientID;

SELECT COUNT(*) AS Total_Joined_Records
FROM dbo.Claims C
INNER JOIN dbo.Patients P
    ON C.PatientID = P.PatientID;

SELECT
    C.ClaimID,
    C.ProviderID,
    P.ProviderSpecialty,
    P.ProviderLocation,
    C.ClaimAmount,
    C.ClaimStatus,
    C.ClaimType
FROM dbo.Claims C
INNER JOIN dbo.Providers P
    ON C.ProviderID = P.ProviderID;

SELECT COUNT(*) AS Total_Joined_Records
FROM dbo.Claims C
INNER JOIN dbo.Providers P
    ON C.ProviderID = P.ProviderID;

SELECT
    C.ClaimID,
    C.PatientID,
    P.PatientAge,
    P.PatientGender,
    C.ClaimAmount,
    C.ClaimStatus
FROM dbo.Claims C
LEFT JOIN dbo.Patients P
    ON C.PatientID = P.PatientID;

    SELECT
    C.ClaimID,
    C.PatientID,
    C.ClaimAmount,
    C.ClaimStatus
FROM dbo.Claims C
LEFT JOIN dbo.Patients P
    ON C.PatientID = P.PatientID
WHERE P.PatientID IS NULL;

SELECT
    COUNT(*) AS Missing_Patient_Records
FROM dbo.Claims C
LEFT JOIN dbo.Patients P
    ON C.PatientID = P.PatientID
WHERE P.PatientID IS NULL;

SELECT
    C.ClaimID,
    C.ClaimDate,
    C.PatientID,
    P.PatientAge,
    P.PatientGender,
    P.PatientIncome,
    C.ProviderID,
    PR.ProviderSpecialty,
    PR.ProviderLocation,
    C.ClaimAmount,
    C.ClaimStatus,
    C.ClaimType
FROM dbo.Claims C

INNER JOIN dbo.Patients P
    ON C.PatientID = P.PatientID

INNER JOIN dbo.Providers PR
    ON C.ProviderID = PR.ProviderID;

SELECT
    PR.ProviderSpecialty,
    C.ClaimStatus,
    COUNT(*) AS Total_Claims,
    SUM(C.ClaimAmount) AS Total_Claim_Amount,
    AVG(C.ClaimAmount) AS Average_Claim_Amount
FROM dbo.Claims C

INNER JOIN dbo.Providers PR
    ON C.ProviderID = PR.ProviderID

GROUP BY
    PR.ProviderSpecialty,
    C.ClaimStatus

ORDER BY
    PR.ProviderSpecialty,
    Total_Claims DESC;


CREATE PROCEDURE sp_GetPatientClaimReport
AS
BEGIN
    SELECT
        P.PatientID,
        P.PatientAge,
        P.PatientGender,
        COUNT(C.ClaimID) AS Total_Claims,
        SUM(C.ClaimAmount) AS Total_Claim_Amount,

        SUM(CASE
            WHEN C.ClaimStatus = 'Approved' THEN 1
            ELSE 0
        END) AS Approved_Claims,

        SUM(CASE
            WHEN C.ClaimStatus = 'Denied' THEN 1
            ELSE 0
        END) AS Denied_Claims,

        SUM(CASE
            WHEN C.ClaimStatus = 'Pending' THEN 1
            ELSE 0
        END) AS Pending_Claims

    FROM dbo.Patients P
    INNER JOIN dbo.Claims C
        ON P.PatientID = C.PatientID

    GROUP BY
        P.PatientID,
        P.PatientAge,
        P.PatientGender;
END;
GO


EXEC sp_GetPatientClaimReport;

EXEC sp_GetPatientClaimReport;

SELECT TOP 10
    P.PatientID,
    P.PatientAge,
    P.PatientGender,
    COUNT(C.ClaimID) AS Total_Claims,
    SUM(C.ClaimAmount) AS Total_Claim_Amount,
    AVG(C.ClaimAmount) AS Average_Claim_Amount
FROM dbo.Patients P
INNER JOIN dbo.Claims C
    ON P.PatientID = C.PatientID
GROUP BY
    P.PatientID,
    P.PatientAge,
    P.PatientGender
ORDER BY
    Total_Claim_Amount DESC;

SELECT
    PR.ProviderID,
    PR.ProviderSpecialty,
    PR.ProviderLocation,
    COUNT(C.ClaimID) AS Total_Claims,
    SUM(C.ClaimAmount) AS Total_Claim_Amount,
    AVG(C.ClaimAmount) AS Average_Claim_Amount,

    SUM(CASE
        WHEN C.ClaimStatus = 'Approved' THEN 1
        ELSE 0
    END) AS Approved_Claims,

    SUM(CASE
        WHEN C.ClaimStatus = 'Denied' THEN 1
        ELSE 0
    END) AS Denied_Claims

FROM dbo.Providers PR
INNER JOIN dbo.Claims C
    ON PR.ProviderID = C.ProviderID

GROUP BY
    PR.ProviderID,
    PR.ProviderSpecialty,
    PR.ProviderLocation

ORDER BY Total_Claim_Amount DESC;


WITH MonthlyClaims AS
(
    SELECT
        YEAR(ClaimDate) AS ClaimYear,
        MONTH(ClaimDate) AS ClaimMonth,
        SUM(ClaimAmount) AS Total_Claim_Amount
    FROM dbo.Claims
    GROUP BY
        YEAR(ClaimDate),
        MONTH(ClaimDate)
),
MonthlyComparison AS
(
    SELECT
        ClaimYear,
        ClaimMonth,
        Total_Claim_Amount,

        LAG(Total_Claim_Amount) OVER
        (
            ORDER BY ClaimYear, ClaimMonth
        ) AS Previous_Month_Amount

    FROM MonthlyClaims
)
SELECT
    ClaimYear,
    ClaimMonth,
    Total_Claim_Amount,
    Previous_Month_Amount,

    Total_Claim_Amount - Previous_Month_Amount
        AS Amount_Difference

FROM MonthlyComparison
ORDER BY ClaimYear, ClaimMonth;

SELECT
    SUM(CASE WHEN ClaimID IS NULL THEN 1 ELSE 0 END) AS Null_ClaimID,
    SUM(CASE WHEN PatientID IS NULL THEN 1 ELSE 0 END) AS Null_PatientID,
    SUM(CASE WHEN ProviderID IS NULL THEN 1 ELSE 0 END) AS Null_ProviderID,
    SUM(CASE WHEN ClaimAmount IS NULL THEN 1 ELSE 0 END) AS Null_ClaimAmount,
    SUM(CASE WHEN ClaimDate IS NULL THEN 1 ELSE 0 END) AS Null_ClaimDate,
    SUM(CASE WHEN ClaimStatus IS NULL THEN 1 ELSE 0 END) AS Null_ClaimStatus
FROM dbo.Claims;


SELECT
    ClaimID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Claims
GROUP BY ClaimID
HAVING COUNT(*) > 1;

SELECT *
FROM dbo.Claims
WHERE ClaimAmount IS NULL
   OR ClaimAmount <= 0;

SELECT *
FROM dbo.Claims
WHERE PatientAge < 0
   OR PatientAge > 120
   OR PatientAge IS NULL;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT ClaimID) AS Unique_Claims,
    COUNT(DISTINCT PatientID) AS Unique_Patients,
    COUNT(DISTINCT ProviderID) AS Unique_Providers,
    SUM(CASE WHEN ClaimAmount <= 0 THEN 1 ELSE 0 END) AS Invalid_Amounts,
    SUM(CASE WHEN PatientAge < 0 OR PatientAge > 120 THEN 1 ELSE 0 END) AS Invalid_Ages
FROM dbo.Claims;


SELECT
    COUNT(*) AS Total_Claims,

    COUNT(DISTINCT PatientID) AS Total_Patients,

    COUNT(DISTINCT ProviderID) AS Total_Providers,

    SUM(ClaimAmount) AS Total_Claim_Amount,

    CAST(AVG(ClaimAmount) AS DECIMAL(18,2))
        AS Average_Claim_Amount,

    SUM(CASE
        WHEN ClaimStatus = 'Approved' THEN 1
        ELSE 0
    END) AS Approved_Claims,

    SUM(CASE
        WHEN ClaimStatus = 'Denied' THEN 1
        ELSE 0
    END) AS Denied_Claims,

    SUM(CASE
        WHEN ClaimStatus = 'Pending' THEN 1
        ELSE 0
    END) AS Pending_Claims,

    CAST(
        SUM(CASE WHEN ClaimStatus = 'Approved' THEN 1.0 ELSE 0 END)
        * 100 / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Approval_Rate_Percentage

FROM dbo.Claims;


USE HealthInsuranceDB;
GO

CREATE VIEW dbo.vw_HealthInsuranceDashboard
AS
SELECT
    C.ClaimID,
    C.PatientID,
    C.ProviderID,
    C.ClaimDate,
    C.ClaimAmount,
    C.ClaimStatus,
    C.ClaimType,
    C.ClaimSubmissionMethod,
    C.PatientAge,
    C.PatientGender,
    C.AgeGroup,
    C.ClaimAmountBand,
    P.PatientIncome,
    P.PatientMaritalStatus,
    P.PatientEmploymentStatus,
    PR.ProviderSpecialty,
    PR.ProviderLocation
FROM dbo.Claims C

LEFT JOIN dbo.Patients P
    ON C.PatientID = P.PatientID

LEFT JOIN dbo.Providers PR
    ON C.ProviderID = PR.ProviderID;
GO


SELECT TOP 10 *
FROM dbo.vw_HealthInsuranceDashboard;


SELECT COUNT(*) AS Total_Records
FROM dbo.vw_HealthInsuranceDashboard;






USE HealthInsuranceDB;
GO

-- 1. Total Claims
SELECT COUNT(*) AS TotalClaims
FROM Claims;

-- 2. Total Claim Amount
SELECT SUM(ClaimAmount) AS TotalClaimAmount
FROM Claims;

-- 3. Average Claim Amount
SELECT AVG(ClaimAmount) AS AverageClaimAmount
FROM Claims;

-- 4. Claim Status Analysis
SELECT
    ClaimStatus,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalAmount
FROM Claims
GROUP BY ClaimStatus;

-- 5. Provider Specialty Analysis
SELECT
    ProviderSpecialty,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalAmount
FROM Claims
GROUP BY ProviderSpecialty;


-- 6. Claim Type Analysis
SELECT
    ClaimType,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalClaimAmount
FROM Claims
GROUP BY ClaimType
ORDER BY TotalClaims DESC;


-- 7. Submission Method Analysis
SELECT
    ClaimSubmissionMethod,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalClaimAmount
FROM Claims
GROUP BY ClaimSubmissionMethod
ORDER BY TotalClaims DESC;


-- 8. Age Group Analysis
SELECT
    AgeGroup,
    COUNT(*) AS TotalClaims,
    AVG(ClaimAmount) AS AverageClaimAmount
FROM Claims
GROUP BY AgeGroup
ORDER BY TotalClaims DESC;


-- 9. Gender Analysis
SELECT
    PatientGender,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalClaimAmount
FROM Claims
GROUP BY PatientGender;


-- 10. Claim Amount Band Analysis
SELECT
    ClaimAmountBand,
    COUNT(*) AS TotalClaims,
    SUM(ClaimAmount) AS TotalClaimAmount
FROM Claims
GROUP BY ClaimAmountBand;


-- 11. Invalid Age Analysis
SELECT
    InvalidAgeFlag,
    COUNT(*) AS TotalRecords
FROM Claims
GROUP BY InvalidAgeFlag;


-- 12. Invalid Claim Amount Analysis
SELECT
    InvalidClaimAmountFlag,
    COUNT(*) AS TotalRecords
FROM Claims
GROUP BY InvalidClaimAmountFlag;


-- 13. Invalid Income Analysis
SELECT
    InvalidIncomeFlag,
    COUNT(*) AS TotalRecords
FROM Claims
GROUP BY InvalidIncomeFlag;


-- 14. Missing Values Analysis
SELECT
    SUM(CASE WHEN PatientID IS NULL THEN 1 ELSE 0 END) AS MissingPatientID,
    SUM(CASE WHEN ProviderID IS NULL THEN 1 ELSE 0 END) AS MissingProviderID,
    SUM(CASE WHEN ClaimAmount IS NULL THEN 1 ELSE 0 END) AS MissingClaimAmount,
    SUM(CASE WHEN ClaimDate IS NULL THEN 1 ELSE 0 END) AS MissingClaimDate
FROM Claims;


-- 15. Duplicate Claim ID Analysis
SELECT
    ClaimID,
    COUNT(*) AS DuplicateCount
FROM Claims
GROUP BY ClaimID
HAVING COUNT(*) > 1;