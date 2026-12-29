-- ============================================================
-- IntegrationDB :: Integration.vw_ERP_PrintCards
-- ============================================================
CREATE OR ALTER VIEW [Integration].[vw_ERP_PrintCards]
AS
SELECT
    CAST(IdPrint AS NVARCHAR(50)) AS IdPrint,
    CAST(UpColor AS DECIMAL(18, 4)) AS UpColor,
    CAST(DownColor AS DECIMAL(18, 4)) AS DownColor,
    CAST(Varnished AS BIT) AS Varnished,
    CAST(Lithography AS BIT) AS Lithography,
    CAST(QalebSazi AS BIT) AS QalebSazi,
    CAST(Gold AS BIT) AS Gold,
    CAST(uv AS BIT) AS uv,
    CAST(Cellophane AS BIT) AS Cellophane,
    CAST(FittingBox AS BIT) AS FittingBox,
    CAST(Windowich AS BIT) AS Windowich,
    CAST(LocalUV AS BIT) AS LocalUV,
    CAST(LocalVarnished AS BIT) AS LocalVarnished,
    CAST(DiCut AS BIT) AS DiCut,
    CAST(OutstandingDiCut AS BIT) AS OutstandingDiCut,
    CAST(UVPrint AS BIT) AS UVPrint,
    CAST(silver AS BIT) AS silver
FROM [Tadvin].[vw_PrintCards];
GO
