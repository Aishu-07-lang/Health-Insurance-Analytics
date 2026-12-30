USE [HealthInsuranceDB]
GO

/****** Object:  View [dbo].[vw_HealthInsuranceDashboard]    Script Date: 29-12-2026 21:26:04 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[vw_HealthInsuranceDashboard]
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
    PR.ProviderLocation,
    C.DiagnosisCode,
C.ProcedureCode,
C.ClaimYear,
C.ClaimMonth,
C.ClaimMonthName,
C.ClaimQuarter,
C.InvalidAgeFlag,
C.InvalidClaimAmountFlag,
C.InvalidIncomeFlag
FROM dbo.Claims C

LEFT JOIN dbo.Patients P
    ON C.PatientID = P.PatientID

LEFT JOIN dbo.Providers PR
    ON C.ProviderID = PR.ProviderID;

GO


