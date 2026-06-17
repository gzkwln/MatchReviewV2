USE [WRKMATCHREVIEW]
GO
/****** Object:  StoredProcedure [dbo].[webAssociationSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webAssociationSel]
@AssociationID int
AS
BEGIN

EXEC WRKMATCHREVIEW.dbo.webAssociationTableSel @AssociationID -- creates Association_Batch<zCheckWithinGroup>_<AssociationID>
EXEC WRKMATCHREVIEW.dbo.webAssociationTableDetailUnionSel @AssociationID -- creates Association_Batch<zCheckWithinGroup>_DetailUnion_<AssociationID>
EXEC WRKMATCHREVIEW.dbo.webAssociationTableDetailSel @AssociationID -- uses Association_Batch<zCheckWithinGroup>_DetailUnion_<AssociationID>, creates Association_Batch<zCheckWithinGroup>_Detail_<AssociationID> and drops the DetailUnion
EXEC WRKMATCHREVIEW.dbo.webAssociationTableStuffedSel @AssociationID -- creates Association_Batch<zCheckWithinGroup>_DetailStuffed_<AssociationID>


END
GO
/****** Object:  StoredProcedure [dbo].[webAssociationTableDetailSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webAssociationTableDetailSel]
    @AssociationID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AssociationIDStr NVARCHAR(50) = CAST(@AssociationID AS NVARCHAR(50));
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @zCheckWithinGroup NVARCHAR(50);

    /* Get zCheckWithinGroup */
    SELECT @zCheckWithinGroup =
        CASE WHEN zCheckWithinGroup IS NULL THEN ''
             ELSE '_Batch' + CAST(zCheckWithinGroup AS NVARCHAR(10)) END
    FROM WRKMATCHREVIEW.dbo.Association
    WHERE AssociationID = @AssociationID;

    /* Table names */
    DECLARE @UnionTable NVARCHAR(200) =
        QUOTENAME('Association' + @zCheckWithinGroup + 'DetailUnion_' + @AssociationIDStr);

    DECLARE @TargetTable NVARCHAR(200) =
        QUOTENAME('Association' + @zCheckWithinGroup + 'Detail_' + @AssociationIDStr);

    /* Drop target */
    SET @SQL = 'DROP TABLE IF EXISTS ' + @TargetTable + ';';
    EXEC sp_executesql @SQL;

    /* Main transformation */
    
SET @SQL = '
WITH Multiple AS (
    SELECT PrimaryKey, [Policy]
    FROM ' + @UnionTable + '
    GROUP BY PrimaryKey, [Policy]
    HAVING COUNT(*) > 1
),

ToBeAggregated AS (
    SELECT s.*
    FROM ' + @UnionTable + ' s
    INNER JOIN Multiple m
        ON m.PrimaryKey = s.PrimaryKey
        AND m.[Policy] = s.[Policy]
),

NotAggregated AS (
    SELECT s.*
    FROM ' + @UnionTable + ' s
    LEFT JOIN Multiple m
        ON m.PrimaryKey = s.PrimaryKey
        AND m.[Policy] = s.[Policy]
    WHERE m.PrimaryKey IS NULL
)

SELECT *
INTO ' + @TargetTable + '
FROM (
    SELECT 
        A.PrimaryKey,
        A.[Policy],
        STRING_AGG(A.GroupNumber, ''; '') AS GroupNumbers,
        STRING_AGG(A.BaseScore, ''; '') AS GroupScores
    FROM ToBeAggregated A
    GROUP BY A.PrimaryKey, A.[Policy]

    UNION ALL

    SELECT 
        PrimaryKey,
        [Policy],
        CAST(GroupNumber AS NVARCHAR(MAX)),
        CAST(BaseScore AS NVARCHAR(MAX))
    FROM NotAggregated
) x;
';


    EXEC sp_executesql @SQL;

    /* Cleanup */
    SET @SQL = '
    DROP TABLE IF EXISTS ' + @UnionTable + ';
    ';
    EXEC sp_executesql @SQL;

END
GO
/****** Object:  StoredProcedure [dbo].[webAssociationTableDetailUnionSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webAssociationTableDetailUnionSel]
    @AssociationID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AssociationIDStr NVARCHAR(50) = CAST(@AssociationID AS NVARCHAR(50));
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @UnionSQL NVARCHAR(MAX);
    DECLARE @zCheckWithinGroup NVARCHAR(50);

    /* Get zCheckWithinGroup */
    SELECT @zCheckWithinGroup =
        CASE 
            WHEN zCheckWithinGroup IS NULL THEN ''
            ELSE '_Batch' + CAST(zCheckWithinGroup AS NVARCHAR(10))
        END
    FROM WRKMATCHREVIEW.dbo.Association
    WHERE AssociationID = @AssociationID;

    /* Target table name */
    DECLARE @TargetTable NVARCHAR(200) =
        QUOTENAME('Association' + @zCheckWithinGroup + 'DetailUnion_' + @AssociationIDStr);

    /* Drop existing */
    SET @SQL = 'DROP TABLE IF EXISTS ' + @TargetTable + ';';
    EXEC sp_executesql @SQL;

    /* Build UNION query */
    SELECT @UnionSQL = STRING_AGG(QueryPart, ' UNION ALL ')
    FROM (
        SELECT 
            CAST('
            SELECT 
                ''' + ad.MatchPolicyName + ''' AS Policy,
                WRKMATCHREVIEW.dbo.boaGetWord(a.' + QUOTENAME(ad.PrimaryKey) + ',1) 
                    + ''_'' + WRKMATCHREVIEW.dbo.boaGetWord(a.' + QUOTENAME(ad.PrimaryKey) + ',2) AS zSource,
                WRKMATCHREVIEW.dbo.boaGetWord(a.' + QUOTENAME(ad.PrimaryKey) + ',1) AS zSystem,
                WRKMATCHREVIEW.dbo.boaGetWord(a.' + QUOTENAME(ad.PrimaryKey) + ',3) AS KeyField,
                a.' + QUOTENAME(ad.PrimaryKey) + ' AS PrimaryKey,
                a.' + QUOTENAME(ad.GroupNumber) + ' AS GroupID,
                CONVERT(NVARCHAR(50), a.' + QUOTENAME(ad.GroupScore) + ') AS BaseScore,
                DENSE_RANK() OVER (ORDER BY a.' + QUOTENAME(ad.GroupNumber) + ') AS GroupNumber
            FROM ' + 
                /* Support multi-database */
                QUOTENAME(ISNULL(ad.DatabaseName, DB_NAME())) + '.dbo.' + QUOTENAME(ad.MatchOutputTable) + ' a
            INNER JOIN (
                SELECT ' + QUOTENAME(ad.GroupNumber) + ' AS ValidGroup
                FROM ' + QUOTENAME(ISNULL(ad.DatabaseName, DB_NAME())) + '.dbo.' + QUOTENAME(ad.MatchOutputTable) + '
                GROUP BY ' + QUOTENAME(ad.GroupNumber) + '
                HAVING COUNT(*) <= ' + CAST(ad.MaxGroupCount AS NVARCHAR) + '
            ) v
            ON a.' + QUOTENAME(ad.GroupNumber) + ' = v.ValidGroup
            ' AS NVARCHAR(MAX)) AS QueryPart
        FROM WRKMATCHREVIEW.dbo.AssociationDetail ad
        WHERE ad.AssociationID = @AssociationID
    ) q;

    /* Create final table */
    SET @SQL = '
    SELECT * INTO ' + @TargetTable + '
    FROM (
        ' + @UnionSQL + '
    ) x;';

    EXEC sp_executesql @SQL;

    /* Adjust column types */
    SET @SQL = '
    ALTER TABLE ' + @TargetTable + ' ALTER COLUMN BaseScore VARCHAR(1000);
    ALTER TABLE ' + @TargetTable + ' ALTER COLUMN GroupNumber VARCHAR(1000);';

    EXEC sp_executesql @SQL;

END
GO
/****** Object:  StoredProcedure [dbo].[webAssociationTableSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webAssociationTableSel]
    @AssociationID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @AssociationIDStr NVARCHAR(50) = CAST(@AssociationID AS NVARCHAR(50));
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @zCheckWithinGroup NVARCHAR(50);

    /* Get zCheckWithinGroup */
    SELECT @zCheckWithinGroup =
        CASE WHEN a.zCheckWithinGroup IS NULL THEN ''
             ELSE '_Batch' + CAST(a.zCheckWithinGroup AS NVARCHAR(10)) END
    FROM WRKMATCHREVIEW.dbo.Association a
    WHERE a.AssociationID = @AssociationID;

    /* Drop target table */
    SET @SQL = '
    DROP TABLE IF EXISTS UnionMatchJobs_' + @AssociationIDStr + ';';
    EXEC sp_executesql @SQL;

    /* Build UNION query using STRING_AGG */
    DECLARE @UnionSQL NVARCHAR(MAX);

    SELECT @UnionSQL = STRING_AGG(QueryPart, ' UNION ALL ')
    FROM (
        SELECT 
            '
            SELECT ''' + @AssociationIDStr + ''' AS AssociationID,
                   ''' + ad.MatchOutputTable + ''' AS MatchOutputTableAssociation,
                   DENSE_RANK() OVER (ORDER BY ' + QUOTENAME(ad.GroupNumber) + ') 
                        + ' + CAST(ROW_NUMBER() OVER (ORDER BY ad.MatchOutputTable) * 10000000 AS NVARCHAR) + ' AS GroupNumber,
                   ' + QUOTENAME(ad.PrimaryKey) + ' AS PrimaryKey,
                   0 AS INTERNALID,
                   NULL AS TransitiveClosureJSON
            FROM ' + QUOTENAME(ad.DatabaseName) + '.dbo.' + QUOTENAME(ad.MatchOutputTable) + ' a
            INNER JOIN (
                SELECT ' + QUOTENAME(ad.GroupNumber) + ' AS ValidGroup
                FROM ' + QUOTENAME(ad.DatabaseName) + '.dbo.' + QUOTENAME(ad.MatchOutputTable) + '
                GROUP BY ' + QUOTENAME(ad.GroupNumber) + '
                HAVING COUNT(*) <= ' + CAST(ad.MaxGroupCount AS NVARCHAR) + '
            ) v 
            ON ' + QUOTENAME(ad.GroupNumber) + ' = v.ValidGroup
            ' AS QueryPart
        FROM WRKMATCHREVIEW.dbo.AssociationDetail ad
        INNER JOIN WRKMATCHREVIEW.dbo.Association a
            ON a.AssociationID = ad.AssociationID
        WHERE ad.AssociationID = @AssociationID
    ) q;

    /* Create UnionMatchJobs table */
    SET @SQL = '
    SELECT * INTO UnionMatchJobs_' + @AssociationIDStr + '
    FROM (
        ' + @UnionSQL + '
    ) x;';
    EXEC sp_executesql @SQL;

    /* Assign INTERNALID */
    SET @SQL = '
    WITH CTE AS (
        SELECT INTERNALID,
               RANK() OVER (ORDER BY PrimaryKey) + 900000000 AS NewID
        FROM UnionMatchJobs_' + @AssociationIDStr + '
    )
    UPDATE CTE
    SET INTERNALID = NewID;';
    EXEC sp_executesql @SQL;

    /* Transitive Closure */
    SET @SQL = '
    UPDATE a
    SET TransitiveClosureJSON = (
        SELECT dbo.CLUSTERING(INTERNALID, GroupNumber)
        FROM UnionMatchJobs_' + @AssociationIDStr + '
        GROUP BY AssociationID
    )
    FROM WRKMATCHREVIEW.dbo.Association a
    WHERE a.AssociationID = ' + @AssociationIDStr + ';';
    EXEC sp_executesql @SQL;

    /* Cleanup + Parse JSON */
    SET @SQL = '
    DROP TABLE IF EXISTS TransitiveClosureJSON_UnionMatchJobs_' + @AssociationIDStr + ';

    SELECT *
    INTO TransitiveClosureJSON_UnionMatchJobs_' + @AssociationIDStr + '
    FROM TransitiveClosureJSONParser_Association(' + @AssociationIDStr + ')
    WHERE INTERNALID LIKE ''9%'';
    ';
    EXEC sp_executesql @SQL;

    /* Final output table */
    DECLARE @FinalTable NVARCHAR(200) =
        QUOTENAME('Association' + @zCheckWithinGroup + '_' + @AssociationIDStr);

    SET @SQL = '
    DROP TABLE IF EXISTS ' + @FinalTable + ';

    SELECT DISTINCT
        u.AssociationID,
        t.ClusterID AS GroupNumber,
        u.PrimaryKey,
        u.INTERNALID
    INTO ' + @FinalTable + '
    FROM TransitiveClosureJSON_UnionMatchJobs_' + @AssociationIDStr + ' t
    INNER JOIN UnionMatchJobs_' + @AssociationIDStr + ' u
        ON u.INTERNALID = t.INTERNALID;

    DROP TABLE IF EXISTS UnionMatchJobs_' + @AssociationIDStr + ';
    DROP TABLE IF EXISTS TransitiveClosureJSON_UnionMatchJobs_' + @AssociationIDStr + ';
    ';
    EXEC sp_executesql @SQL;

END
GO
/****** Object:  StoredProcedure [dbo].[webAssociationTableStuffedSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webAssociationTableStuffedSel]
    @AssociationID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sql NVARCHAR(MAX) = ''
    DECLARE @DynamicCols NVARCHAR(MAX) = ''
    DECLARE @DynamicJoins NVARCHAR(MAX) = ''
    DECLARE @zCheckWithinGroup NVARCHAR(10)

    -- Get Batch suffix
    SELECT @zCheckWithinGroup =
        CASE WHEN zCheckWithinGroup IS NULL THEN ''
             ELSE '_Batch' + CAST(zCheckWithinGroup AS NVARCHAR) END
    FROM WRKMATCHREVIEW.dbo.Association
    WHERE AssociationID = @AssociationID

    -- Drop table if exists
    SET @Sql = '
    IF OBJECT_ID(''Association' + @zCheckWithinGroup + 'DetailStuffed_' + CAST(@AssociationID AS NVARCHAR) + ''') IS NOT NULL
        DROP TABLE Association' + @zCheckWithinGroup + 'DetailStuffed_' + CAST(@AssociationID AS NVARCHAR) + '
    '
    EXEC(@Sql)

    ----------------------------------------------------------------
    -- Build ALL joins + columns in ONE pass
    ----------------------------------------------------------------
    DECLARE 
        @AssociationDetailID INT,
        @MatchPolicyName NVARCHAR(100),
        @i INT = 1

    DECLARE cur CURSOR FAST_FORWARD FOR
        SELECT AssociationDetailID, MatchPolicyName
        FROM WRKMATCHREVIEW.dbo.AssociationDetail
        WHERE AssociationID = @AssociationID
        ORDER BY AssociationDetailID

    OPEN cur
    FETCH NEXT FROM cur INTO @AssociationDetailID, @MatchPolicyName

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Columns per AssociationDetail
        SET @DynamicCols += '
          ,GROUP' + CAST(@i AS NVARCHAR) + '.GroupNumbers AS GROUP_NUMBER_' + CAST(@i AS NVARCHAR) + '
          ,GROUP' + CAST(@i AS NVARCHAR) + '.GroupScores  AS GROUP_SCORE_' + CAST(@i AS NVARCHAR)

        -- One JOIN per AssociationDetail
        SET @DynamicJoins += '
        LEFT JOIN Association' + @zCheckWithinGroup + 'Detail_' + CAST(@AssociationID AS NVARCHAR) + ' AS GROUP' + CAST(@i AS NVARCHAR) + '
            ON GROUP' + CAST(@i AS NVARCHAR) + '.PrimaryKey = tp.PrimaryKey
           AND GROUP' + CAST(@i AS NVARCHAR) + '.Policy = ''' + @MatchPolicyName + ''''

        SET @i += 1

        FETCH NEXT FROM cur INTO @AssociationDetailID, @MatchPolicyName
    END

    CLOSE cur
    DEALLOCATE cur

    ----------------------------------------------------------------
    -- Final SINGLE SELECT
    ----------------------------------------------------------------
    SET @Sql = '
    SELECT
        DENSE_RANK() OVER (ORDER BY tp.GroupNumber) AS ASSOCIATION_GROUP_NUMBER
      ,WRKMATCHREVIEW.dbo.boaGetWord(tp.PrimaryKey,1) AS zSystem
      ,WRKMATCHREVIEW.dbo.boaGetWord(tp.PrimaryKey,2) AS zType
      ,WRKMATCHREVIEW.dbo.boaGetWordWithoutSpace(tp.PrimaryKey,3) AS KeyField
      ,WRKMATCHREVIEW.dbo.boaGetWord(tp.PrimaryKey,1) + ''_'' +
       WRKMATCHREVIEW.dbo.boaGetWord(tp.PrimaryKey,2) AS zSource
      ,tp.PrimaryKey
      ' + @DynamicCols + '
    INTO Association' + @zCheckWithinGroup + 'DetailStuffed_' + CAST(@AssociationID AS NVARCHAR) + '
    FROM Association' + @zCheckWithinGroup + '_' + CAST(@AssociationID AS NVARCHAR) + ' tp
    ' + @DynamicJoins

    PRINT @Sql
    EXEC(@Sql)

END
GO
/****** Object:  StoredProcedure [dbo].[webDeployment_Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE [dbo].[webDeployment_Ins]
AS
INSERT INTO ztDeployment (DeploymentID, DeploymentName, FriendlyDeploymentName, [Priority], AddedBy, AddedOn, AddedVia)
SELECT DeploymentID, DeploymentName, DeploymentName, [Priority], 'Auto', getDate(), 'OnLoad' FROM webDeployment_InsSel

-- update if name or priority has changed
UPDATE z
SET DeploymentName = DeploymentNameNew, 
    FriendlyDeploymentName = FriendlyDeploymentNameNew,
	Priority = PriorityNew
--SELECT u.*
FROM ztDeployment z
INNER JOIN webDeployment_UpdSel u ON u.DeploymentID = z.DeploymentID 
WHERE u.DeploymentName <> u.DeploymentNameNew
OR u.FriendlyDeploymentName <> u.FriendlyDeploymentNameNew
OR u.Priority <> u.PriorityNew

GO
/****** Object:  StoredProcedure [dbo].[webGMR_AssignedTo_FillInNameDateUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_AssignedTo_FillInNameDateUpd]

		@zCheckWithinGroup nvarchar(4),
		@zASSOCIATION_GROUP_NUMBER nvarchar(10),
		@boaUserEmail nvarchar(255)

AS
BEGIN

		UPDATE webGMR_AssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = @boaUserEmail ,
		    zAssignedToOn = zAssignedToOnNew

			where zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
			AND zCheckWithinGroup = @zCheckWithinGroup

	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERClusterUserIDsAllUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERClusterUserIDsAllUpd] 
--@zCheckWithinGroup int
AS

BEGIN 

UPDATE ztGMR_ASSOCIATION_GROUP_NUMBER
SET 
Cluster = ztGMR.Cluster

, ClusterReviewerUserID = 
Replace(Replace((
				SELECT UserID
				FROM webClusterReviewerUserIDSel 
				WHERE  webClusterReviewerUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterReviewerUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterReviewerUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterReviewerUserID*/ 
				
, ClusterDoubleCheckerUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterDoubleCheckerUserIDSel 
				WHERE  webClusterDoubleCheckerUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterDoubleCheckerUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterDoubleCheckerUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterDoubleCheckerUserID*/ 

, ClusterValidatorUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidatorUserIDSel 
				WHERE  webClusterValidatorUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidatorUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidatorUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidatorUserID*/ 
, ClusterValidator2UserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidator2UserIDSel 
				WHERE  webClusterValidator2UserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidator2UserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidator2UserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidator2UserID*/ 
, ClusterValidator3UserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidator3UserIDSel 
				WHERE  webClusterValidator3UserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidator3UserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidator3UserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidator3UserID*/ 
				
, ClusterApproverUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterApproverUserIDSel 
				WHERE  webClusterApproverUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterApproverUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterApproverUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterApproverUserID*/ 
				
, ClusterPowerUserUserID = 
Replace(Replace((
				SELECT UserID
				FROM webClusterPowerUserUserIDSel  
				WHERE  webClusterPowerUserUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterPowerUserUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterPowerUserUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterPowerUserUserID*/ 
				
, ClusterAdminUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterAdminUserIDSel
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterAdminUserID*/ 
				

FROM ztGMR_ASSOCIATION_GROUP_NUMBER
INNER JOIN ztGMR ON ztGMR.zCheckWithinGroup = ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup
AND ztGMR.ZASSOCIATION_GROUP_NUMBER = ztGMR_ASSOCIATION_GROUP_NUMBER.ZASSOCIATION_GROUP_NUMBER
--WHERE ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup = @zCheckWithinGroup


-- JFu 21 Jan 2026
DELETE FROM WebClusterWorkflowUserID

INSERT INTO WebClusterWorkflowUserID
SELECT * FROM WebClusterWorkflowUserID_InsSel


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERClusterUserIDsUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERClusterUserIDsUpd] @zCheckWithinGroup int
AS

BEGIN 

UPDATE ztGMR_ASSOCIATION_GROUP_NUMBER
SET 
Cluster = ztGMR.Cluster

, ClusterReviewerUserID = 
Replace(Replace((
				SELECT UserID
				FROM webClusterReviewerUserIDSel 
				WHERE  webClusterReviewerUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterReviewerUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterReviewerUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterReviewerUserID*/ 
				
, ClusterDoubleCheckerUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterDoubleCheckerUserIDSel 
				WHERE  webClusterDoubleCheckerUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterDoubleCheckerUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterDoubleCheckerUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterDoubleCheckerUserID*/ 

, ClusterValidatorUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidatorUserIDSel 
				WHERE  webClusterValidatorUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidatorUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidatorUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidatorUserID*/ 
, ClusterValidator2UserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidator2UserIDSel 
				WHERE  webClusterValidator2UserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidator2UserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidator2UserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidator2UserID*/ 
, ClusterValidator3UserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterValidator3UserIDSel 
				WHERE  webClusterValidator3UserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterValidator3UserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterValidator3UserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterValidator3UserID*/ 
				
, ClusterApproverUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterApproverUserIDSel 
				WHERE  webClusterApproverUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterApproverUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterApproverUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterApproverUserID*/ 
				
, ClusterPowerUserUserID = 
Replace(Replace((
				SELECT UserID
				FROM webClusterPowerUserUserIDSel  
				WHERE  webClusterPowerUserUserIDSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				AND webClusterPowerUserUserIDSel.Cluster = ztGMR.Cluster
				--AND webClusterPowerUserUserIDSel.MatchScenario = ztGMR.Attribute17
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterPowerUserUserID*/ 
				
, ClusterAdminUserID =
Replace(Replace((
				SELECT UserID
				FROM webClusterAdminUserIDSel
				FOR XML path('')
				), '<UserID>', ''), '/UserID>', '') /*AS ClusterAdminUserID*/ 
				

FROM ztGMR_ASSOCIATION_GROUP_NUMBER
INNER JOIN ztGMR ON ztGMR.zCheckWithinGroup = ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup
AND ztGMR.ZASSOCIATION_GROUP_NUMBER = ztGMR_ASSOCIATION_GROUP_NUMBER.ZASSOCIATION_GROUP_NUMBER
WHERE ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup = @zCheckWithinGroup

-- JFu 21 Jan 2026
DELETE FROM WebClusterWorkflowUserID WHERE zCheckWithinGroup = @zCheckWithinGroup

INSERT INTO WebClusterWorkflowUserID
SELECT * FROM WebClusterWorkflowUserID_InsSel WHERE zCheckWithinGroup = @zCheckWithinGroup


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERCountUpdSel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   PROCEDURE [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERCountUpdSel] @zCheckWithinGroup int--, @ZASSOCIATION_GROUP_NUMBER int
AS

-- Step 1: Insert new records into ztGMR_ASSOCIATION_GROUP_NUMBER

INSERT INTO ztGMR_ASSOCIATION_GROUP_NUMBER (zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, Count, CountBP, CountSupplier, CountCustomer)
SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, Count, CountBP, CountSupplier, CountCustomer
FROM webGMR_ASSOCIATION_GROUP_NUMBER_InsSel 
WHERE zCheckWithinGroup = @zCheckWithinGroup 

-- Step 2: Update existing records in ztGMR_ASSOCIATION_GROUP_NUMBER

UPDATE webGMR_ASSOCIATION_GROUP_NUMBER_UpdSel
SET Count = CountNew,
                CountBP = CountBPNew,
    CountSupplier = CountSupplierNew,
    CountCustomer = CountCustomerNew,
                CountBP_ViewOnly = CountBP_ViewOnlyNew
WHERE zCheckWithinGroup = @zCheckWithinGroup

-- Step 3: Delete where ASSOCIATION_GROUP_NUMBER is not existing anymore in ztGMR from the particular batch group
DELETE ztGMR_ASSOCIATION_GROUP_NUMBER
--SELECT * 
FROM ztGMR_ASSOCIATION_GROUP_NUMBER
LEFT OUTER JOIN dbo.ztGMR
ON ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup = ztGMR.zCheckWithinGroup
AND ztGMR_ASSOCIATION_GROUP_NUMBER.zASSOCIATION_GROUP_NUMBER = ztGMR.ZASSOCIATION_GROUP_NUMBER
WHERE ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup = @zCheckWithinGroup
AND ztGMR.zCheckWithinGroup IS NULL


GO
/****** Object:  StoredProcedure [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:          Carole Popp, Jenal Alexander
-- Create date:    20.11.2019
-- Description:     Updates ASSOCIATION_GROUP_RANK when ASSOCIATION_GROUP_RANK = M is split out of a group
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpd] @zCheckWithinGroup         nvarchar(50),
                                                                            @zASSOCIATION_GROUP_NUMBER nvarchar(10)
AS
  BEGIN
	  UPDATE webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel
	  SET    ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew
      WHERE  zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_ASSOCIATION_GROUP_RANK_UndoSplit_RedefineUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:          Carole Popp, Jenal Alexander
-- Create date:		20.11.2019
-- Description:     Updates ASSOCIATION_GROUP_RANK when ASSOCIATION_GROUP_RANK = M is split out of a group
-- =============================================

CREATE PROCEDURE [dbo].[webGMR_ASSOCIATION_GROUP_RANK_UndoSplit_RedefineUpd]
@zCheckWithinGroup int,
@ASSOCIATION_GROUP_NUMBER int

AS
BEGIN
	
	  UPDATE webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel
	  SET    ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew
      WHERE  ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditAssignToIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create PROCEDURE [dbo].[webGMR_AuditAssignToIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'AssignToMe', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_AssignedTo_FillInNameDateUpd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditConfirmIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create PROCEDURE [dbo].[webGMR_AuditConfirmIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'Confirm', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_ConfirmedSetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditDoubleCheckIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditDoubleCheckIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'ToBeDoubleChecked', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zDoubleCheckSetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditRejectIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditRejectIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'Reject', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_RejectedSetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditSentForValidation2Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_AuditSentForValidation2Ins] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'ToBeValidated2', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidation2SetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditSentForValidation3Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditSentForValidation3Ins] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'ToBeValidated3', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidation3SetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditSentForValidationIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_AuditSentForValidationIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'ToBeValidated', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidationSetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditSetAllAsMasterIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditSetAllAsMasterIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'SetAllAsMaster', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_UpdateAllAszMasterAndzIDInGroupsUpd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditSubmitForReviewIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditSubmitForReviewIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'SubmitForReview', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_ReadyForReviewSetTo1Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditUndoAssignmentIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create PROCEDURE [dbo].[webGMR_AuditUndoAssignmentIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'UndoAssignment', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_UndoAssignedTo_FillInNameDateUpd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditUndoDoubleCheckIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_AuditUndoDoubleCheckIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'UndoDoubleCheck', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zDoubleCheckSetTo0Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditUndoSentForValidation2Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create PROCEDURE [dbo].[webGMR_AuditUndoSentForValidation2Ins] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'UndoValidation2', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidation2SetTo0Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditUndoSentForValidation3Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_AuditUndoSentForValidation3Ins] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'UndoValidation3', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidation3SetTo0Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AuditUndoSentForValidationIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_AuditUndoSentForValidationIns] @boaUserID nvarchar(50), @zCheckWithinGroup nvarchar(50), @ZASSOCIATION_GROUP_NUMBER nvarchar(50)
AS

DECLARE @zSource nvarchar(50)
DECLARE @Number nvarchar(50)
DECLARE @NewID uniqueidentifier
DECLARE @boaAuditID nvarchar(50)

BEGIN

DECLARE cur CURSOR LOCAL for

SELECT zSource, Number, NEWID()
FROM ztGMR 
WHERE zCheckWithinGroup = @zCheckWithinGroup AND ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER

OPEN cur;

FETCH NEXT FROM cur into @zSource, @Number, @NewID
WHILE @@FETCH_STATUS = 0
      BEGIN

--print @zSource
--print @Number
--print @NewID


INSERT INTO [ztGMR#Audit] ([boaAuditProcessToken], [boaAuditUserID], [boaAuditPageID], [boaAuditEvent], [boaAuditDateCreated], [zCheckWithinGroup], [zSource], [Number]) 
VALUES (@NewID, @boaUserID, 'b6f42c54-8398-4f9c-a3c8-d5e6f9340774', N'UndoValidation', CONVERT(datetime2, GETDATE(), 120), @zCheckWithinGroup, @zSource, @Number)


SET @boaAuditID = (SELECT boaAuditID FROM ztGMR#Audit WHERE boaAuditProcessToken = @NewID)

INSERT INTO [ztGMR#AuditProcedure] ([boaAuditID]/*,[boaAuditSequence],[boaAuditProcedureCounter]*/,[boaAuditProcedureType],[boaAuditProcedureName])
VALUES (@boaAuditID, 'StoredProcedure', 'webGMR_zSentForValidationSetTo0Upd')


 FETCH NEXT FROM cur into @zSource, @Number, @NewID
      END;

    CLOSE cur;

    DEALLOCATE cur; 


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:          Carole Popp
-- Create date:		20191121
-- Description:     Automatically fills the zSubordinateTo and the zID Field from the selected Subordinate Record,
--					as long as only one Master is in the Group.
-- =============================================

CREATE PROCEDURE [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpd]
@zCheckWithinGroup nvarchar(50),
@zSource nvarchar(50),
@Number nvarchar(50)
AS
BEGIN
UPDATE webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel
SET zSubordinateTo = zSubordinateToNew,
	zID = zIDNew
WHERE zCheckWithinGroup = @zCheckWithinGroup AND
	  zSource = @zSource AND
	  [Number] = @Number
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_BackupTable]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE procedure [dbo].[webGMR_BackupTable]
	@TableName nvarchar(255)
AS

/*
Author:			John Furzeman
Creation Date:	14 Oct 2025
Description:	backup specified table with timestamp
*/

	DECLARE @BackupTableName nvarchar(255) = @TableName + '_bak_' + format(getDate(),'yyyyMMdd_HHmm');

	DECLARE @SQL nvarchar(max) = 'SELECT * INTO ' + @BackupTableName + ' FROM ' + @TableName;
	
	EXEC sp_executesql @SQL;

GO
/****** Object:  StoredProcedure [dbo].[webGMR_BackupTableArchiveUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE PROCEDURE [dbo].[webGMR_BackupTableArchiveUpd] @TableName nvarchar(100)
  AS
  UPDATE ztGMR_BackupTables
  SET zArchive = 1
  WHERE TableName = @TableName
GO
/****** Object:  StoredProcedure [dbo].[webGMR_BackupTableUndoArchiveUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE PROCEDURE [dbo].[webGMR_BackupTableUndoArchiveUpd] @TableName nvarchar(100)
  AS
  UPDATE ztGMR_BackupTables
  SET zArchive = 0
  WHERE TableName = @TableName
GO
/****** Object:  StoredProcedure [dbo].[webGMR_BPDD_MasterSystem_AutomaticFlagsInfoUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE PROCEDURE [dbo].[webGMR_BPDD_MasterSystem_AutomaticFlagsInfoUpd]
	@zCheckWithinGroup nvarchar(10), @ZASSOCIATION_GROUP_NUMBER nvarchar(10)
AS



/* Update S/4 CUST/SUPP same as the BP record */
UPDATE webGMR_Selection_BPDD_MasterSystem_SubordinateDuplicateIdentification_UpdSel
SET zMaster = zMasterNew
   ,zSubordinate = zSubordinateNew
   ,zSubordinateTo = zSubordinateToNew
   ,zDuplicate = zDuplicateNew
   ,zDuplicateTo = zDuplicateToNew
   ,ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew -- move S/4 CUST/SUPP into same group as BP 
   ,ZASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew
   ,zID = zIDNew
   ,[Status] = StatusNew
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND zASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Comments_ByRecordEmailSentUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		Carole Popp
-- Create date: 20190903
-- Description:	Set the EmailSentOn field to the date and time of when Send Email has been clicked on.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Comments_ByRecordEmailSentUpd]

		@zCheckWithinGroup nvarchar(50),
		@Number nvarchar(50),
		@zSource nvarchar(50),
		@boaUserEmail nvarchar(255)	,
		@ID	int

AS
BEGIN
		UPDATE ztGMR_Comments

		SET EMailSentOn = getdate() 
		    
			where Number = @Number
			AND zSource = @zSource
			AND zCheckWithinGroup = @zCheckWithinGroup
			AND ID = @ID

	
END





GO
/****** Object:  StoredProcedure [dbo].[webGMR_Comments_ByRecordResponseSentUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- =============================================
-- Author:		Carole Popp
-- Create date: 20190903
-- Description:	Set the ResponseSentOn field to the date and time of when Send Email has been clicked on.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Comments_ByRecordResponseSentUpd]

		@zCheckWithinGroup nvarchar(50),
		@Number nvarchar(50),
		@zSource nvarchar(50),
		@boaUserEmail nvarchar(255)	,
		@ID	int

AS
BEGIN
		UPDATE ztGMR_Comments

		SET ResponseSentOn = getdate() 
		    
			where Number = @Number
			AND zSource = @zSource
			AND zCheckWithinGroup = @zCheckWithinGroup
			AND ID = @ID

	
END






GO
/****** Object:  StoredProcedure [dbo].[webGMR_Comments_IdentifiedGroupEmailSentUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:    Carole Popp
-- Create date: 20190903
-- Description:  Set the EmailSentOn field to the date and time of when Send Email has been clicked on.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Comments_IdentifiedGroupEmailSentUpd] @zCheckWithinGroup         nvarchar(50),
                                                                              @zID 			nvarchar(50),
                                                                              @boaUserEmail                 nvarchar(255),
                                                                              @ID                        int
AS
  BEGIN
      UPDATE ztGMR_Comments
      SET    EMailSentOn = Getdate()
      where  zID = @zID
             AND zCheckWithinGroup = @zCheckWithinGroup
             AND ID = @ID
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Comments_IdentifiedGroupResponseSentUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


  
-- =============================================
-- Author:    Carole Popp
-- Create date: 20190903
-- Description:  Set the ResponseSentOn field to the date and time of when Send Email has been clicked on.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Comments_IdentifiedGroupResponseSentUpd] @zCheckWithinGroup         nvarchar(50),
                                                                                 @zID 		 	nvarchar(50),
                                                                                 @boaUserEmail                 nvarchar(255),
                                                                                 @ID                        int
AS
  BEGIN
      UPDATE ztGMR_Comments
      SET    ResponseSentOn = Getdate()
      where  zID = @zID
             AND zCheckWithinGroup = @zCheckWithinGroup
             AND ID = @ID
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_ConfirmedSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_ConfirmedSetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int,
                @boaUserEmail nvarchar(255)

AS
BEGIN
UPDATE webGMR_ConfirmedSetTo1UpdSel

SET zConfirmed = zConfirmedNew 
, zConfirmedOn = zConfirmedOnNew
, zConfirmedBy = @boaUserEmail
, zDoubleCheck = zDoubleCheckNew
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup


END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_FlagAttributeBackTo0SplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_FlagAttributeBackTo0SplitUpd]
@zCheckWithinGroup int
AS
BEGIN
UPDATE ztGMR
SET  FlagAttribute01 = 0
	,FlagAttribute02 = 0
	,FlagAttribute03 = 0
	,FlagAttribute04 = 0
	,FlagAttribute05 = 0
	,FlagAttribute06 = 0
	,FlagAttribute07 = 0
	,FlagAttribute08 = 0
	,FlagAttribute09 = 0
	,FlagAttribute10 = 0
	,FlagAttribute11 = 0
	,FlagAttribute12 = 0
	,FlagAttribute13 = 0
	,FlagAttribute14 = 0
	,FlagAttribute15 = 0
	,FlagAttribute16 = 0
	,FlagAttribute17 = 0
	,FlagAttribute18 = 0
	,FlagAttribute19 = 0
	,FlagAttribute20 = 0
	,FlagAttribute21 = 0
	,FlagAttribute22 = 0
	,FlagAttribute23 = 0
	,FlagAttribute24 = 0
	,FlagAttribute25 = 0
	,FlagAttribute26 = 0
	,FlagAttribute27 = 0
	,FlagAttribute28 = 0
	,FlagAttribute29 = 0
	,FlagAttribute30 = 0
FROM ztGMR
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND zMaster = 0 AND zSubordinate = 0 AND zDuplicate = 0
AND zSplit = 1
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_FlagAttributeBackTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_FlagAttributeBackTo0Upd]
@zCheckWithinGroup int, @zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
UPDATE ztGMR
SET  FlagAttribute01 = 0
	,FlagAttribute02 = 0
	,FlagAttribute03 = 0
	,FlagAttribute04 = 0
	,FlagAttribute05 = 0
	,FlagAttribute06 = 0
	,FlagAttribute07 = 0
	,FlagAttribute08 = 0
	,FlagAttribute09 = 0
	,FlagAttribute10 = 0
	,FlagAttribute11 = 0
	,FlagAttribute12 = 0
	,FlagAttribute13 = 0
	,FlagAttribute14 = 0
	,FlagAttribute15 = 0
	,FlagAttribute16 = 0
	,FlagAttribute17 = 0
	,FlagAttribute18 = 0
	,FlagAttribute19 = 0
	,FlagAttribute20 = 0
	,FlagAttribute21 = 0
	,FlagAttribute22 = 0
	,FlagAttribute23 = 0
	,FlagAttribute24 = 0
	,FlagAttribute25 = 0
	,FlagAttribute26 = 0
	,FlagAttribute27 = 0
	,FlagAttribute28 = 0
	,FlagAttribute29 = 0
	,FlagAttribute30 = 0
FROM ztGMR
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND ZASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zMaster = 0 AND zSubordinate = 0 AND zDuplicate = 0
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_MatchReviewUserIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_MatchReviewUserIns] 
AS 
  BEGIN 
    INSERT INTO ztMatchReviewUser
                (email,
                 active)
      SELECT JSON_USERS.email,
             1 AS active
      FROM   JSON_USERS
             LEFT OUTER JOIN (SELECT email
                              FROM   ztMatchReviewUser) ztMatchReviewUser
             ON JSON_USERS.email = ztMatchReviewUser.email
      WHERE  ztMatchReviewUser.email IS NULL
             AND JSON_USERS.name <> 'API User' 
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_MetricsIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webGMR_MetricsIns]
AS

BEGIN
DELETE FROM ztGMR_Metrics WHERE InsertDate = CONVERT(VARCHAR(10), getdate(), 112)
END

BEGIN
INSERT INTO ztGMR_Metrics (InsertDate, zCheckWithinGroup, zSystem, zType, zReviewType, ASSOCIATION_GROUP_RANK, RecordsInGroups, RecordsInOpenGroups, RecordsInAssignedGroups, 
SelectedMasters, SelectedSubordinates, SelectedDuplicates, 
RecordsInReadyForReviewGroups, ReadyForReviewMasters, ReadyForReviewSubordinates, ReadyForReviewDuplicates,
RecordsInRejectedGroups, 
RecordsInConfirmedGroups, ConfirmedMasters, ConfirmedSubordinates, ConfirmedDuplicates,
RecordsInAutoConfirmedGroups, AutoConfirmedMasters, AutoConfirmedSubordinates, AutoConfirmedDuplicates, 
RecordsInSplitPool, SingleRecords, IdentifiedGroupsRecords)
SELECT getdate(), dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK
, Sum(CASE
               WHEN ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS RecordsInGroups
, Sum(CASE
               WHEN ( ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                       OR ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                          AND ( dbo.ztGMR.zRejected = 1 )
                       OR ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS RecordsInOpenGroups
, Sum(CASE
               WHEN ( ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS RecordsInAssignedGroups
, Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS SelectedMasters
, Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS SelectedSubordinates
, Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS SelectedDuplicates
, Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS RecordsInReadyForReviewGroups
, Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 ) THEN 1
               ELSE 0
             END) AS ReadyForReviewMasters
, Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 ) THEN 1
               ELSE 0
             END) AS ReadyForReviewSubordinates
, Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 ) THEN 1
               ELSE 0
             END) AS ReadyForReviewDuplicates
, Sum(CASE
               WHEN ( ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS RecordsInRejectedGroups
, Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS RecordsInConfirmedGroups
, Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS ConfirmedMasters
, Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS ConfirmedSubordinates
, Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS ConfirmedDuplicates
, Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS RecordsInAutoConfirmedGroups
, Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS AutoConfirmedMasters
, Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS AutoConfirmedSubordinates
, Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS AutoConfirmedDuplicates
, Sum(CASE
               WHEN ( ( dbo.ztGMR.zSplit = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                       OR ( dbo.ztGMR.zSplit = 1 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zRejected = 0 )
                       OR ( dbo.ztGMR.zSplit = 1 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zConfirmed = 0 ) ) THEN 1
               ELSE 0
             END) AS RecordsInSplitPool
, Sum(CASE
               WHEN ( ( ASSOCIATION_GROUP_NUMBER IS NULL
                         OR ASSOCIATION_GROUP_NUMBER = 0 )
                      AND ( zSplit = 0 ) ) THEN 1
               ELSE 0
             END) AS SingleRecords
, Sum(CASE
               WHEN ( ( dbo.ztGMR.zReadyForReview = 1 )
                      AND ( dbo.ztGMR.zConfirmed = 1 ) 
					  AND zMaster = 1) THEN 1
               ELSE 0
             END) AS IdentifiedGroupsAndRecords

FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem, ztGMR.zType, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_MoveRecordToGroupUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_MoveRecordToGroupUpd] 
@zSource           nvarchar(50), 
@Number           nvarchar(50),
@zCheckWithinGroup int
AS
  BEGIN
      UPDATE webGMR_MoveRecordToGroupUpdSel
      SET    boaStatus = 4,
             zMoveRecordToGroup = zMoveRecordToGroupNew,
             ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew,
             zASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew,
			 ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew,
             zAssignedTo = zAssignedToNew,
             zAssignedToOn = zAssignedToOnNew,
             [Status] = StatusNew,
			 zSplit = zSplitNew
      WHERE  zSource = @zSource
             AND [Number] = @Number
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_MoveSingleRecordsToGroupUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_MoveSingleRecordsToGroupUpd] 
@zSource           nvarchar(50), 
@zSystem           nvarchar(50), 
@Number           nvarchar(50),
@zNumber           nvarchar(50),
@zCheckWithinGroup int
AS

  BEGIN
/*standalone records without any header like BP entry*/
	IF EXISTS ( SELECT 1 FROM ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL)
		BEGIN
				DELETE ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL
					INSERT INTO ztGMR ([zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus])
					SELECT [zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus] FROM ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL
				DELETE ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL
		END
	ELSE
		BEGIN
			INSERT INTO ztGMR ([zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus])
					SELECT [zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus] FROM ztGMR_SingleRecords where zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL
			DELETE ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber IS NULL
	END
	/*records with headers like BP entries*/
	IF EXISTS ( SELECT 1 FROM ztGMR WHERE zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber)
		BEGIN
				DELETE ztGMR WHERE zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber
					INSERT INTO ztGMR ([zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus])
					SELECT [zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus] FROM ztGMR_SingleRecords WHERE zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber
				DELETE ztGMR_SingleRecords WHERE zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber
		END
	ELSE
		BEGIN
			INSERT INTO ztGMR ([zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus])
					SELECT [zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zLeadSubordinate]
      ,[zSubordinate]
      ,[zDuplicate]
      ,[zSameInstance]
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zSameInstanceTo]
      ,[zID]
      ,[FlagAttribute01]
      ,[Attribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[Attribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[Attribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[Attribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[Attribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[Attribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[Attribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[Attribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[Attribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[Attribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[Attribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[Attribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[Attribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[Attribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[Attribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[Attribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[Attribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[Attribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[Attribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[Attribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[Attribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[Attribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[Attribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[Attribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[Attribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[Attribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[Attribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[Attribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[Attribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[Attribute30]
      ,[zAttribute30]
      ,[zMoveRecordToGroup]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
      ,[GROUP_NUMBER01]
      ,[GROUP_SCORE01]
      ,[GROUP_NUMBER02]
      ,[GROUP_SCORE02]
      ,[GROUP_NUMBER03]
      ,[GROUP_SCORE03]
      ,[GROUP_NUMBER04]
      ,[GROUP_SCORE04]
      ,[GROUP_NUMBER05]
      ,[GROUP_SCORE05]
      ,[GROUP_NUMBER06]
      ,[GROUP_SCORE06]
      ,[GROUP_NUMBER07]
      ,[GROUP_SCORE07]
      ,[GROUP_NUMBER08]
      ,[GROUP_SCORE08]
      ,[GROUP_NUMBER09]
      ,[GROUP_SCORE09]
      ,[GROUP_NUMBER10]
      ,[GROUP_SCORE10]
      ,[GROUP_NUMBER11]
      ,[GROUP_SCORE11]
      ,[GROUP_NUMBER12]
      ,[GROUP_SCORE12]
      ,[GROUP_NUMBER13]
      ,[GROUP_SCORE13]
      ,[GROUP_NUMBER14]
      ,[GROUP_SCORE14]
      ,[GROUP_NUMBER15]
      ,[GROUP_SCORE15]
      ,[GROUP_NUMBER16]
      ,[GROUP_SCORE16]
      ,[GROUP_NUMBER17]
      ,[GROUP_SCORE17]
      ,[GROUP_NUMBER18]
      ,[GROUP_SCORE18]
      ,[GROUP_NUMBER19]
      ,[GROUP_SCORE19]
      ,[GROUP_NUMBER20]
      ,[GROUP_SCORE20]
      ,[zAssignedTo]
      ,[zAssignedToOn]
      ,[zReadyForReview]
      ,[zReadyForReviewOn]
      ,[zConfirmed]
      ,[zConfirmedOn]
      ,[zConfirmedBy]
      ,[zRejected]
      ,[zRejectedOn]
      ,[zRejectedBy]
      ,[zSplit]
      ,[zDoubleCheck]
      ,[Status]
      ,[zHierarchyLevel01]
      ,[zHierarchyLevel02]
      ,[zHierarchyLevel03]
      ,[zHierarchyLevel04]
      ,[zGroupAttribute01]
      ,[zGroupAttribute02]
      ,[zGroupAttribute03]
      ,[zGroupAttribute04]
      ,[zGroupAttribute05]
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[boaStatus] FROM ztGMR_SingleRecords where zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber
			DELETE ztGMR_SingleRecords WHERE zSystem = @zSystem AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup AND zNumber = @zNumber
	END
/*standalone records without any header like BP entry*/
 
 
      UPDATE webGMR_MoveRecordToGroupUpdSel
      SET    boaStatus = 4,
             zMoveRecordToGroup = zMoveRecordToGroupNew,
             ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew,
             zASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew,
			 ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew,
             zAssignedTo = zAssignedToNew,
             zAssignedToOn = zAssignedToOnNew,
             [Status] = StatusNew,
			 zSplit = zSplitNew
      WHERE  zSource = @zSource
             AND [Number] = @Number
             AND zCheckWithinGroup = @zCheckWithinGroup
			 AND zNumber IS NULL
	/*records with headers like BP entries*/
 
	   
	  UPDATE webGMR_MoveRecordToGroupUpdSel
      SET    boaStatus = 4,
             zMoveRecordToGroup = zMoveRecordToGroupNew,
             ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew,
             zASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew,
			 ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew,
             zAssignedTo = zAssignedToNew,
             zAssignedToOn = zAssignedToOnNew,
             [Status] = StatusNew,
			 zSplit = zSplitNew
      WHERE  zSystem = @zSystem
             AND [Number] = @Number
             AND zCheckWithinGroup = @zCheckWithinGroup
			 AND [zNumber] = @zNumber
  END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_ReadyForReviewSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_ReadyForReviewSetTo1Upd] 
	
	@zCheckWithinGroup nvarchar(4),
	@zASSOCIATION_GROUP_NUMBER nvarchar(10)

AS
BEGIN
		UPDATE webGMR_ReadyForReviewSetTo1UpdSel

		SET zReadyForReview = zReadyForReviewNew 
		, zReadyForReviewOn = zReadyForReviewOnNew
		, zRejected = zRejectedNew
		, zRejectedOn = zRejectedOnNew
		, zRejectedBy = zRejectedByNew
		, zConfirmed = zConfirmedNew
		, zConfirmedOn = zConfirmedOnNew
		, zConfirmedBy = zConfirmedByNew
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup
AND ISNULL(zSplit, 0) = 0 --the split record will be ignored


END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_RejectedSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_RejectedSetTo1Upd] 
	
	@zCheckWithinGroup nvarchar(4),
	@zASSOCIATION_GROUP_NUMBER nvarchar(10),
	@boaUserEmail nvarchar(255)

AS
BEGIN
		UPDATE webGMR_RejectedSetTo1UpdSel

		SET zRejected = zRejectedNew 
		, zRejectedOn = zRejectedOnNew
		, zRejectedBy = @boaUserEmail
		, zReadyForReview = zReadyForReviewNew
		, zReadyForReviewOn = zReadyForReviewOnNew
		, zConfirmed = zConfirmedNew
		, zConfirmedOn = zConfirmedOnNew
		, zConfirmedBy = zConfirmedByNew
		
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup
--AND ISNULL(zSplit, 0) = 0 --the split record will be ignored


END




GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRoles_zActive0Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_SecurityRoles_zActive0Ins] @zCheckWithinGroup int, @SecurityRoleName NVARCHAR(100)
AS
BEGIN
UPDATE WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
SET zActive = 0
WHERE zCheckWithinGroup = @zCheckWithinGroup AND
SecurityRoleName = @SecurityRoleName
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRoles_zActive1Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_SecurityRoles_zActive1Ins] @zCheckWithinGroup int, @SecurityRoleName NVARCHAR(100)
AS
BEGIN
UPDATE WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
SET zActive = 1
WHERE zCheckWithinGroup = @zCheckWithinGroup AND
SecurityRoleName = @SecurityRoleName
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRolesUserAssignment_AddUserAllUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_SecurityRolesUserAssignment_AddUserAllUpd] @zCheckWithinGroup int
AS
  BEGIN
      INSERT INTO xtGMR_SecurityRolesUser
                  (zCheckWithinGroup,
                   SecurityRoleName,
                   UserID)
      select xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup,
             xtGMR_SecurityRoles.SecurityRoleName,
             xtGMR_SecurityRolesUserAssignment.UserID
      from   xtGMR_SecurityRolesUserAssignment
             INNER JOIN xtGMR_SecurityRoles
                     ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
             LEFT OUTER JOIN xtGMR_SecurityRolesUser
                          ON xtGMR_SecurityRolesUser.UserID = xtGMR_SecurityRolesUserAssignment.UserID
                             AND xtGMR_SecurityRolesUser.SecurityRoleName = xtGMR_SecurityRoles.SecurityRoleName
							 AND xtGMR_SecurityRolesUser.zCheckWithinGroup = xtGMR_SecurityRoles.zCheckWithinGroup
      WHERE  xtGMR_SecurityRoles.zCheckWithinGroup = @zCheckWithinGroup
             AND xtGMR_SecurityRolesUserAssignment.[Add] = 1
             AND xtGMR_SecurityRolesUserAssignment.[Value] = 'All'
             AND xtGMR_SecurityRolesUser.UserID IS NULL
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRolesUserAssignment_AddUserUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_SecurityRolesUserAssignment_AddUserUpd] @zCheckWithinGroup int
AS
  BEGIN
      INSERT INTO xtGMR_SecurityRolesUser
                  (zCheckWithinGroup,
                   SecurityRoleName,
                   UserID)
      select xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup,
             xtGMR_SecurityRoles.SecurityRoleName,
             xtGMR_SecurityRolesUserAssignment.UserID
      from   xtGMR_SecurityRolesUserAssignment
             INNER JOIN xtGMR_SecurityRoles
                     ON xtGMR_SecurityRoles.SecurityDefinitionValue like '%'
                                                                         + xtGMR_SecurityRolesUserAssignment.[Value]
                                                                         + '%'
                        AND xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
             LEFT OUTER JOIN xtGMR_SecurityRolesUser
                          ON xtGMR_SecurityRolesUser.UserID = xtGMR_SecurityRolesUserAssignment.UserID
                             AND xtGMR_SecurityRolesUser.SecurityRoleName = xtGMR_SecurityRoles.SecurityRoleName
							 AND xtGMR_SecurityRolesUser.zCheckWithinGroup = xtGMR_SecurityRoles.zCheckWithinGroup
      WHERE  xtGMR_SecurityRoles.zCheckWithinGroup = @zCheckWithinGroup
             AND xtGMR_SecurityRolesUserAssignment.[Add] = 1
             AND xtGMR_SecurityRolesUser.UserID IS NULL

  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRolesUserAssignment_RemoveEntryUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_SecurityRolesUserAssignment_RemoveEntryUpd] @zCheckWithinGroup int
AS
BEGIN

DELETE FROM xtGMR_SecurityRolesUserAssignment WHERE zCheckWithinGroup = @zCheckWithinGroup

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRolesUserAssignment_RemoveUserAllUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_SecurityRolesUserAssignment_RemoveUserAllUpd] @zCheckWithinGroup int
AS
  BEGIN
      DELETE a
      FROM   xtGMR_SecurityRolesUser a
             INNER JOIN xtGMR_SecurityRolesUserAssignment
                     ON a.UserID = xtGMR_SecurityRolesUserAssignment.UserID
					 AND a.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
             INNER JOIN xtGMR_SecurityRoles
                     ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
                        AND a.SecurityRoleName = xtGMR_SecurityRoles.SecurityRoleName
      WHERE  xtGMR_SecurityRoles.zCheckWithinGroup = @zCheckWithinGroup
             AND xtGMR_SecurityRolesUserAssignment.[Remove] = 1
             AND xtGMR_SecurityRolesUserAssignment.[Value] = 'All'
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SecurityRolesUserAssignment_RemoveUserUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_SecurityRolesUserAssignment_RemoveUserUpd] @zCheckWithinGroup int
AS
  BEGIN
      DELETE a
      FROM   xtGMR_SecurityRolesUser a
             INNER JOIN xtGMR_SecurityRolesUserAssignment
                     ON a.UserID = xtGMR_SecurityRolesUserAssignment.UserID
					 AND a.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
             INNER JOIN xtGMR_SecurityRoles
                     ON xtGMR_SecurityRoles.SecurityDefinitionValue like '%'
                                                                         + xtGMR_SecurityRolesUserAssignment.[Value]
                                                                         + '%'
                        AND xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUserAssignment.zCheckWithinGroup
                        AND a.SecurityRoleName = xtGMR_SecurityRoles.SecurityRoleName
      WHERE  xtGMR_SecurityRoles.zCheckWithinGroup = @zCheckWithinGroup
             AND xtGMR_SecurityRolesUserAssignment.[Remove] = 1
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_AppendixDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[webGMR_Selection_AppendixDelIns] @zCheckWithinGroup int
AS
BEGIN
/*BPCO BPDD*/
EXEC webGMR_Selection_BankDetails_BPCO_CUST_SUPPDelIns		@zCheckWithinGroup
EXEC webGMR_Selection_CompanyCode_BPCO_CUST_SUPPDelIns		@zCheckWithinGroup
EXEC webGMR_Selection_PurchNSalesOrg_BPCO_CUST_SUPPDelIns	@zCheckWithinGroup
EXEC webGMR_Selection_PartnerFunctions_BPCO_CUST_SUPPDelIns	@zCheckWithinGroup
EXEC webGMR_Selection_TaxNumbers_BPCO_CUST_SUPPDelIns		@zCheckWithinGroup

/*MATN*/
EXEC webGMR_Selection_Description_MATNDelIns				@zCheckWithinGroup
EXEC webGMR_Selection_EAN_MATNDelIns						@zCheckWithinGroup
EXEC webGMR_Selection_UoM_MATNDelIns						@zCheckWithinGroup
EXEC webGMR_Selection_Valuation_MATNDelIns					@zCheckWithinGroup
EXEC webGMR_Selection_Plants_MATNDelIns						@zCheckWithinGroup
EXEC webGMR_Selection_PIR_MATNDelIns						@zCheckWithinGroup
EXEC webGMR_Selection_PurchasingDocument_MATNDelIns			@zCheckWithinGroup
EXEC webGMR_Selection_PurchasingSourceList_MATNDelIns		@zCheckWithinGroup
EXEC webGMR_Selection_SalesOrder_MATNDelIns					@zCheckWithinGroup
EXEC webGMR_Selection_BOMComponent_MATNDelIns				@zCheckWithinGroup
EXEC webGMR_Selection_MaterialToBOMLink_MATNDelIns			@zCheckWithinGroup
EXEC webGMR_Selection_POText_MATNDelIns						@zCheckWithinGroup
EXEC webGMR_Selection_StorageLocation_MATNDelIns			@zCheckWithinGroup

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ASSOCIATION_GROUP_RANK_RedefineUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:         Carole Popp, Jenal Alexander
-- Create date:    20.11.2019
-- Description:    Updates ASSOCIATION_GROUP_RANK when ASSOCIATION_GROUP_RANK = M is split out of a group
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Selection_ASSOCIATION_GROUP_RANK_RedefineUpd] 
@zCheckWithinGroup nvarchar(100)
AS
  ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END


  BEGIN
      UPDATE webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel
      SET    ASSOCIATION_GROUP_RANK = ASSOCIATION_GROUP_RANKNew
      WHERE  zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpd] 
@zCheckWithinGroup as nvarchar(100)
AS
/*
Author: Carole Popp
Date: 20210422
Description: Updates the zMaster, the zSubordiante flags, the zID and the zConfirmedBy (with a temporary value) fields.
Note: register the sp BEFORE the status field update
*/
---------------------------------------------------------------------------------------------------------------------------------------------
BEGIN

  DECLARE @AutoConfirmation int		= (SELECT AutoConfirmation FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @AutoIdentification int	= (SELECT AutoIdentification FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

  IF @AutoConfirmation = 1 OR @AutoIdentification = 1
  BEGIN
  BEGIN
  /*Remove any old AutoConfirmation records and set it to 0 and NULL*/
  UPDATE ztGMR
  SET
   zMaster = 0
  ,zSubordinate = 0
  ,zSubordinateTo = NULL
  ,zLeadSubordinate = 0
  ,zDuplicate = 0
  ,zDuplicateTo = NULL
  ,zID = zSource + '_' + Number
  ,zReadyForReview = 0
  ,zReadyForReviewOn = NULL
  ,zConfirmed = 0
  ,zConfirmedBy = NULL
  ,zConfirmedOn = NULL
  WHERE zConfirmedBy IN ('TemporaryAutoConfirmation', 'AutoConfirmation')
  AND zCheckWithinGroup = @zCheckWithinGroup
  END

  BEGIN
/*Updates the Master*/
UPDATE a
SET zMaster = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 1 ELSE zMaster END ),
zSubordinate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE zSubordinate END ),
zSubordinateTo = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN NULL ELSE zSubordinateTo END ),
zLeadSubordinate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE zLeadSubordinate END ),
zDuplicate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE zDuplicate END ),
zDuplicateTo = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN NULL ELSE zDuplicateTo END ),
zID = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN a.zSource + '_' + a.Number ELSE zID END ),
zConfirmedBy = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 'TemporaryAutoConfirmation' ELSE zConfirmedBy END)
FROM ztGMR a
INNER JOIN webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpdSel NewMaster
ON NewMaster.zCheckWithinGroup = a.zCheckWithinGroup
AND NewMaster.zSource = a.zSource
--AND DSW.[dbo].[boaDropLeadingZeros2](NewMaster.Number) = DSW.[dbo].[boaDropLeadingZeros2](a.Number)
AND NewMaster.Number = a.Number
AND NewMaster.zType = a.zType
WHERE ISNULL(a.zAssignedTo, '') = '' 
AND @zCheckWithinGroup = a.zCheckWithinGroup
END

BEGIN
/*Updates the Subordinate*/
UPDATE a
SET 
zMaster = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE a.zMaster END ),
zSubordinate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 1 ELSE a.zSubordinate END ),
zSubordinateTo = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN UpdatedMaster.zSource + '_' + UpdatedMaster.Number ELSE NULL END ),
zLeadSubordinate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE a.zLeadSubordinate END ),
zDuplicate = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 0 ELSE a.zDuplicate END ),
zDuplicateTo = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN NULL ELSE a.zDuplicateTo END ),
zID = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN UpdatedMaster.zSource + '_' + UpdatedMaster.Number ELSE a.zID END ),
zConfirmedBy = ( CASE WHEN ( @AutoConfirmation = 1 OR @AutoIdentification = 1 ) THEN 'TemporaryAutoConfirmation' ELSE a.zConfirmedBy END)
FROM ztGMR a
INNER JOIN ztGMR UpdatedMaster
ON a.ZASSOCIATION_GROUP_NUMBER = UpdatedMaster.ZASSOCIATION_GROUP_NUMBER
AND a.zCheckWithinGroup = UpdatedMaster.zCheckWithinGroup
WHERE ISNULL(a.zAssignedTo, '') = '' 
--AND a.zMaster = 0 /*CP 20210812: Commented out, else for a delta auto confirmation it would not overwrite it in case the record used to be a Master before. */
AND ISNULL(a.zConfirmedBy, '') <> 'TemporaryAutoConfirmation' /*CP 20210812: This gives only the records out that should be updated as Subordinate and no Master.*/
AND UpdatedMaster.zMaster = 1
AND UpdatedMaster.zConfirmedBy = 'TemporaryAutoConfirmation'
AND @zCheckWithinGroup = a.zCheckWithinGroup
END

BEGIN
/*To be sure that the Master and the Subordinates are in the same group: Removes back the flag from the Masters where the Subordinate was not found*/
UPDATE a
SET zID = NULL,
zMaster = 0,
zConfirmedBy = NULL
FROM ztGMR a
INNER JOIN (select a.zID
from ztGMR a
inner join ztGMR b
on a.zID = b.zID
where b.zMaster = 1
group by a.zID
having Count(*) = 1) as z
ON a.zID = z.zID
WHERE @zCheckWithinGroup = a.zCheckWithinGroup
AND a.zConfirmedBy = 'TemporaryAutoConfirmation'
END

END 
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationUpd] 
@zCheckWithinGroup  as nvarchar(100)
AS
/*

Author:      Carole Popp
Date:		 20210422
Description: Updates the field of the groups where all the records are green to ReadyForReview and Confirmed* fields.

Note: For the AutoIdentification it sets the groups as well to ready for review. If this is not needed, then comment out the check.

Note: The where clause for zConfirmedBy = TemporaryAutoConfirmation has been set in the previous Auto Confirmation stored procedure to only get those that should then be set as zConfirmedBy = AutoConfirmation

Note: register the sp AFTER the status field update

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN

  DECLARE @AutoConfirmation int		= (SELECT AutoConfirmation FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @AutoIdentification int	= (SELECT AutoIdentification FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

  IF @AutoConfirmation = 1 OR @AutoIdentification = 1
  BEGIN
      /*This needs to be updated after the status field update*/
      UPDATE a
      SET    zReadyForReview = ( CASE
                                   WHEN ( @AutoConfirmation = 1
                                           OR @AutoIdentification = 1 ) THEN 1
                                   ELSE 0
                                 END ),
             zReadyForReviewOn = ( CASE
                                     WHEN ( @AutoConfirmation = 1
                                             OR @AutoIdentification = 1 ) THEN Getdate()
                                     ELSE NULL
                                   END ),
             zConfirmed = ( CASE
                              WHEN @AutoConfirmation = 1 THEN 1
                              ELSE 0
                            END ),
             zConfirmedBy = ( CASE
                                WHEN @AutoConfirmation = 1 THEN 'AutoConfirmation'
                                ELSE NULL
                              END ),
             zConfirmedOn = ( CASE
                                WHEN @AutoConfirmation = 1 THEN Getdate()
                                ELSE NULL
                              END )
      FROM   ztGMR a
             INNER JOIN webGMR_GroupStatusSel
                     ON a.zCheckWithinGroup = webGMR_GroupStatusSel.zCheckWithinGroup
                        AND a.zASSOCIATION_GROUP_NUMBER = webGMR_GroupStatusSel.zASSOCIATION_GROUP_NUMBER
      WHERE  GroupStatus = 'CranSoft.Status.Running' and a.zCheckWithinGroup = @zCheckWithinGroup
	  AND a.zConfirmedBy = 'TemporaryAutoConfirmation'
  END 
  END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BackupOfTables]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE   PROCEDURE [dbo].[webGMR_Selection_BackupOfTables]
	@zCheckWithinGroup int
AS
/*
Author:      John Furzeman
Date:		 20251014
Description: Create backups of all the tables - removes complexity and repetition from previous version of procedure
*/
---------------------------------------------------------------------------------------------------------------------------------------------

EXEC webGMR_BackupTable 'ztGMR'
EXEC webGMR_BackupTable 'ztGMR_Comments'

DECLARE @zReviewType nvarchar(50) = (SELECT zReviewType FROM xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
--PRINT @zReviewType

IF @zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD')
BEGIN
	EXEC webGMR_BackupTable 'ztGMR_Appendix_CompanyCode'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_PurchNSalesOrg'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_TaxNumbers'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_BankDetails'
	--EXEC webGMR_BackupTable 'ztGMR_Appendix_PartnerFunctions'
	--EXEC webGMR_BackupTable 'ztGMR_Appendix_ContactPersons'
END

IF @zReviewType = 'MATN'
BEGIN
	EXEC webGMR_BackupTable 'ztGMR_Appendix_Description'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_General'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_UoM'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_Plants'
	EXEC webGMR_BackupTable 'ztGMR_Appendix_PIR'
	--EXEC webGMR_BackupTable 'ztGMR_Appendix_ClassificationData'
	--EXEC webGMR_BackupTable 'ztGMR_Appendix_GlobalAttributes'
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BankDetails_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   Procedure [dbo].[webGMR_Selection_BankDetails_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Inital insert of BPCO, BPDD, CUST, SUPP data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_BP_BankDetails' 
  DECLARE @MatchReviewInput nvarchar(100) = ISNULL((SELECT zMatchReviewInputBankDetail FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup), '')
  IF @MatchReviewInput <> '' BEGIN


  IF @zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_BankDetails
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_BankDetails
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,KNBK_LFBK_TIBAN_BANKS
,KNBK_LFBK_TIBAN_BANKL
,KNBK_LFBK_TIBAN_BANKN
,KNBK_LFBK_TIBAN_IBAN
,KNBK_LFBK_TIBAN_BKONT
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,BANKS AS KNBK_LFBK_TIBAN_BANKS
,BANKL AS KNBK_LFBK_TIBAN_BANKL
,BANKN AS KNBK_LFBK_TIBAN_BANKN
,IBAN  AS KNBK_LFBK_TIBAN_IBAN
,BKONT AS KNBK_LFBK_TIBAN_BKONT
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.PARTNER 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BOMComponent_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_BOMComponent_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_BOMComponent'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_BOMComponent FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_BOMComponent
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_BOMComponent
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,STKO_STLTY
,STKO_STLNR
,STKO_STLAL
,STKO_STKOZ
,STPO_STLNK
,STPO_STPOZ
,STPO_IDNRK
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,STKO_STLTY
,STKO_STLNR
,STKO_STLAL
,STKO_STKOZ
,STPO_STLNK
,STPO_STPOZ
,STPO_IDNRK
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BOMComponent_MATNDelIns_bak20230525]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_BOMComponent_MATNDelIns_bak20230525]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_BOMComponent'

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_BOMComponent
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_BOMComponent
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,STKO_STLTY
,STKO_STLNR
,STKO_STLAL
,STKO_STKOZ
,STPO_STLNK
,STPO_STPOZ
,STPO_IDNRK
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,STKO_STLTY
,STKO_STLNR
,STKO_STLAL
,STKO_STKOZ
,STPO_STLNK
,STPO_STPOZ
,STPO_IDNRK
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BPDD_EarliestDeploymentUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[webGMR_Selection_BPDD_EarliestDeploymentUpd] 
	@zCheckWithinGroup nvarchar(100)
AS

-- Author:		John Furzeman
-- Date:		25 Nov 2025
-- Description: Set deployment information for each record

UPDATE webGMR_Selection_BPDD_EarliestDeploymentUpdSel
SET EarliestDeployment = EarliestDeploymentNew
   ,IsFutureDeployment = IsFutureDeploymentNew
WHERE zCheckWithinGroup = @zCheckWithinGroup
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_BPDD_MasterSystem_AutomaticFlagsInfoUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE   PROCEDURE [dbo].[webGMR_Selection_BPDD_MasterSystem_AutomaticFlagsInfoUpd]
	@zCheckWithinGroup nvarchar(10)
AS

/* Update S/4 Master BP */
UPDATE webGMR_Selection_BPDD_MasterSystem_MasterIdentification_UpdSel
SET zMaster = zMasterNew
   ,zID = zIDNew
   ,[Status] = StatusNew
WHERE zCheckWithinGroup = @zCheckWithinGroup

/*20260512 CP - The next lines are not needed, as it is all in the procedure webGMR_Selection_BPDD_MasterSystem_SubordinateDuplicateIdentification_UpdSel
/* Update S/4 CUST/SUPP and loaded records to be subordinate of the S/4 master */
UPDATE webGMR_Selection_BPDD_MasterSystem_SubordinateIdentification_UpdSel
SET zMaster = zMasterNew
   ,zSubordinate = zSubordinateNew
   ,zSubordinateTo = zSubordinateToNew
   ,zDuplicate = zDuplicateNew
   ,zDuplicateTo = zDuplicateToNew
   ,ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew -- move S/4 CUST/SUPP into same group as BP 
   ,ZASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew
   ,zID = zIDNew
   ,[Status] = StatusNew
WHERE zCheckWithinGroup = @zCheckWithinGroup

/* Fix zID for Subordinates/Duplicates of records reassigned above */
-- update zSubordiateTo to follow its former master
-- zDuplicateTo can remain as is (still duplicate of chosen record; not of new master record)
UPDATE webGMR_Selection_BPDD_MasterSystem_zID_UpdSel
SET zSubordinateTo = zSubordinateToNew
   ,zID = zIDNew
WHERE zCheckWithinGroup = @zCheckWithinGroup
*/

/* Update S/4 CUST/SUPP same as the BP record */
UPDATE webGMR_Selection_BPDD_MasterSystem_SubordinateDuplicateIdentification_UpdSel
SET zMaster = zMasterNew
   ,zSubordinate = zSubordinateNew
   ,zSubordinateTo = zSubordinateToNew
   ,zDuplicate = zDuplicateNew
   ,zDuplicateTo = zDuplicateToNew
   ,ASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBERNew -- move S/4 CUST/SUPP into same group as BP 
   ,ZASSOCIATION_GROUP_NUMBER = zASSOCIATION_GROUP_NUMBERNew
   ,zID = zIDNew
   ,[Status] = StatusNew
WHERE zCheckWithinGroup = @zCheckWithinGroup
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ClusterConfigIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[webGMR_Selection_ClusterConfigIns] @zCheckWithinGroup nvarchar(50)
AS
/*insert into the ztClusterConfig all the active string aggregation of the xtSecurityRoles table*/

/*20250924 MatchScenario is not part anymore of a critical column*/

BEGIN
INSERT INTO ztClusterConfig
(zCheckWithinGroup, Market, MatchScenario, Cluster, ClusterReviewerGroup)
SELECT xtGMR_SecurityRoles.zCheckWithinGroup, Deployment, NULL, ISNULL(MaxCluster.MaxCluster, 0)+10*(10+ROW_NUMBER() OVER (ORDER BY SecurityDefinitionValue ASC)) AS Cluster, SecurityDefinitionValue AS ClusterReviewerGroup 
FROM xtGMR_SecurityRoles
INNER JOIN xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = xtGMR_SecurityRoles.zCheckWithinGroup
LEFT OUTER JOIN (SELECT zCheckWithinGroup, MAX(Cluster) AS MaxCluster FROM ztClusterConfig GROUP BY zCheckWithinGroup) AS MaxCluster
ON xtGMR_SecurityRoles.zCheckWithinGroup = MaxCluster.zCheckWithinGroup
LEFT OUTER JOIN ztClusterConfig
ON ztClusterConfig.zCheckWithinGroup =  xtGMR_SecurityRoles.zCheckWithinGroup
AND ztClusterConfig.ClusterReviewerGroup = xtGMR_SecurityRoles.SecurityDefinitionValue
WHERE zActive = 1
AND ztClusterConfig.zCheckWithinGroup IS NULL

END

DECLARE @SQLQuery nvarchar(MAX)
 
DECLARE cur CURSOR LOCAL for
 
SELECT zCheckWithinGroup 
FROM ztClusterConfig
WHERE zCheckWithinGroup = @zCheckWithinGroup
GROUP BY zCheckWithinGroup, Market
 

OPEN cur;
FETCH NEXT FROM cur into @zCheckWithinGroup
 
 
WHILE @@FETCH_STATUS = 0
BEGIN
 
SET @SQLQuery = '
 
	  IF NOT EXISTS (
	  select zCheckWithinGroup, Market, Cluster, ClusterReviewerGroup, PowerUser
	  from ztClusterConfig
	  where zCheckWithinGroup = ''' + @zCheckWithinGroup + ''' AND ClusterReviewerGroup = ''NoCluster'' 
	  )

	  BEGIN

	  /*Add as well a NoCluster Cluster*/
	  INSERT INTO ztClusterConfig
	  (zCheckWithinGroup, Market,  Cluster, ClusterReviewerGroup, PowerUser)
	  
	  SELECT zCheckWithinGroup, Market,  MIN(Cluster)-1, ''NoCluster'', ''PowerUser''
	  FROM ztClusterConfig
	  WHERE zCheckWithinGroup = ''' + @zCheckWithinGroup + ' ''
	  AND ClusterReviewerGroup <> ''NoCluster''
	  GROUP BY zCheckWithinGroup, Market
	  END

'
 
--PRINT @SQLQuery
EXEC (@SQLQuery)
 
FETCH NEXT FROM cur into @zCheckWithinGroup
END;
CLOSE cur;
DEALLOCATE cur;
 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_CompanyCode_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE   PROCEDURE [dbo].[webGMR_Selection_CompanyCode_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Inital insert of BPCO, CUST, SUPP data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_BP_CompanyCode'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputCompanyCode FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_CompanyCode
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_CompanyCode
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,KNB1_LFB1_BUKRS
,KNB1_LFB1_ZUAWA
,KNB1_LFB1_AKONT
,KNB1_LFB1_ALTKN
,KNB1_LFB1_ZTERM
,KNB1_LFB1_BEGRU
--,DeploymentID
--,DeploymentName
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,BUKRS AS KNB1_LFB1_BUKRS
,ZUAWA AS KNB1_LFB1_ZUAWA
,AKONT AS KNB1_LFB1_AKONT
,ALTKN AS KNB1_LFB1_ALTKN
,ZTERM AS KNB1_LFB1_ZTERM
,BEGRU AS KNB1_LFB1_BEGRU
--,zDeploymentID
--,zDeploymentName
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.PARTNER
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ContactPersons_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO












CREATE   PROCEDURE [dbo].[webGMR_Selection_ContactPersons_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*
Author:    John Furzeman
Date:      8 Oct 2025
Description: Inital insert of BPCO, CUST, SUPP data
*/

BEGIN
    ----------
    --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
    ----------
	DECLARE @zReviewType nvarchar(50), @MatchReviewInput nvarchar(100)

    SELECT @zCheckWithinGroup = CASE WHEN zRunProcess = 'Delta' AND ISNULL(NewzCheckWithinGroupNeeded, 0) = 1 THEN ISNULL(zNewzCheckWithinGroup, 0) ELSE @zCheckWithinGroup END,
	       @zReviewType = zReviewType,
		   @MatchReviewInput = zMatchReviewInputContactPersons
	FROM WRKMATCHREVIEW.dbo.xtGMR_Selection
    WHERE zCheckWithinGroup = @zCheckWithinGroup


	IF @zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') AND @MatchReviewInput <> ''
	BEGIN

		-- snapshot of excluded contact persons
		DROP TABLE IF EXISTS ztGMR_Appendix_ContactPersons_TEMP
		SELECT * INTO ztGMR_Appendix_ContactPersons_TEMP FROM ztGMR_Appendix_ContactPersons_Exclusions

		-- replenish relevant records for given batch
		DELETE FROM dbo.ztGMR_Appendix_ContactPersons WHERE zCheckWithinGroup = @zCheckWithinGroup

		DECLARE @SQLQuery1 nvarchar(MAX) = '
		INSERT INTO dbo.ztGMR_Appendix_ContactPersons
		(    
		     zCheckWithinGroup
			,zSource
			,zSystem
			,zType
			,Number
			,zNumber
			,KNVK_PARNR
			,KNVK_NAME1
			,KNVK_NAMEV
			,KNVK_TELF1
			,KNVK_LOEVM
			,KNVK_TITEL_AP
			,KNVK_PRSNR
			,KNVK_ABTNR
			,KNVK_PAFKT
			,zExclude
		)
		SELECT
			 ztGMR.zCheckWithinGroup
			,ztGMR.zSource
			,ztGMR.zSystem
			,ztGMR.zType
			,ztGMR.Number
			,ztGMR.zNumber
			,I.PARNR
			,I.NAME1
			,I.NAMEV
			,I.TELF1
			,I.LOEVM
			,I.TITEL_AP
			,I.PRSNR
			,I.ABTNR
			,I.PAFKT
			,E.zExclude
		FROM ztGMR 
		INNER JOIN ' + @MatchReviewInput + ' I ON ztGMR.zSystem = I.SourceSystemID AND ztGMR.zType = I.zType AND ztGMR.Number = I.Number
		LEFT JOIN dbo.ztGMR_Appendix_ContactPersons_TEMP E ON E.zSystem = I.SourceSystemID AND E.zType = I.zType AND E.Number = I.Number AND E.KNVK_PARNR = I.PARNR AND E.zCheckWithinGroup = '+@zCheckWithinGroup+'
		WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
		'
		
		--print @SQLQuery1
		EXECUTE sp_executesql @SQLQuery1

	END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBER_Restore_Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBER_Restore_Upd] 
                @zCheckWithinGroup nvarchar(10)
As

--==============================================================================================
-- Author:         John Furzeman
-- Date:           7 May 2026
-- Description:    Update Delta table to retain previous ASSOCIATION_GROUP_NUMBER where possible
--                 Must be executed AFTER webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBERUpd
--==============================================================================================

-- DECLARE @zCheckWithinGroup nvarchar(10) = '4100'
DECLARE @zComparezCheckWithinGroup nvarchar(50)

-- overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
-- get comparison batch group
SELECT @zCheckWithinGroup = CASE WHEN ISNULL(zRunProcess, '') <> 'Delta' THEN @zCheckWithinGroup
                                 WHEN ISNULL(NewzCheckWithinGroupNeeded, 0) = 1 THEN ISNULL(zNewzCheckWithinGroup, 0) 
                                 ELSE @zCheckWithinGroup 
                                                                                                    END,
                   @zComparezCheckWithinGroup = ISNULL(zComparezCheckWithinGroup, @zCheckWithinGroup)
FROM WRKMATCHREVIEW.dbo.xtGMR_Selection
WHERE zCheckWithinGroup = @zCheckWithinGroup

--Set Up Group Mapping Table
IF OBJECT_ID('tempdb..#GroupMapping') IS NOT NULL DROP TABLE #GroupMapping;

CREATE TABLE #GroupMapping (
                ASSOCIATION_GROUP_NUMBER int NOT NULL,
                GROUP_SIZE int NOT NULL,
                ASSOCIATION_GROUP_NUMBER_NEW int NULL
);

DECLARE @sql nvarchar(max)

-- insert current group numbers
SET @sql = 'INSERT INTO #GroupMapping (ASSOCIATION_GROUP_NUMBER, GROUP_SIZE)
            SELECT ASSOCIATION_GROUP_NUMBER, COUNT(*) 
                                                FROM ztGMR_Delta_' + @zCheckWithinGroup + ' WHERE ASSOCIATION_GROUP_NUMBER > 0
                                                GROUP BY ASSOCIATION_GROUP_NUMBER'

EXEC sp_executesql @sql

-- Retain lowest old group number from records that contribute to new group
SET @sql = 'UPDATE #GroupMapping
                                                SET ASSOCIATION_GROUP_NUMBER_NEW = Previous_AGN
                                                FROM #GroupMapping
                                                INNER JOIN (
                                                                SELECT d.ASSOCIATION_GROUP_NUMBER, 
                                                                       min(c.ASSOCIATION_GROUP_NUMBER) as Previous_AGN
                                                                FROM ztGMR_Delta_' + @zCheckWithinGroup + ' d
                                                                INNER JOIN ztGMR_Comparison_' + @zComparezCheckWithinGroup + ' c ON c.zSource = d.zSource AND c.Number = d.Number
                                                                GROUP BY d.ASSOCIATION_GROUP_NUMBER
                                                ) a
                                                ON a.ASSOCIATION_GROUP_NUMBER = #GroupMapping.ASSOCIATION_GROUP_NUMBER'

EXEC sp_executesql @sql

-- For split groups, keep number for biggest part; remove it from other parts
UPDATE #GroupMapping
SET ASSOCIATION_GROUP_NUMBER_NEW = NULL
FROM #GroupMapping INNER JOIN 
(SELECT ASSOCIATION_GROUP_NUMBER,
        ASSOCIATION_GROUP_NUMBER_NEW,
        ROW_NUMBER() OVER (PARTITION BY ASSOCIATION_GROUP_NUMBER_NEW ORDER BY GROUP_SIZE DESC, ASSOCIATION_GROUP_NUMBER) as rownum
                                FROM #GroupMapping
) gm
ON gm.ASSOCIATION_GROUP_NUMBER = #GroupMapping.ASSOCIATION_GROUP_NUMBER
WHERE rownum > 1;

-- Assign New Numbers to remaining groups
WITH GroupsNeedingNumber AS (
                SELECT ASSOCIATION_GROUP_NUMBER, ROW_NUMBER() OVER (ORDER BY ASSOCIATION_GROUP_NUMBER) as row_num
                FROM #GroupMapping 
                WHERE ASSOCIATION_GROUP_NUMBER_NEW IS NULL
),

AvailableNumber AS (
                SELECT Number, 
                       ROW_NUMBER() OVER (ORDER BY Number) as row_num -- order for numbers to be assigned
                FROM -- get a number for each ASSOCIATION_GROUP_NUMBER to be mapped. This will be enough to suffice 
                                (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS Number FROM #GroupMapping) a
                LEFT JOIN -- exclude numbers that have already been used
                                (SELECT ASSOCIATION_GROUP_NUMBER_NEW FROM #GroupMapping) b ON b.ASSOCIATION_GROUP_NUMBER_NEW = a.Number
                WHERE b.ASSOCIATION_GROUP_NUMBER_NEW is NULL
)

UPDATE #GroupMapping
                SET ASSOCIATION_GROUP_NUMBER_NEW = AvailableNumber.Number
FROM #GroupMapping
INNER JOIN GroupsNeedingNumber 
                ON #GroupMapping.ASSOCIATION_GROUP_NUMBER = GroupsNeedingNumber.ASSOCIATION_GROUP_NUMBER
INNER JOIN AvailableNumber 
                ON AvailableNumber.row_num = GroupsNeedingNumber.row_num

-- TESTING - Check for duplicate group numbers and missing group numbers
/* 
SELECT ASSOCIATION_GROUP_NUMBER_NEW FROM #GroupMapping GROUP BY ASSOCIATION_GROUP_NUMBER_NEW HAVING count(*) > 1
SELECT * FROM #GroupMapping WHERE ASSOCIATION_GROUP_NUMBER_NEW IS NULL ORDER BY 1
*/

-- update delta table
SET @sql = 'UPDATE d
                                                SET ASSOCIATION_GROUP_NUMBER = #GroupMapping.ASSOCIATION_GROUP_NUMBER_NEW,
                                                                zASSOCIATION_GROUP_NUMBER = #GroupMapping.ASSOCIATION_GROUP_NUMBER_NEW
                                                FROM ztGMR_Delta_' + @zCheckWithinGroup + ' d
                                                INNER JOIN #GroupMapping ON #GroupMapping.ASSOCIATION_GROUP_NUMBER = d.ASSOCIATION_GROUP_NUMBER'

EXEC sp_executesql @sql
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBERUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBERUpd]
@zCheckWithinGroup nvarchar(100)
AS 
  /* 
   
  Author:		Carole Popp 
  Date:			20200617 
  Description:  Update the ASSOCIATION_GROUP_NUMBER and zASSOCIATION_GROUP_NUMBER of ztGMR_Delta 
				with the new ASSOCIATION_GROUP_NUMBER and zASSOCIATION_GROUP_NUMBER from the table ztGMR_Delta_Cluster_ 
   
  */ 
  BEGIN 

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END

 DECLARE @SQLUpdateDeltaOldNewComparison as nvarchar(max) 

SET @SQLUpdateDeltaOldNewComparison = ' 
UPDATE a 
SET  ASSOCIATION_GROUP_NUMBER = b.ClusterNumberSerialized 
   ,zASSOCIATION_GROUP_NUMBER = b.ClusterNumberSerialized 
FROM ztGMR_Delta_'+@zCheckWithinGroup+' a  
INNER JOIN ztGMR_Delta_Cluster_' + @zCheckWithinGroup + ' b ON  
a.zSource +' + '''_''' + '+ a.Number = b.SystemKey

' 
      --print @SQLUpdateDeltaOldNewComparison 
      EXECUTE sp_executesql @SQLUpdateDeltaOldNewComparison
         
  END  
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ClusterIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ClusterIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:			Carole Popp
Date:			20210115
Description:	Associate the old and the new ASSOCIATION_GROUP_NUMBER
				Output table ztGMR_Delta_Cluster'+@zCheckWithinGroup+'

100000000 = DENSE_RANK for zID. Only when more than one zID. Confirmed, Ready For Review, DoubleChek statuses are irrelevant of it.
200000000 = ASSOCIATION_GROUP_NUMBER of new match table
900000000 = Dummy ASSOCIATION_GROUP_NUMBER for the Key Field. This helps the key fields to stay together.


*/

BEGIN

      DECLARE @time nvarchar(50) = Getdate()
      DECLARE @year nvarchar(50) = (SELECT CONVERT(VARCHAR(4), Datepart(yy, @time)))
      DECLARE @month nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(mm, @time), '00')))
      DECLARE @day nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(dd, @time), '00')))
      DECLARE @hour nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(hh, @time), '00')))
      DECLARE @minute nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(mi, @time), '00')))
      DECLARE @sysdatetime nvarchar(50) = @year + @month + @day + '_' + @hour + @minute

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END

DECLARE @SQLMatchingUnion nvarchar(max)
DECLARE @SQLMatchingRank nvarchar(max)
DECLARE @SQLMatchingTransitiveClosureJSON nvarchar(max)
DECLARE @SQLMatchingTransitiveClosureJSONCleansing nvarchar(max)
DECLARE @SQLFinalInsert nvarchar(max)

SET @SQLMatchingUnion= '

IF (OBJECT_ID(''ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+''') IS NOT NULL)      
    DROP TABLE ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'

SELECT x.*
 INTO ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'

FROM (

SELECT DENSE_RANK() OVER (ORDER BY zID) + 100000000 AS ClusterNumberSerialized, zSource +''_'' + Number AS SystemKey, 0 AS INTERNALID, NULL AS TransitiveClosureJSON
FROM ztGMR_Delta_'+@zCheckWithinGroup+'
INNER JOIN (SELECT zID AS zIDGroup FROM ztGMR_Delta_'+@zCheckWithinGroup+' GROUP BY zID HAVING COUNT(*) > 1) AS zIDGroup ON ztGMR_Delta_'+@zCheckWithinGroup+'.zID = zIDGroup.zIDGroup
UNION
SELECT ASSOCIATION_GROUP_NUMBER_NewMatch+200000000 AS ClusterNumberSerialized, zSource +''_'' + Number AS SystemKey, 0 AS INTERNALID, NULL AS TransitiveClosureJSON
FROM ztGMR_Delta_'+@zCheckWithinGroup+'
WHERE ASSOCIATION_GROUP_NUMBER_NewMatch > 0

 ) x
 
 '
  print @SQLMatchingUnion
  EXECUTE sp_executesql @SQLMatchingUnion

 --select * from ztGMR_Delta_ClusterComparison_1


SET @SQLMatchingRank = '
WITH CTE AS
( SELECT INTERNALID,
DENSE_RANK() OVER( ORDER BY SystemKey) + 900000000 AS INTERNALIDNew
FROM ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'
)
UPDATE CTE
SET INTERNALID = INTERNALIDNew
  '
  print @SQLMatchingRank
  EXECUTE sp_executesql @SQLMatchingRank

/*
Start 20210630: If the new zCheckWithinGroup is not yet there, it creates a new entry with it.
*/
BEGIN IF (SELECT zCheckWithinGroup FROM xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup) IS NULL
BEGIN 
INSERT INTO xtGMR_Selection (zCheckWithinGroup, Comment)
SELECT @zCheckWithinGroup, 'New Batch Group: Please add it to the Security Role. '+ @sysdatetime

print 'New Batch Group added into xtGMR_Selection.'

END
END
/*End 20210630:*/


SET @SQLMatchingTransitiveClosureJSON = '
UPDATE xtGMR_Selection
SET TransitiveClosureJSON = ( SELECT WRKMATCHREVIEW.dbo.CLUSTERING(INTERNALID,ClusterNumberSerialized)
							FROM ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'
							)
FROM WRKMATCHREVIEW.dbo.xtGMR_Selection
WHERE zCheckWithinGroup = '+@zCheckWithinGroup+'
'

  print @SQLMatchingTransitiveClosureJSON
  EXECUTE sp_executesql @SQLMatchingTransitiveClosureJSON

   
  /*calling the JSON function and insert it into a table*/
SET @SQLMatchingTransitiveClosureJSONCleansing = '

IF (OBJECT_ID(''TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+''') IS NOT NULL)      
    DROP TABLE TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+'

SELECT * INTO TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+'
FROM WRKMATCHREVIEW.dbo.TransitiveClosureJSONParser_ztGMR_Delta('+@zCheckWithinGroup+')
WHERE 
	 INTERNALID  like ''9%''

'

print @SQLMatchingTransitiveClosureJSONCleansing
EXECUTE sp_executesql @SQLMatchingTransitiveClosureJSONCleansing

--select * from TransitiveClosureJSONParser_ztGMR_Delta_1
--select * from ztGMR_Delta_ClusterComparison_1

SET @SQLFinalInsert = '

IF (OBJECT_ID(''ztGMR_Delta_Cluster_'+@zCheckWithinGroup+''') IS NOT NULL)      
    DROP TABLE ztGMR_Delta_Cluster_'+@zCheckWithinGroup+'

SELECT DISTINCT
ClusterID AS ClusterNumberSerialized, 
ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'.SystemKey, 
ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'.INTERNALID 

INTO ztGMR_Delta_Cluster_'+@zCheckWithinGroup+'

FROM TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+'
INNER JOIN ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'
on ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'.INTERNALID 
= TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+'.INTERNALID


IF (OBJECT_ID(''ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+''') IS NOT NULL)      
    DROP TABLE ztGMR_Delta_ClusterComparison_'+@zCheckWithinGroup+'
IF (OBJECT_ID(''TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+''') IS NOT NULL)      
    DROP TABLE TransitiveClosureJSONParser_ztGMR_Delta_'+@zCheckWithinGroup+'

'

print @SQLFinalInsert
EXECUTE sp_executesql @SQLFinalInsert

--select * from ztGMR_Delta_Cluster_1

/**********************************************************************************************************************************
###################################################ASSOCIATION END#################################################################
**********************************************************************************************************************************/
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ComparisonTableIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ComparisonTableIns]
@zCheckWithinGroup nvarchar(100)
AS
/* 

Author:      Carole Popp 
Date:		 20200617 
Description: Create Comparison tables of the to ztGMR table based on the filtered zComparezCheckWithinGroup.

*/
  --------------------------------------------------------------------------------------------------------------------------------------------- 
  BEGIN
      DECLARE @time nvarchar(50) = Getdate()
      DECLARE @year nvarchar(50) = (SELECT CONVERT(VARCHAR(4), Datepart(yy, @time)))
      DECLARE @month nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(mm, @time), '00')))
      DECLARE @day nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(dd, @time), '00')))
      DECLARE @hour nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(hh, @time), '00')))
      DECLARE @minute nvarchar(50) = (SELECT CONVERT(VARCHAR(2), FORMAT(Datepart(mi, @time), '00')))
      DECLARE @sysdatetime nvarchar(50) = @year + @month + @day + '_' + @hour + @minute
      DECLARE @SQLBackupHeader nvarchar(max)
      DECLARE @SQLBackupAppendix nvarchar(max)
      /*************************************************************************************************************/
      DECLARE @MatchReviewTable nvarchar(100) = 'ztGMR'
      DECLARE @MatchReviewAppendixTable01 nvarchar(100) = 'ztGMR_Appendix_BankDetails'
      DECLARE @MatchReviewAppendixTable02 nvarchar(100) = 'ztGMR_Appendix_CompanyCode'
      DECLARE @MatchReviewAppendixTable03 nvarchar(100) = 'ztGMR_Appendix_Description'
      DECLARE @MatchReviewAppendixTable04 nvarchar(100) = 'ztGMR_Appendix_EAN'
      DECLARE @MatchReviewAppendixTable05 nvarchar(100) = 'ztGMR_Appendix_PurchNSalesOrg'
      DECLARE @MatchReviewAppendixTable06 nvarchar(100) = 'ztGMR_Appendix_TaxNumbers'
      DECLARE @MatchReviewAppendixTable07 nvarchar(100) = 'ztGMR_Appendix_UoM'
      DECLARE @MatchReviewAppendixTable08 nvarchar(100) = NULL
      
	  DECLARE @zComparezCheckWithinGroup nvarchar(50)	= (SELECT zComparezCheckWithinGroup FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

  /*Script runs another backup table for the comparison with a filter on the to be compared zCheckWithinGroup*/
      ----------------- 
      --Header table comparison 
      ----------------- 
      IF ( @MatchReviewTable IS NOT NULL )
        BEGIN
            SET @SQLBackupHeader = ' 
IF (OBJECT_ID(''' + @MatchReviewTable + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewTable + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewTable + '_Comparison_' + @zComparezCheckWithinGroup + ' FROM WRKMATCHREVIEW.dbo.'
                 + @MatchReviewTable + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupHeader 
            EXECUTE sp_executesql
              @SQLBackupHeader
        END

      ----------------- 
      --Appendix table comparison 
      ----------------- 
      IF ( @MatchReviewAppendixTable01 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable01 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable01 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable01 + '_Comparison_' + @zComparezCheckWithinGroup 
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable01 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable02 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable02 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable02 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable02 + '_Comparison_' + @zComparezCheckWithinGroup
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable02 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable03 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable03 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable03 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable03 + '_Comparison_' + @zComparezCheckWithinGroup 
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable03 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable04 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable04 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable04 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable04 + '_Comparison_' + @zComparezCheckWithinGroup 
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable04 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable05 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable05 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable05 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable05 + '_Comparison_' + @zComparezCheckWithinGroup 
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable05 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable06 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable06 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable06 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable06 + '_Comparison_' + @zComparezCheckWithinGroup
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable06 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable07 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable07 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable07 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable07 + '_Comparison_' + @zComparezCheckWithinGroup
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable07 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END

      IF ( @MatchReviewAppendixTable08 IS NOT NULL )
        BEGIN
            SET @SQLBackupAppendix = ' 
IF (OBJECT_ID(''' + @MatchReviewAppendixTable08 + '_Comparison_' + @zComparezCheckWithinGroup + ''') IS NOT NULL)       
DROP TABLE ' + @MatchReviewAppendixTable08 + '_Comparison_' + @zComparezCheckWithinGroup + ' 

SELECT * INTO ' + @MatchReviewAppendixTable08 + '_Comparison_' + @zComparezCheckWithinGroup
+ ' FROM WRKMATCHREVIEW.dbo.' + @MatchReviewAppendixTable08 + '  
WHERE zCheckWithinGroup = ' + @zComparezCheckWithinGroup + ''

            --print @SQLBackupAppendix 
            EXECUTE sp_executesql
              @SQLBackupAppendix
        END
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_RemoveSplitWithAssociatedGroupUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_RemoveSplitWithAssociatedGroupUpd]
@zCheckWithinGroup nvarchar(100)
AS

BEGIN
----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END

DECLARE @SQLQuery nvarchar(MAX) = '

UPDATE a
SET zSplit = 0
FROM ztGMR_Delta_'+@zCheckWithinGroup+' as a
WHERE zCheckWithinGroup = '+@zCheckWithinGroup+'
AND zASSOCIATION_GROUP_NUMBER > 0 AND zSplit = 1
'
 EXECUTE sp_executesql @SQLQuery

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ReportsGoneRecordsDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ReportsGoneRecordsDelIns]
@zCheckWithinGroup          nvarchar(100)

AS
BEGIN

/*
Author: Carole Popp
Date: 20200324
Description: Reports to get only the Gone records out that haven't yet existed before the delta process.

*/

DECLARE @DeltaMatchComparisonTable nvarchar(50)
DECLARE @SQLQuery nvarchar(max)
DECLARE @SQLQuery2 nvarchar(max)
DECLARE @SQLQuery3 nvarchar(max)
DECLARE @SQLQuery4 nvarchar(max)

DECLARE @MatchReviewTable nvarchar(100) = 'ztGMR'
DECLARE @zComparezCheckWithinGroup nvarchar(50)	= (SELECT zComparezCheckWithinGroup FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END



SET @DeltaMatchComparisonTable = (@MatchReviewTable + '_Comparison_' + @zComparezCheckWithinGroup)

set @SQLQuery = '
DELETE FROM ztGMR_Report_Delta_GoneRecords
WHERE ztGMR_Report_Delta_GoneRecords.zCheckWithinGroup = ' + @zCheckWithinGroup + '
/*20210722 CP Removed it, so that you see directly the ones that are gone since the last run: AND CONVERT(VARCHAR(10), getdate(), 112) = CONVERT(VARCHAR(10), DeltaInsertionDate, 112)*/

INSERT INTO ztGMR_Report_Delta_GoneRecords (
 zSource
,zSystem
,zType
,zReviewType
,zCheckWithinGroup
,Number
,zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zDuplicate
,zSubordinateTo
,zDuplicateTo
,zID
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,ZASSOCIATION_GROUP_NUMBER
,ASSOCIATION_GROUP_RANK
,ASSOCIATION_GROUP_SCORE
,zAssignedTo
,zAssignedToOn
,zReadyForReview
,zReadyForReviewOn
,zConfirmed
,zConfirmedOn
,zConfirmedBy
,zRejected
,zRejectedOn
,zRejectedBy
,zSplit
,zDoubleCheck
,AddedBy
,AddedOn
,AddedVia
,ChangedBy
,ChangedOn
,ChangedVia
,DeltaInsertionDate
)
'
set @SQLQuery2 = 
'
SELECT 
 [' + @DeltaMatchComparisonTable + '].zSource
,[' + @DeltaMatchComparisonTable + '].zSystem
,[' + @DeltaMatchComparisonTable + '].zType
,[' + @DeltaMatchComparisonTable + '].zReviewType
,' + @zCheckWithinGroup + ' as zCheckWithinGroup
,[' + @DeltaMatchComparisonTable + '].Number
,[' + @DeltaMatchComparisonTable + '].zNumber
,[' + @DeltaMatchComparisonTable + '].zMaster
,[' + @DeltaMatchComparisonTable + '].zSubordinate
,[' + @DeltaMatchComparisonTable + '].zLeadSubordinate
,[' + @DeltaMatchComparisonTable + '].zDuplicate
,[' + @DeltaMatchComparisonTable + '].zSubordinateTo
,[' + @DeltaMatchComparisonTable + '].zDuplicateTo
,[' + @DeltaMatchComparisonTable + '].zID
,[' + @DeltaMatchComparisonTable + '].FlagAttribute01
,[' + @DeltaMatchComparisonTable + '].Attribute01
,[' + @DeltaMatchComparisonTable + '].zAttribute01
,[' + @DeltaMatchComparisonTable + '].FlagAttribute02
,[' + @DeltaMatchComparisonTable + '].Attribute02
,[' + @DeltaMatchComparisonTable + '].zAttribute02
,[' + @DeltaMatchComparisonTable + '].FlagAttribute03
,[' + @DeltaMatchComparisonTable + '].Attribute03
,[' + @DeltaMatchComparisonTable + '].zAttribute03
,[' + @DeltaMatchComparisonTable + '].FlagAttribute04
,[' + @DeltaMatchComparisonTable + '].Attribute04
,[' + @DeltaMatchComparisonTable + '].zAttribute04
,[' + @DeltaMatchComparisonTable + '].FlagAttribute05
,[' + @DeltaMatchComparisonTable + '].Attribute05
,[' + @DeltaMatchComparisonTable + '].zAttribute05
,[' + @DeltaMatchComparisonTable + '].FlagAttribute06
,[' + @DeltaMatchComparisonTable + '].Attribute06
,[' + @DeltaMatchComparisonTable + '].zAttribute06
,[' + @DeltaMatchComparisonTable + '].FlagAttribute07
,[' + @DeltaMatchComparisonTable + '].Attribute07
,[' + @DeltaMatchComparisonTable + '].zAttribute07
,[' + @DeltaMatchComparisonTable + '].FlagAttribute08
,[' + @DeltaMatchComparisonTable + '].Attribute08
,[' + @DeltaMatchComparisonTable + '].zAttribute08
,[' + @DeltaMatchComparisonTable + '].FlagAttribute09
,[' + @DeltaMatchComparisonTable + '].Attribute09
,[' + @DeltaMatchComparisonTable + '].zAttribute09
,[' + @DeltaMatchComparisonTable + '].FlagAttribute10
,[' + @DeltaMatchComparisonTable + '].Attribute10
,[' + @DeltaMatchComparisonTable + '].zAttribute10
,[' + @DeltaMatchComparisonTable + '].FlagAttribute11
,[' + @DeltaMatchComparisonTable + '].Attribute11
,[' + @DeltaMatchComparisonTable + '].zAttribute11
,[' + @DeltaMatchComparisonTable + '].FlagAttribute12
,[' + @DeltaMatchComparisonTable + '].Attribute12
,[' + @DeltaMatchComparisonTable + '].zAttribute12
,[' + @DeltaMatchComparisonTable + '].FlagAttribute13
,[' + @DeltaMatchComparisonTable + '].Attribute13
,[' + @DeltaMatchComparisonTable + '].zAttribute13
,[' + @DeltaMatchComparisonTable + '].FlagAttribute14
,[' + @DeltaMatchComparisonTable + '].Attribute14
,[' + @DeltaMatchComparisonTable + '].zAttribute14
,[' + @DeltaMatchComparisonTable + '].FlagAttribute15
,[' + @DeltaMatchComparisonTable + '].Attribute15
,[' + @DeltaMatchComparisonTable + '].zAttribute15
,[' + @DeltaMatchComparisonTable + '].FlagAttribute16
,[' + @DeltaMatchComparisonTable + '].Attribute16
,[' + @DeltaMatchComparisonTable + '].zAttribute16
,[' + @DeltaMatchComparisonTable + '].FlagAttribute17
,[' + @DeltaMatchComparisonTable + '].Attribute17
,[' + @DeltaMatchComparisonTable + '].zAttribute17
,[' + @DeltaMatchComparisonTable + '].FlagAttribute18
,[' + @DeltaMatchComparisonTable + '].Attribute18
,[' + @DeltaMatchComparisonTable + '].zAttribute18
,[' + @DeltaMatchComparisonTable + '].FlagAttribute19
,[' + @DeltaMatchComparisonTable + '].Attribute19
,[' + @DeltaMatchComparisonTable + '].zAttribute19
,[' + @DeltaMatchComparisonTable + '].FlagAttribute20
,[' + @DeltaMatchComparisonTable + '].Attribute20
,[' + @DeltaMatchComparisonTable + '].zAttribute20
'
set @SQLQuery3 = 
'
,[' + @DeltaMatchComparisonTable + '].FlagAttribute21
,[' + @DeltaMatchComparisonTable + '].Attribute21
,[' + @DeltaMatchComparisonTable + '].zAttribute21
,[' + @DeltaMatchComparisonTable + '].FlagAttribute22
,[' + @DeltaMatchComparisonTable + '].Attribute22
,[' + @DeltaMatchComparisonTable + '].zAttribute22
,[' + @DeltaMatchComparisonTable + '].FlagAttribute23
,[' + @DeltaMatchComparisonTable + '].Attribute23
,[' + @DeltaMatchComparisonTable + '].zAttribute23
,[' + @DeltaMatchComparisonTable + '].FlagAttribute24
,[' + @DeltaMatchComparisonTable + '].Attribute24
,[' + @DeltaMatchComparisonTable + '].zAttribute24
,[' + @DeltaMatchComparisonTable + '].FlagAttribute25
,[' + @DeltaMatchComparisonTable + '].Attribute25
,[' + @DeltaMatchComparisonTable + '].zAttribute25
,[' + @DeltaMatchComparisonTable + '].FlagAttribute26
,[' + @DeltaMatchComparisonTable + '].Attribute26
,[' + @DeltaMatchComparisonTable + '].zAttribute26
,[' + @DeltaMatchComparisonTable + '].FlagAttribute27
,[' + @DeltaMatchComparisonTable + '].Attribute27
,[' + @DeltaMatchComparisonTable + '].zAttribute27
,[' + @DeltaMatchComparisonTable + '].FlagAttribute28
,[' + @DeltaMatchComparisonTable + '].Attribute28
,[' + @DeltaMatchComparisonTable + '].zAttribute28
,[' + @DeltaMatchComparisonTable + '].FlagAttribute29
,[' + @DeltaMatchComparisonTable + '].Attribute29
,[' + @DeltaMatchComparisonTable + '].zAttribute29
,[' + @DeltaMatchComparisonTable + '].FlagAttribute30
,[' + @DeltaMatchComparisonTable + '].Attribute30
,[' + @DeltaMatchComparisonTable + '].zAttribute30
,[' + @DeltaMatchComparisonTable + '].ASSOCIATION_GROUP_NUMBER
,[' + @DeltaMatchComparisonTable + '].ZASSOCIATION_GROUP_NUMBER
,[' + @DeltaMatchComparisonTable + '].ASSOCIATION_GROUP_RANK
,[' + @DeltaMatchComparisonTable + '].ASSOCIATION_GROUP_SCORE
,[' + @DeltaMatchComparisonTable + '].zAssignedTo
,[' + @DeltaMatchComparisonTable + '].zAssignedToOn
,[' + @DeltaMatchComparisonTable + '].zReadyForReview
,[' + @DeltaMatchComparisonTable + '].zReadyForReviewOn
,[' + @DeltaMatchComparisonTable + '].zConfirmed
,[' + @DeltaMatchComparisonTable + '].zConfirmedOn
,[' + @DeltaMatchComparisonTable + '].zConfirmedBy
,[' + @DeltaMatchComparisonTable + '].zRejected
,[' + @DeltaMatchComparisonTable + '].zRejectedOn
,[' + @DeltaMatchComparisonTable + '].zRejectedBy
,[' + @DeltaMatchComparisonTable + '].zSplit
,[' + @DeltaMatchComparisonTable + '].zDoubleCheck
,[' + @DeltaMatchComparisonTable + '].AddedBy
,[' + @DeltaMatchComparisonTable + '].AddedOn
,[' + @DeltaMatchComparisonTable + '].AddedVia
,[' + @DeltaMatchComparisonTable + '].ChangedBy
,[' + @DeltaMatchComparisonTable + '].ChangedOn
,[' + @DeltaMatchComparisonTable + '].ChangedVia
,getdate()

FROM [' + @DeltaMatchComparisonTable + '] 
LEFT OUTER JOIN ztGMR ON
    ztGMR.zSource = [' + @DeltaMatchComparisonTable + '].zSource 
AND ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
AND ztGMR.Number = [' + @DeltaMatchComparisonTable + '].Number

WHERE 
dbo.ztGMR.zSource IS NULL 
 
'


--print @SQLQuery
--print @SQLQuery2
--print @SQLQuery3

SET @SQLQuery4 = @SQLQuery + @SQLQuery2 + @SQLQuery3

EXEC sp_executesql @SQLQuery4



END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Delta_ReportsNewRecordsDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_Selection_Delta_ReportsNewRecordsDelIns]
@zCheckWithinGroup          nvarchar(100)

AS
BEGIN

/*
Author: Carole Popp
Date: 20200324
Description: Reports to get only the new records out that haven't yet existed before the delta process.
*/

declare @DeltaMatchComparisonTable nvarchar(50)
declare @query1 nvarchar(max)
declare @query2 nvarchar(max)
declare @query3 nvarchar(max)

DECLARE @MatchReviewTable nvarchar(100) = 'ztGMR'
DECLARE @zComparezCheckWithinGroup nvarchar(50)	= (SELECT zComparezCheckWithinGroup FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END


set @DeltaMatchComparisonTable = (@MatchReviewTable + '_Comparison_' + @zComparezCheckWithinGroup)


set @query1 = '
DELETE FROM ztGMR_Report_Delta_NewRecords
WHERE ztGMR_Report_Delta_NewRecords.zCheckWithinGroup = ' + @zCheckWithinGroup + '
/*20210722 CP Removed it, so that you see directly the ones that are new since the last run: AND CONVERT(VARCHAR(10), getdate(), 112) = CONVERT(VARCHAR(10), DeltaInsertionDate, 112)*/

INSERT INTO ztGMR_Report_Delta_NewRecords (
 zSource
,zSystem
,zType
,zReviewType
,zCheckWithinGroup
,Number
,zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zDuplicate
,zSubordinateTo
,zDuplicateTo
,zID
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,ZASSOCIATION_GROUP_NUMBER
,ASSOCIATION_GROUP_RANK
,ASSOCIATION_GROUP_SCORE
,zAssignedTo
,zAssignedToOn
,zReadyForReview
,zReadyForReviewOn
,zConfirmed
,zConfirmedOn
,zConfirmedBy
,zRejected
,zRejectedOn
,zRejectedBy
,zSplit
,zDoubleCheck
,AddedBy
,AddedOn
,AddedVia
,ChangedBy
,ChangedOn
,ChangedVia
,DeltaInsertionDate)
'
SET @query2 =
'
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zType
,ztGMR.zReviewType
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,ztGMR.zMaster
,ztGMR.zSubordinate
,ztGMR.zLeadSubordinate
,ztGMR.zDuplicate
,ztGMR.zSubordinateTo
,ztGMR.zDuplicateTo
,ztGMR.zID
,ztGMR.FlagAttribute01
,ztGMR.Attribute01
,ztGMR.zAttribute01
,ztGMR.FlagAttribute02
,ztGMR.Attribute02
,ztGMR.zAttribute02
,ztGMR.FlagAttribute03
,ztGMR.Attribute03
,ztGMR.zAttribute03
,ztGMR.FlagAttribute04
,ztGMR.Attribute04
,ztGMR.zAttribute04
,ztGMR.FlagAttribute05
,ztGMR.Attribute05
,ztGMR.zAttribute05
,ztGMR.FlagAttribute06
,ztGMR.Attribute06
,ztGMR.zAttribute06
,ztGMR.FlagAttribute07
,ztGMR.Attribute07
,ztGMR.zAttribute07
,ztGMR.FlagAttribute08
,ztGMR.Attribute08
,ztGMR.zAttribute08
,ztGMR.FlagAttribute09
,ztGMR.Attribute09
,ztGMR.zAttribute09
,ztGMR.FlagAttribute10
,ztGMR.Attribute10
,ztGMR.zAttribute10
,ztGMR.FlagAttribute11
,ztGMR.Attribute11
,ztGMR.zAttribute11
,ztGMR.FlagAttribute12
,ztGMR.Attribute12
,ztGMR.zAttribute12
,ztGMR.FlagAttribute13
,ztGMR.Attribute13
,ztGMR.zAttribute13
,ztGMR.FlagAttribute14
,ztGMR.Attribute14
,ztGMR.zAttribute14
,ztGMR.FlagAttribute15
,ztGMR.Attribute15
,ztGMR.zAttribute15
,ztGMR.FlagAttribute16
,ztGMR.Attribute16
,ztGMR.zAttribute16
,ztGMR.FlagAttribute17
,ztGMR.Attribute17
,ztGMR.zAttribute17
,ztGMR.FlagAttribute18
,ztGMR.Attribute18
,ztGMR.zAttribute18
,ztGMR.FlagAttribute19
,ztGMR.Attribute19
,ztGMR.zAttribute19
,ztGMR.FlagAttribute20
,ztGMR.Attribute20
,ztGMR.zAttribute20
,ztGMR.FlagAttribute21
,ztGMR.Attribute21
,ztGMR.zAttribute21
,ztGMR.FlagAttribute22
,ztGMR.Attribute22
,ztGMR.zAttribute22
,ztGMR.FlagAttribute23
,ztGMR.Attribute23
,ztGMR.zAttribute23
,ztGMR.FlagAttribute24
,ztGMR.Attribute24
,ztGMR.zAttribute24
,ztGMR.FlagAttribute25
,ztGMR.Attribute25
,ztGMR.zAttribute25
,ztGMR.FlagAttribute26
,ztGMR.Attribute26
,ztGMR.zAttribute26
,ztGMR.FlagAttribute27
,ztGMR.Attribute27
,ztGMR.zAttribute27
,ztGMR.FlagAttribute28
,ztGMR.Attribute28
,ztGMR.zAttribute28
,ztGMR.FlagAttribute29
,ztGMR.Attribute29
,ztGMR.zAttribute29
,ztGMR.FlagAttribute30
,ztGMR.Attribute30
,ztGMR.zAttribute30
,ztGMR.ASSOCIATION_GROUP_NUMBER
,ztGMR.ZASSOCIATION_GROUP_NUMBER
,ztGMR.ASSOCIATION_GROUP_RANK
,ztGMR.ASSOCIATION_GROUP_SCORE
,ztGMR.zAssignedTo
,ztGMR.zAssignedToOn
,ztGMR.zReadyForReview
,ztGMR.zReadyForReviewOn
,ztGMR.zConfirmed
,ztGMR.zConfirmedOn
,ztGMR.zConfirmedBy
,ztGMR.zRejected
,ztGMR.zRejectedOn
,ztGMR.zRejectedBy
,ztGMR.zSplit
,ztGMR.zDoubleCheck
,ztGMR.AddedBy
,ztGMR.AddedOn
,ztGMR.AddedVia
,ztGMR.ChangedBy
,ztGMR.ChangedOn
,ztGMR.ChangedVia
,getdate()

FROM ztGMR 
LEFT OUTER JOIN [WRKMATCHREVIEW].[dbo].[' + @DeltaMatchComparisonTable + '] ON

    ztGMR.zSource = [' + @DeltaMatchComparisonTable + '].zSource 
AND ztGMR.Number = [' + @DeltaMatchComparisonTable + '].Number

WHERE 
ztGMR.zCheckWithinGroup = ' + @zCheckWithinGroup + ' AND
[' + @DeltaMatchComparisonTable + '].zSource IS NULL

'

print @query1
print @query2

SET @query3 = @query1 + @query2

EXEC sp_executesql @query3


END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_DeltaIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_Selection_DeltaIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:			Carole Popp
Date:			20200617
Description:	Creates a table with a left outer join of the new Match Result table against the table that needs to be compared
				Output: ztGMR_Delta + zCheckWithinGroup

				Two cases:
				FieldsEditable = 1 The NewMatchResult table fills in the fields for the normal Fields and for the zFields only when the record didnt' exist or when there hasn't been a change.
				FieldsEditable = 0 The NewMatchResult table fills in the fields for all the zFields and the normal Fields.

*/

BEGIN

DECLARE @FieldsEditable bit						= (SELECT FieldsEditable FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @ComparezCheckWithinGroup nvarchar(100) = (SELECT zComparezCheckWithinGroup FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END





	BEGIN


DECLARE @ComparisonTable nvarchar(100)	= 'ztGMR_Comparison_'+@ComparezCheckWithinGroup

DECLARE @PreSQL nvarchar(max)
DECLARE @SQLComparison1 nvarchar(max)
DECLARE @SQLComparison2 nvarchar(max)
DECLARE @SQLComparison3 nvarchar(max)
DECLARE @SQLComparison4 nvarchar(max)
DECLARE @SQLComparison5 nvarchar(max)
DECLARE @SQLComparison6 nvarchar(max)
DECLARE @SQLComparison7 nvarchar(max)
DECLARE @PostSQL nvarchar(max)

SET @PreSQL = 'IF (OBJECT_ID(''ztGMR_Delta_'+@zCheckWithinGroup+''') IS NOT NULL)      
DROP TABLE ztGMR_Delta_' + @zCheckWithinGroup + '
'
--print @PreSQL
EXECUTE sp_executesql @PreSQL



IF @FieldsEditable = 1
BEGIN
SET @SQLComparison1 =
'
SELECT 
 ztMatchResult.zSource
,ztMatchResult.zSystem
,ztMatchResult.zType
,ztMatchResult.zReviewType
,'+@zCheckWithinGroup+' AS zCheckWithinGroup
,ztMatchResult.Number
,ztMatchResult.zNumber
,'+@ComparisonTable+'.zMaster
,'+@ComparisonTable+'.zSubordinate
,'+@ComparisonTable+'.zLeadSubordinate
,'+@ComparisonTable+'.zDuplicate
,'+@ComparisonTable+'.zSubordinateTo
,'+@ComparisonTable+'.zDuplicateTo
,'+@ComparisonTable+'.zID
,ztMatchResult.zAttribute01 AS Attribute01
,CASE WHEN '+@ComparisonTable+'.zAttribute01 IS NULL OR
		 '+@ComparisonTable+'.Attribute01 = '+@ComparisonTable+'.zAttribute01 THEN ztMatchResult.zAttribute01 
	ELSE '+@ComparisonTable+'.zAttribute01 END AS zAttribute01
,ztMatchResult.zAttribute02 AS Attribute02
,CASE WHEN '+@ComparisonTable+'.zAttribute02 IS NULL OR
		 '+@ComparisonTable+'.Attribute02 = '+@ComparisonTable+'.zAttribute02 THEN ztMatchResult.zAttribute02 
	ELSE '+@ComparisonTable+'.zAttribute02 END AS zAttribute02
,ztMatchResult.zAttribute03 AS Attribute03
,CASE WHEN '+@ComparisonTable+'.zAttribute03 IS NULL OR
		 '+@ComparisonTable+'.Attribute03 = '+@ComparisonTable+'.zAttribute03 THEN ztMatchResult.zAttribute03 
	ELSE '+@ComparisonTable+'.zAttribute03 END AS zAttribute03
,ztMatchResult.zAttribute04 AS Attribute04
,CASE WHEN '+@ComparisonTable+'.zAttribute04 IS NULL OR
		 '+@ComparisonTable+'.Attribute04 = '+@ComparisonTable+'.zAttribute04 THEN ztMatchResult.zAttribute04 
	ELSE '+@ComparisonTable+'.zAttribute04 END AS zAttribute04
,ztMatchResult.zAttribute05 AS Attribute05
,CASE WHEN '+@ComparisonTable+'.zAttribute05 IS NULL OR
		 '+@ComparisonTable+'.Attribute05 = '+@ComparisonTable+'.zAttribute05 THEN ztMatchResult.zAttribute05 
	ELSE '+@ComparisonTable+'.zAttribute05 END AS zAttribute05
,ztMatchResult.zAttribute06 AS Attribute06
,CASE WHEN '+@ComparisonTable+'.zAttribute06 IS NULL OR
		 '+@ComparisonTable+'.Attribute06 = '+@ComparisonTable+'.zAttribute06 THEN ztMatchResult.zAttribute06 
	ELSE '+@ComparisonTable+'.zAttribute06 END AS zAttribute06
,ztMatchResult.zAttribute07 AS Attribute07
,CASE WHEN '+@ComparisonTable+'.zAttribute07 IS NULL OR
		 '+@ComparisonTable+'.Attribute07 = '+@ComparisonTable+'.zAttribute07 THEN ztMatchResult.zAttribute07 
	ELSE '+@ComparisonTable+'.zAttribute07 END AS zAttribute07
,ztMatchResult.zAttribute08 AS Attribute08
,CASE WHEN '+@ComparisonTable+'.zAttribute08 IS NULL OR
		 '+@ComparisonTable+'.Attribute08 = '+@ComparisonTable+'.zAttribute08 THEN ztMatchResult.zAttribute08 
	ELSE '+@ComparisonTable+'.zAttribute08 END AS zAttribute08
,ztMatchResult.zAttribute09 AS Attribute09
,CASE WHEN '+@ComparisonTable+'.zAttribute09 IS NULL OR
		 '+@ComparisonTable+'.Attribute09 = '+@ComparisonTable+'.zAttribute09 THEN ztMatchResult.zAttribute09 
	ELSE '+@ComparisonTable+'.zAttribute09 END AS zAttribute09
,ztMatchResult.zAttribute10 AS Attribute10
,CASE WHEN '+@ComparisonTable+'.zAttribute10 IS NULL OR
		 '+@ComparisonTable+'.Attribute10 = '+@ComparisonTable+'.zAttribute10 THEN ztMatchResult.zAttribute10 
	ELSE '+@ComparisonTable+'.zAttribute10 END AS zAttribute10
'
SET @SQLComparison2 = '
,ztMatchResult.zAttribute11 AS Attribute11
,CASE WHEN '+@ComparisonTable+'.zAttribute11 IS NULL OR
		 '+@ComparisonTable+'.Attribute11 = '+@ComparisonTable+'.zAttribute11 THEN ztMatchResult.zAttribute11 
	ELSE '+@ComparisonTable+'.zAttribute11 END AS zAttribute11
,ztMatchResult.zAttribute12 AS Attribute12
,CASE WHEN '+@ComparisonTable+'.zAttribute12 IS NULL OR
		 '+@ComparisonTable+'.Attribute12 = '+@ComparisonTable+'.zAttribute12 THEN ztMatchResult.zAttribute12 
	ELSE '+@ComparisonTable+'.zAttribute12 END AS zAttribute12
,ztMatchResult.zAttribute13 AS Attribute13
,CASE WHEN '+@ComparisonTable+'.zAttribute13 IS NULL OR
		 '+@ComparisonTable+'.Attribute13 = '+@ComparisonTable+'.zAttribute13 THEN ztMatchResult.zAttribute13 
	ELSE '+@ComparisonTable+'.zAttribute13 END AS zAttribute13
,ztMatchResult.zAttribute14 AS Attribute14
,CASE WHEN '+@ComparisonTable+'.zAttribute14 IS NULL OR
		 '+@ComparisonTable+'.Attribute14 = '+@ComparisonTable+'.zAttribute14 THEN ztMatchResult.zAttribute14 
	ELSE '+@ComparisonTable+'.zAttribute14 END AS zAttribute14
,ztMatchResult.zAttribute15 AS Attribute15
,CASE WHEN '+@ComparisonTable+'.zAttribute15 IS NULL OR
		 '+@ComparisonTable+'.Attribute15 = '+@ComparisonTable+'.zAttribute15 THEN ztMatchResult.zAttribute15 
	ELSE '+@ComparisonTable+'.zAttribute15 END AS zAttribute15
,ztMatchResult.zAttribute16 AS Attribute16
,CASE WHEN '+@ComparisonTable+'.zAttribute16 IS NULL OR
		 '+@ComparisonTable+'.Attribute16 = '+@ComparisonTable+'.zAttribute16 THEN ztMatchResult.zAttribute16 
	ELSE '+@ComparisonTable+'.zAttribute16 END AS zAttribute16
,ztMatchResult.zAttribute17 AS Attribute17
,CASE WHEN '+@ComparisonTable+'.zAttribute17 IS NULL OR
		 '+@ComparisonTable+'.Attribute17 = '+@ComparisonTable+'.zAttribute17 THEN ztMatchResult.zAttribute17 
	ELSE '+@ComparisonTable+'.zAttribute17 END AS zAttribute17
,ztMatchResult.zAttribute18 AS Attribute18
,CASE WHEN '+@ComparisonTable+'.zAttribute18 IS NULL OR
		 '+@ComparisonTable+'.Attribute18 = '+@ComparisonTable+'.zAttribute18 THEN ztMatchResult.zAttribute18 
	ELSE '+@ComparisonTable+'.zAttribute18 END AS zAttribute18
,ztMatchResult.zAttribute19 AS Attribute19
,CASE WHEN '+@ComparisonTable+'.zAttribute19 IS NULL OR
		 '+@ComparisonTable+'.Attribute19 = '+@ComparisonTable+'.zAttribute19 THEN ztMatchResult.zAttribute19 
	ELSE '+@ComparisonTable+'.zAttribute19 END AS zAttribute19
,ztMatchResult.zAttribute20 AS Attribute20
,CASE WHEN '+@ComparisonTable+'.zAttribute20 IS NULL OR
		 '+@ComparisonTable+'.Attribute20 = '+@ComparisonTable+'.zAttribute20 THEN ztMatchResult.zAttribute20 
	ELSE '+@ComparisonTable+'.zAttribute20 END AS zAttribute20
'
SET @SQLComparison3 = 
'

,ztMatchResult.zAttribute21 AS Attribute21
,CASE WHEN '+@ComparisonTable+'.zAttribute21 IS NULL OR
		 '+@ComparisonTable+'.Attribute21 = '+@ComparisonTable+'.zAttribute21 THEN ztMatchResult.zAttribute21 
	ELSE '+@ComparisonTable+'.zAttribute21 END AS zAttribute21
,ztMatchResult.zAttribute22 AS Attribute22
,CASE WHEN '+@ComparisonTable+'.zAttribute22 IS NULL OR
		 '+@ComparisonTable+'.Attribute22 = '+@ComparisonTable+'.zAttribute22 THEN ztMatchResult.zAttribute22 
	ELSE '+@ComparisonTable+'.zAttribute22 END AS zAttribute22
,ztMatchResult.zAttribute23 AS Attribute23
,CASE WHEN '+@ComparisonTable+'.zAttribute23 IS NULL OR
		 '+@ComparisonTable+'.Attribute23 = '+@ComparisonTable+'.zAttribute23 THEN ztMatchResult.zAttribute23 
	ELSE '+@ComparisonTable+'.zAttribute23 END AS zAttribute23
,ztMatchResult.zAttribute24 AS Attribute24
,CASE WHEN '+@ComparisonTable+'.zAttribute24 IS NULL OR
		 '+@ComparisonTable+'.Attribute24 = '+@ComparisonTable+'.zAttribute24 THEN ztMatchResult.zAttribute24 
	ELSE '+@ComparisonTable+'.zAttribute24 END AS zAttribute24
,ztMatchResult.zAttribute25 AS Attribute25
,CASE WHEN '+@ComparisonTable+'.zAttribute25 IS NULL OR
		 '+@ComparisonTable+'.Attribute25 = '+@ComparisonTable+'.zAttribute25 THEN ztMatchResult.zAttribute25 
	ELSE '+@ComparisonTable+'.zAttribute25 END AS zAttribute25
,ztMatchResult.zAttribute26 AS Attribute26
,CASE WHEN '+@ComparisonTable+'.zAttribute26 IS NULL OR
		 '+@ComparisonTable+'.Attribute26 = '+@ComparisonTable+'.zAttribute26 THEN ztMatchResult.zAttribute26 
	ELSE '+@ComparisonTable+'.zAttribute26 END AS zAttribute26
,ztMatchResult.zAttribute27 AS Attribute27
,CASE WHEN '+@ComparisonTable+'.zAttribute27 IS NULL OR
		 '+@ComparisonTable+'.Attribute27 = '+@ComparisonTable+'.zAttribute27 THEN ztMatchResult.zAttribute27 
	ELSE '+@ComparisonTable+'.zAttribute27 END AS zAttribute27
,ztMatchResult.zAttribute28 AS Attribute28
,CASE WHEN '+@ComparisonTable+'.zAttribute28 IS NULL OR
		 '+@ComparisonTable+'.Attribute28 = '+@ComparisonTable+'.zAttribute28 THEN ztMatchResult.zAttribute28 
	ELSE '+@ComparisonTable+'.zAttribute28 END AS zAttribute28
,ztMatchResult.zAttribute29 AS Attribute29
,CASE WHEN '+@ComparisonTable+'.zAttribute29 IS NULL OR
		 '+@ComparisonTable+'.Attribute29 = '+@ComparisonTable+'.zAttribute29 THEN ztMatchResult.zAttribute29 
	ELSE '+@ComparisonTable+'.zAttribute29 END AS zAttribute29
,ztMatchResult.zAttribute30 AS Attribute30
,CASE WHEN '+@ComparisonTable+'.zAttribute30 IS NULL OR
		 '+@ComparisonTable+'.Attribute30 = '+@ComparisonTable+'.zAttribute30 THEN ztMatchResult.zAttribute30 
	ELSE '+@ComparisonTable+'.zAttribute30 END AS zAttribute30
'
SET @SQLComparison4 = 
'
,'+@ComparisonTable+'.ASSOCIATION_GROUP_NUMBER AS ASSOCIATION_GROUP_NUMBER_OldTable
,'+@ComparisonTable+'.ZASSOCIATION_GROUP_NUMBER AS zASSOCIATION_GROUP_NUMBER_OldTable
,ztMatchResult.ASSOCIATION_GROUP_NUMBER AS ASSOCIATION_GROUP_NUMBER_NewMatch
,NULL AS zASSOCIATION_GROUP_NUMBER_NewMatch
,NULL AS ASSOCIATION_GROUP_NUMBER
,NULL AS zASSOCIATION_GROUP_NUMBER
,CAST(NULL as nvarchar(1)) AS ASSOCIATION_GROUP_RANK
,ztMatchResult.ASSOCIATION_GROUP_SCORE
,ztMatchResult.GROUP_NUMBER01
,ztMatchResult.GROUP_SCORE01
,ztMatchResult.GROUP_NUMBER02
,ztMatchResult.GROUP_SCORE02 
,ztMatchResult.GROUP_NUMBER03 
,ztMatchResult.GROUP_SCORE03 
,ztMatchResult.GROUP_NUMBER04 
,ztMatchResult.GROUP_SCORE04
,ztMatchResult.GROUP_NUMBER05 
,ztMatchResult.GROUP_SCORE05
,ztMatchResult.GROUP_NUMBER06 
,ztMatchResult.GROUP_SCORE06	
,ztMatchResult.GROUP_NUMBER07
,ztMatchResult.GROUP_SCORE07
,ztMatchResult.GROUP_NUMBER08
,ztMatchResult.GROUP_SCORE08
,ztMatchResult.GROUP_NUMBER09
,ztMatchResult.GROUP_SCORE09
,ztMatchResult.GROUP_NUMBER10
,ztMatchResult.GROUP_SCORE10
,ztMatchResult.GROUP_NUMBER11
,ztMatchResult.GROUP_SCORE11
,ztMatchResult.GROUP_NUMBER12
,ztMatchResult.GROUP_SCORE12
,ztMatchResult.GROUP_NUMBER13
,ztMatchResult.GROUP_SCORE13
,ztMatchResult.GROUP_NUMBER14
,ztMatchResult.GROUP_SCORE14
,ztMatchResult.GROUP_NUMBER15
,ztMatchResult.GROUP_SCORE15
,ztMatchResult.GROUP_NUMBER16
,ztMatchResult.GROUP_SCORE16
,ztMatchResult.GROUP_NUMBER17
,ztMatchResult.GROUP_SCORE17
,ztMatchResult.GROUP_NUMBER18
,ztMatchResult.GROUP_SCORE18
,ztMatchResult.GROUP_NUMBER19
,ztMatchResult.GROUP_SCORE19
,ztMatchResult.GROUP_NUMBER20
,ztMatchResult.GROUP_SCORE20
'
SET @SQLComparison5 = 
'
,'+@ComparisonTable+'.FlagAttribute01
,'+@ComparisonTable+'.FlagAttribute02
,'+@ComparisonTable+'.FlagAttribute03
,'+@ComparisonTable+'.FlagAttribute04
,'+@ComparisonTable+'.FlagAttribute05
,'+@ComparisonTable+'.FlagAttribute06
,'+@ComparisonTable+'.FlagAttribute07
,'+@ComparisonTable+'.FlagAttribute08
,'+@ComparisonTable+'.FlagAttribute09
,'+@ComparisonTable+'.FlagAttribute10
,'+@ComparisonTable+'.FlagAttribute11
,'+@ComparisonTable+'.FlagAttribute12
,'+@ComparisonTable+'.FlagAttribute13
,'+@ComparisonTable+'.FlagAttribute14
,'+@ComparisonTable+'.FlagAttribute15
,'+@ComparisonTable+'.FlagAttribute16
,'+@ComparisonTable+'.FlagAttribute17
,'+@ComparisonTable+'.FlagAttribute18
,'+@ComparisonTable+'.FlagAttribute19
,'+@ComparisonTable+'.FlagAttribute20
,'+@ComparisonTable+'.FlagAttribute21
,'+@ComparisonTable+'.FlagAttribute22
,'+@ComparisonTable+'.FlagAttribute23
,'+@ComparisonTable+'.FlagAttribute24
,'+@ComparisonTable+'.FlagAttribute25
,'+@ComparisonTable+'.FlagAttribute26
,'+@ComparisonTable+'.FlagAttribute27
,'+@ComparisonTable+'.FlagAttribute28
,'+@ComparisonTable+'.FlagAttribute29
,'+@ComparisonTable+'.FlagAttribute30
'
SET @SQLComparison6 = 
'
,'+@ComparisonTable+'.zAssignedTo
,'+@ComparisonTable+'.zAssignedToOn
,'+@ComparisonTable+'.zReadyForReview
,'+@ComparisonTable+'.zReadyForReviewOn
,'+@ComparisonTable+'.zConfirmed
,'+@ComparisonTable+'.zConfirmedOn
,'+@ComparisonTable+'.zConfirmedBy
,'+@ComparisonTable+'.zRejected
,'+@ComparisonTable+'.zRejectedOn
,'+@ComparisonTable+'.zRejectedBy
,'+@ComparisonTable+'.zSplit
,'+@ComparisonTable+'.zDoubleCheck

,''Transform'' AS AddedBy
,getdate() AS AddedOn
,''trGMR_Delta_Ins'' AS AddedVia
,CONVERT(nvarchar(50), NULL) AS ChangedBy
,CONVERT(datetime, NULL) AS ChangedOn
,CONVERT(nvarchar(50), NULL) AS ChangedVia
,CONVERT(nvarchar(50), NULL) AS Status
,CONVERT(nvarchar(50), NULL) AS boaStatus

 INTO ztGMR_Delta_'+@zCheckWithinGroup+'

 FROM ztMatchResult
LEFT OUTER JOIN '+@ComparisonTable+'
ON  CONVERT(nvarchar(50),'+@ComparisonTable+'.zSource) = CONVERT(nvarchar(50),ztMatchResult.zSource) 
AND '+@ComparisonTable+'.Number = ztMatchResult.Number
WHERE ztMatchResult.zCheckWithinGroup = '+@zCheckWithinGroup+'
'

SET @SQLComparison7 = @SQLComparison1 + @SQLComparison2 + @SQLComparison3 + @SQLComparison4 + @SQLComparison5 + @SQLComparison6
--print @SQLComparison1
--print @SQLComparison2
--print @SQLComparison3
--print @SQLComparison4
--print @SQLComparison5
--print @SQLComparison6
EXECUTE sp_executesql @SQLComparison7

--select * from ztGMR_Delta where association_group_number_oldtable is not null

END
ELSE

IF @FieldsEditable = 0
BEGIN
SET @SQLComparison1 =
'
SELECT 
 ztMatchResult.zSource
,ztMatchResult.zSystem
,ztMatchResult.zType
,ztMatchResult.zReviewType
,'+@zCheckWithinGroup+' AS zCheckWithinGroup
,ztMatchResult.Number
,ztMatchResult.zNumber
,'+@ComparisonTable+'.zMaster
,'+@ComparisonTable+'.zSubordinate
,'+@ComparisonTable+'.zLeadSubordinate
,'+@ComparisonTable+'.zDuplicate
,'+@ComparisonTable+'.zSubordinateTo
,'+@ComparisonTable+'.zDuplicateTo
,'+@ComparisonTable+'.zID
,ztMatchResult.zAttribute01 AS Attribute01
,ztMatchResult.zAttribute01 AS zAttribute01
,ztMatchResult.zAttribute02 AS Attribute02
,ztMatchResult.zAttribute02 AS zAttribute02
,ztMatchResult.zAttribute03 AS Attribute03
,ztMatchResult.zAttribute03 AS zAttribute03
,ztMatchResult.zAttribute04 AS Attribute04
,ztMatchResult.zAttribute04 AS zAttribute04
,ztMatchResult.zAttribute05 AS Attribute05
,ztMatchResult.zAttribute05 AS zAttribute05
,ztMatchResult.zAttribute06 AS Attribute06
,ztMatchResult.zAttribute06 AS zAttribute06
,ztMatchResult.zAttribute07 AS Attribute07
,ztMatchResult.zAttribute07 AS zAttribute07
,ztMatchResult.zAttribute08 AS Attribute08
,ztMatchResult.zAttribute08 AS zAttribute08
,ztMatchResult.zAttribute09 AS Attribute09
,ztMatchResult.zAttribute09 AS zAttribute09
,ztMatchResult.zAttribute10 AS Attribute10
,ztMatchResult.zAttribute10 AS zAttribute10
'
SET @SQLComparison2 = '
,ztMatchResult.zAttribute11 AS Attribute11
,ztMatchResult.zAttribute11 AS zAttribute11
,ztMatchResult.zAttribute12 AS Attribute12
,ztMatchResult.zAttribute12 AS zAttribute12
,ztMatchResult.zAttribute13 AS Attribute13
,ztMatchResult.zAttribute13 AS zAttribute13
,ztMatchResult.zAttribute14 AS Attribute14
,ztMatchResult.zAttribute14 AS zAttribute14
,ztMatchResult.zAttribute15 AS Attribute15
,ztMatchResult.zAttribute15 AS zAttribute15
,ztMatchResult.zAttribute16 AS Attribute16
,ztMatchResult.zAttribute16 AS zAttribute16
,ztMatchResult.zAttribute17 AS Attribute17
,ztMatchResult.zAttribute17 AS zAttribute17
,ztMatchResult.zAttribute18 AS Attribute18
,ztMatchResult.zAttribute18 AS zAttribute18
,ztMatchResult.zAttribute19 AS Attribute19
,ztMatchResult.zAttribute19 AS zAttribute19
,ztMatchResult.zAttribute20 AS Attribute20
,ztMatchResult.zAttribute20 AS zAttribute20
,ztMatchResult.zAttribute21 AS Attribute21
,ztMatchResult.zAttribute21 AS zAttribute21
,ztMatchResult.zAttribute22 AS Attribute22
,ztMatchResult.zAttribute22 AS zAttribute22
,ztMatchResult.zAttribute23 AS Attribute23
,ztMatchResult.zAttribute23 AS zAttribute23
,ztMatchResult.zAttribute24 AS Attribute24
,ztMatchResult.zAttribute24 AS zAttribute24
,ztMatchResult.zAttribute25 AS Attribute25
,ztMatchResult.zAttribute25 AS zAttribute25
,ztMatchResult.zAttribute26 AS Attribute26
,ztMatchResult.zAttribute26 AS zAttribute26
,ztMatchResult.zAttribute27 AS Attribute27
,ztMatchResult.zAttribute27 AS zAttribute27
,ztMatchResult.zAttribute28 AS Attribute28
,ztMatchResult.zAttribute28 AS zAttribute28
,ztMatchResult.zAttribute29 AS Attribute29
,ztMatchResult.zAttribute29 AS zAttribute29
,ztMatchResult.zAttribute30 AS Attribute30
,ztMatchResult.zAttribute30 AS zAttribute30
'
SET @SQLComparison3 = 
'
,'+@ComparisonTable+'.ASSOCIATION_GROUP_NUMBER AS ASSOCIATION_GROUP_NUMBER_OldTable
,'+@ComparisonTable+'.ZASSOCIATION_GROUP_NUMBER AS zASSOCIATION_GROUP_NUMBER_OldTable
,ztMatchResult.ASSOCIATION_GROUP_NUMBER AS ASSOCIATION_GROUP_NUMBER_NewMatch
,NULL AS zASSOCIATION_GROUP_NUMBER_NewMatch
,NULL AS ASSOCIATION_GROUP_NUMBER
,NULL AS zASSOCIATION_GROUP_NUMBER
,CAST(NULL as nvarchar(1)) AS ASSOCIATION_GROUP_RANK
,ztMatchResult.ASSOCIATION_GROUP_SCORE
,ztMatchResult.GROUP_NUMBER01
,ztMatchResult.GROUP_SCORE01
,ztMatchResult.GROUP_NUMBER02
,ztMatchResult.GROUP_SCORE02 
,ztMatchResult.GROUP_NUMBER03 
,ztMatchResult.GROUP_SCORE03 
,ztMatchResult.GROUP_NUMBER04 
,ztMatchResult.GROUP_SCORE04
,ztMatchResult.GROUP_NUMBER05 
,ztMatchResult.GROUP_SCORE05
,ztMatchResult.GROUP_NUMBER06 
,ztMatchResult.GROUP_SCORE06
,ztMatchResult.GROUP_NUMBER07
,ztMatchResult.GROUP_SCORE07
,ztMatchResult.GROUP_NUMBER08
,ztMatchResult.GROUP_SCORE08
,ztMatchResult.GROUP_NUMBER09
,ztMatchResult.GROUP_SCORE09
,ztMatchResult.GROUP_NUMBER10
,ztMatchResult.GROUP_SCORE10
,ztMatchResult.GROUP_NUMBER11
,ztMatchResult.GROUP_SCORE11
,ztMatchResult.GROUP_NUMBER12
,ztMatchResult.GROUP_SCORE12
,ztMatchResult.GROUP_NUMBER13
,ztMatchResult.GROUP_SCORE13
,ztMatchResult.GROUP_NUMBER14
,ztMatchResult.GROUP_SCORE14
,ztMatchResult.GROUP_NUMBER15
,ztMatchResult.GROUP_SCORE15
,ztMatchResult.GROUP_NUMBER16
,ztMatchResult.GROUP_SCORE16
,ztMatchResult.GROUP_NUMBER17
,ztMatchResult.GROUP_SCORE17
,ztMatchResult.GROUP_NUMBER18
,ztMatchResult.GROUP_SCORE18
,ztMatchResult.GROUP_NUMBER19
,ztMatchResult.GROUP_SCORE19
,ztMatchResult.GROUP_NUMBER20
,ztMatchResult.GROUP_SCORE20
'
SET @SQLComparison4 = 
'
,'+@ComparisonTable+'.FlagAttribute01
,'+@ComparisonTable+'.FlagAttribute02
,'+@ComparisonTable+'.FlagAttribute03
,'+@ComparisonTable+'.FlagAttribute04
,'+@ComparisonTable+'.FlagAttribute05
,'+@ComparisonTable+'.FlagAttribute06
,'+@ComparisonTable+'.FlagAttribute07
,'+@ComparisonTable+'.FlagAttribute08
,'+@ComparisonTable+'.FlagAttribute09
,'+@ComparisonTable+'.FlagAttribute10
,'+@ComparisonTable+'.FlagAttribute11
,'+@ComparisonTable+'.FlagAttribute12
,'+@ComparisonTable+'.FlagAttribute13
,'+@ComparisonTable+'.FlagAttribute14
,'+@ComparisonTable+'.FlagAttribute15
,'+@ComparisonTable+'.FlagAttribute16
,'+@ComparisonTable+'.FlagAttribute17
,'+@ComparisonTable+'.FlagAttribute18
,'+@ComparisonTable+'.FlagAttribute19
,'+@ComparisonTable+'.FlagAttribute20
,'+@ComparisonTable+'.FlagAttribute21
,'+@ComparisonTable+'.FlagAttribute22
,'+@ComparisonTable+'.FlagAttribute23
,'+@ComparisonTable+'.FlagAttribute24
,'+@ComparisonTable+'.FlagAttribute25
,'+@ComparisonTable+'.FlagAttribute26
,'+@ComparisonTable+'.FlagAttribute27
,'+@ComparisonTable+'.FlagAttribute28
,'+@ComparisonTable+'.FlagAttribute29
,'+@ComparisonTable+'.FlagAttribute30
'
SET @SQLComparison5 = 
'
,'+@ComparisonTable+'.zAssignedTo
,'+@ComparisonTable+'.zAssignedToOn
,'+@ComparisonTable+'.zReadyForReview
,'+@ComparisonTable+'.zReadyForReviewOn
,'+@ComparisonTable+'.zConfirmed
,'+@ComparisonTable+'.zConfirmedOn
,'+@ComparisonTable+'.zConfirmedBy
,'+@ComparisonTable+'.zRejected
,'+@ComparisonTable+'.zRejectedOn
,'+@ComparisonTable+'.zRejectedBy
,'+@ComparisonTable+'.zSplit
,'+@ComparisonTable+'.zDoubleCheck

,''Transform'' AS AddedBy
,getdate() AS AddedOn
,''trGMR_Delta_Ins'' AS AddedVia
,CONVERT(nvarchar(50), NULL) AS ChangedBy
,CONVERT(datetime, NULL) AS ChangedOn
,CONVERT(nvarchar(50), NULL) AS ChangedVia
,CONVERT(nvarchar(50), NULL) AS Status
,CONVERT(nvarchar(50), NULL) AS boaStatus

 INTO ztGMR_Delta_'+@zCheckWithinGroup+'

 FROM ztMatchResult
LEFT OUTER JOIN '+@ComparisonTable+'
ON  CONVERT(nvarchar(50),'+@ComparisonTable+'.zSource) = CONVERT(nvarchar(50),ztMatchResult.zSource) 
AND '+@ComparisonTable+'.Number = ztMatchResult.Number
WHERE ztMatchResult.zCheckWithinGroup = '+@zCheckWithinGroup+'
'

SET @SQLComparison6 = @SQLComparison1 + @SQLComparison2 + @SQLComparison3 + @SQLComparison4 + @SQLComparison5
--print @SQLComparison1
--print @SQLComparison2
--print @SQLComparison3
--print @SQLComparison4
--print @SQLComparison5
EXECUTE sp_executesql @SQLComparison6

--select * from ztGMR_Delta where association_group_number_oldtable is not null

END

BEGIN
SET @PostSQL = '
Update ztGMR_Delta_'+ @zCheckWithinGroup+ ' set Number = left(coalesce(Number,''''),50)
Alter table ztGMR_Delta_'+ @zCheckWithinGroup+ ' alter column Number nvarchar(50) not null
Alter table ztGMR_Delta_'+ @zCheckWithinGroup+ ' alter column zSource nvarchar(50) not null
Alter table ztGMR_Delta_'+ @zCheckWithinGroup+ ' alter column zCheckWithinGroup int not null
'
--print @PostSQL
EXECUTE sp_executesql @PostSQL
END

BEGIN
DECLARE @PostSQL2 nvarchar(1000) = '
ALTER TABLE ztGMR_Delta_'+ @zCheckWithinGroup+ ' ADD CONSTRAINT PK_ztGMR_Delta_zID_zSource_Number'
						+ '_' + @zCheckWithinGroup+ ' PRIMARY KEY (zSource, Number, zCheckWithinGroup)
'

--print @PostSQL2
EXECUTE sp_executesql @PostSQL2
END


--select * from ztGMR_Delta_100
--where association_group_number_oldtable is not null

	END

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_DeltaRun]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
 
 
 
CREATE PROCEDURE [dbo].[webGMR_Selection_DeltaRun] @zCheckWithinGroup int, @boaUserEmail nvarchar(200)
AS
BEGIN
Exec webGMR_Selection_WfStatusRunningUpd @zCheckWithinGroup            				-- 005   ---- Extra in Orchestrate
 
EXEC webGMR_Selection_BackupOfTables  @zCheckWithinGroup                            -- 010
 
EXEC webGMR_Selection_ztMatchResultIns    @zCheckWithinGroup                        --105
 
EXEC webGMR_Selection_Delta_ComparisonTableIns   @zCheckWithinGroup                 --150
 
EXEC webGMR_Selection_DeltaIns @zCheckWithinGroup              				        --200
 
EXEC webGMR_Selection_Delta_ClusterIns    @zCheckWithinGroup        				--210
 
 
EXEC webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBERUpd @zCheckWithinGroup      	--220

EXEC webGMR_Selection_Delta_ASSOCIATION_GROUP_NUMBER_Restore_Upd @zCheckWithinGroup	--221 --new
 
EXEC webGMR_Selection_ztGMR_Delta_AssignNewRecordToExistingAssignedGroupsUpd @zCheckWithinGroup   --225
 
EXEC webGMR_Selection_ztGMR_Delta_NotRelatedzIDUpd     @zCheckWithinGroup           		 --225 -- new
 
EXEC webGMR_Selection_ztGMR_Delta_ReOpenMatchGroupsUpd   @zCheckWithinGroup      		 --230
 
EXEC webGMR_Selection_Delta_RemoveSplitWithAssociatedGroupUpd   @zCheckWithinGroup    		 --235
 
EXEC webGMR_Selection_ztGMRDel   @zCheckWithinGroup                              	         --300
 
EXEC webGMR_Selection_ztGMR_ztGMR_DeltaIns     @zCheckWithinGroup                    		 --310
 
EXEC webGMR_Selection_ASSOCIATION_GROUP_RANK_RedefineUpd   @zCheckWithinGroup            	 --320
 
EXEC webGMR_Selection_zIDUpd  @zCheckWithinGroup              					---330
 
--updated PP: 25032026---------------------------------------------------------------------------------
/*zMaster flags*/
EXEC webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpd @zCheckWithinGroup          	 --400
 
/*BP only Flags */ 
EXEC webGMR_Selection_BPDD_MasterSystem_AutomaticFlagsInfoUpd @zCheckWithinGroup			--322 20260113
--------------------------------------------------------------------------------------------------------
 
--EXEC webGMR_Selection_BPDD_EarliestDeploymentUpd @zCheckWithinGroup							--405 20260113 not available here
 
EXEC webGMR_Selection_MatchReviewTableStatusUpd  @zCheckWithinGroup                  		-- 410
 
EXEC webGMR_Selection_Status_zLeadSubordinateNotSetUpd @zCheckWithinGroup           	       --- 420
 
EXEC webGMR_Selection_AutoIdentificationAndConfirmationUpd  @zCheckWithinGroup       		--430
 
EXEC webGMR_Selection_BankDetails_BPCO_CUST_SUPPDelIns   @zCheckWithinGroup      	      --- 500
 
EXEC webGMR_Selection_CompanyCode_BPCO_CUST_SUPPDelIns    @zCheckWithinGroup      		-- 510
 
EXEC webGMR_Selection_PurchNSalesOrg_BPCO_CUST_SUPPDelIns  @zCheckWithinGroup         		-- 520
 
EXEC webGMR_Selection_TaxNumbers_BPCO_CUST_SUPPDelIns  @zCheckWithinGroup        		 --530
 
EXEC webGMR_Selection_Description_MATNDelIns    @zCheckWithinGroup       			 --600
 
EXEC webGMR_Selection_EAN_MATNDelIns @zCheckWithinGroup            				--610
 
EXEC webGMR_Selection_UoM_MATNDelIns     @zCheckWithinGroup       				--620
 
EXEC webGMR_Selection_Valuation_MATNDelIns    @zCheckWithinGroup      				--630
 
EXEC webGMR_Selection_Plants_MATNDelIns   @zCheckWithinGroup      				--640
 
EXEC webGMR_Selection_PIR_MATNDelIns     @zCheckWithinGroup         			-----------650
 
EXEC webGMR_Selection_PurchasingDocument_MATNDelIns   @zCheckWithinGroup       			 ---660
 
EXEC webGMR_Selection_PurchasingSourceList_MATNDelIns    @zCheckWithinGroup      		 ---670
 
EXEC webGMR_Selection_SalesOrder_MATNDelIns   @zCheckWithinGroup        				---680
 
EXEC webGMR_Selection_BOMComponent_MATNDelIns    @zCheckWithinGroup          			 --690
 
EXEC webGMR_Selection_MaterialToBOMLink_MATNDelIns  @zCheckWithinGroup      			--700
 
EXEC webGMR_Selection_POText_MATNDelIns   @zCheckWithinGroup                			-----710
 
EXEC webGMR_Selection_StorageLocation_MATNDelIns  @zCheckWithinGroup          			--720
 
EXEC webGMR_Selection_zHierarchyLevel01Upd  @zCheckWithinGroup                 			--800
 
EXEC webGMR_Selection_zHierarchyLevel03Upd     @zCheckWithinGroup             			 --820
 
EXEC webGMR_Selection_zHierarchyLevel04Upd    @zCheckWithinGroup                			 --830
 
EXEC webGMR_Selection_zHierarchyLevel02Upd     @zCheckWithinGroup             			--840
 
EXEC webGMR_Selection_zHierarchyLevel05Upd     @zCheckWithinGroup             			--
EXEC webGMR_Selection_zHierarchyLevel06Upd     @zCheckWithinGroup             			--
EXEC webGMR_Selection_zHierarchyLevel07Upd     @zCheckWithinGroup             			--
EXEC webGMR_Selection_zHierarchyLevel08Upd     @zCheckWithinGroup             			--
EXEC webGMR_Selection_zHierarchyLevel09Upd     @zCheckWithinGroup             			--
EXEC webGMR_Selection_zHierarchyLevel10Upd     @zCheckWithinGroup             			--
 
 
EXEC webGMR_Selection_zHierarchyLevel02SecurityRoleIns  @zCheckWithinGroup    			 --850
 
EXEC webGMR_Selection_ztGMR_NullTo0Upd @zCheckWithinGroup 

EXEC webGMR_Selection_ztGMRSingleRecords_Ins @zCheckWithinGroup						-- 860
EXEC webGMR_SelectionSingleRecords_DropRecreateIndexUpd								-- 870
 
EXEC webGMR_Selection_Delta_ReportsGoneRecordsDelIns  @zCheckWithinGroup      			----880
 
EXEC webGMR_Selection_Delta_ReportsNewRecordsDelIns   @zCheckWithinGroup        			  --890
 
EXEC webGMR_ASSOCIATION_GROUP_NUMBERCountUpdSel @zCheckWithinGroup --895
 
EXEC webGMR_Selection_HybridHierarchyAutomatedUpd @zCheckWithinGroup --897

/*BP only Flags - step to execute again to fix problem with confirmation button - PP changed on 28/04/2026*/ 
EXEC webGMR_Selection_BPDD_MasterSystem_AutomaticFlagsInfoUpd @zCheckWithinGroup			--322 20260113
--------------------------------------------------------------------------------------------------------
 
EXEC webGMR_Selection_DropRecreateIndexUpd            						 ---900
 
EXEC webGMR_Selection_ztGMR_DownloadPage_BPCO_CUST_SUPPIns   @zCheckWithinGroup      		 --910
--go
--EXEC webGMR_Selection_MatchValue_DelIns   @zCheckWithinGroup             			 ---950                        
 
EXEC webGMR_Selection_ExecutionAuditUpd    @zCheckWithinGroup, @boaUserEmail     	 ----999
 
EXEC webGMR_Selection_zRunProcessUpd    @zCheckWithinGroup        				 -----1000
 
EXEC webGMR_Selection_WfStatusNewUpd    @zCheckWithinGroup          				  ---1010
 
EXEC webGMR_Selection_WfStatusCompletedUpd  @zCheckWithinGroup         				 --1020
 
 
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Description_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE Procedure [dbo].[webGMR_Selection_Description_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_Description'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_Description FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_Description
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_Description
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MAKT_SPRAS
,MAKT_MAKTX
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MAKT_SPRAS
,MAKT_MAKTX
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_DropRecreateIndexUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_DropRecreateIndexUpd]
AS
BEGIN
DROP INDEX [ztGMR_zLeadSubordinate] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_zSource] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_zID] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_zCheckWithinGroup] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_zASSOCIATION_GROUP_NUMBER] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_Number] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_ASSOCIATION_GROUP_RANK] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_ASSOCIATION_GROUP_NUMBER] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
DROP INDEX [IX_zASSOCIATION_GROUP_NUMBER_zCheckWithinGroup_Status] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
ALTER TABLE [ztGMR] DROP CONSTRAINT [PK_ztGMR] WITH ( ONLINE = OFF )
ALTER TABLE [ztGMR] ADD  CONSTRAINT [PK_ztGMR] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_ASSOCIATION_GROUP_NUMBER] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[ASSOCIATION_GROUP_NUMBER] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_ASSOCIATION_GROUP_RANK] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[ASSOCIATION_GROUP_RANK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_Number] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_zASSOCIATION_GROUP_NUMBER] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[ZASSOCIATION_GROUP_NUMBER] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_zCheckWithinGroup] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[zCheckWithinGroup] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_zID] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[zID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_zSource] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[zSource] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [ztGMR_zLeadSubordinate] ON [WRKMATCHREVIEW].[dbo].[ztGMR]
(
	[zLeadSubordinate] ASC
)
INCLUDE([zCheckWithinGroup],[Number],[zID]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
CREATE NONCLUSTERED INDEX [IX_zASSOCIATION_GROUP_NUMBER_zCheckWithinGroup_Status]
ON [dbo].[ztGMR] 
([ZASSOCIATION_GROUP_NUMBER])
INCLUDE ([zCheckWithinGroup],[Status]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_EAN_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_EAN_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
EAN: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_EAN'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_EAN FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_EAN
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_EAN
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MEAN_MEINH
,MEAN_EAN11
,MEAN_LFNUM
,MEAN_EANTP
,MEAN_HPEAN
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MEAN_MEINH
,MEAN_EAN11
,MEAN_LFNUM
,MEAN_EANTP
,MEAN_HPEAN
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ExecutionAuditUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_ExecutionAuditUpd]
 @zCheckWithinGroup nvarchar(100)
,@boaUserEmail nvarchar(255)
AS
BEGIN

DECLARE @zRunProcess nvarchar(50)				= (SELECT zRunProcess FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END

IF @zRunProcess = 'Initial'
BEGIN
UPDATE xtGMR_Selection
SET ExecutionComment = 'Initial process successfully finished.'
,ExecutedOn = getdate()
,ExecutedBy = @boaUserEmail
WHERE  zCheckWithinGroup = @zCheckWithinGroup
END


IF @zRunProcess = 'Delta'
BEGIN
UPDATE xtGMR_Selection
SET ExecutionComment = 'Delta process with Batch Group '+@zCheckWithinGroup+' successfully finished.'
,ExecutedOn = getdate()
,ExecutedBy = @boaUserEmail
WHERE  zCheckWithinGroup = @zCheckWithinGroup
END

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_HybridHierarchyAutomatedUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_Selection_HybridHierarchyAutomatedUpd] @zCheckWithinGroup int AS

BEGIN

/*Updates the zHierarchyLevel02 column in ztGMR from the view registered in (MatchReview > Parameter > Process Details > Hierarchy Levels > Level 02 Input)*/
EXEC webGMR_Selection_zHierarchyLevel02Upd @zCheckWithinGroup 

/*Adds the Level02 Security Role in to the security roles assignments table + Additional UNION of the ztHierarchyPriority to get all the values, in case a value does not exist on its own in a group*/
EXEC webGMR_Selection_zHierarchyLevel02SecurityRoleIns @zCheckWithinGroup 

/*insert into the ztClusterConfig all the active string aggregation of the xtSecurityRoles table and the NoCluster to avoid missing groups.*/
EXEC webGMR_Selection_ClusterConfigIns @zCheckWithinGroup 

/*CP 20260528 - not applicable anymore in V2
/*Automatically creates Security Roles (in CranSoft) for each Cluster in ztClusterConfig, just not for the NoCluster one - this must be maintained manually*/
EXEC webGMR_Selection_ClusterSecurityRoleIns @zCheckWithinGroup 
*/
/*CP 20260528 - not applicable anymore in V2
/*adds created Security Roles to the ztClusterConfig table according their position in the commas, e.g. UKMC, Hub --> Reviewer, Approver - UKMC, Hub, Med/Kudos --> Reviewer, DoubleChecker, Approver. 
The function boaGetWord ignores the / if a SecurityDefinitionValue is combined as a name, it will take only the ones that have a comma*/
EXEC webGMR_Selection_ClusterConfigAssignSecurityRoleIns @zCheckWithinGroup 
*/

/*procedure to update ztGMR Cluster columns from the ztClusterConfig table
Cluster				
ClusterReviewer		
ClusterDoubleChecker
ClusterValidator	
ClusterValidator2
ClusterValidator3
ClusterApprover		
ClusterPowerUser	
*/
EXEC [webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02Upd] @zCheckWithinGroup

/*CP 20260528 - not applicable anymore in V2
/*Automatically Inserts the UserID that is inserted in the WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUserAssignment. 
This adds the user then into the RoleUser table (Admin > Security > Security Management > Security Roles > in one of the existing X030 Roles)*/
EXEC webGMR_Selection_ClusterSecurityRoleUserIDIns @zCheckWithinGroup


/*Automatically Inserts the UserID that is inserted in the CranSoft.dbo.[RoleUser]. 
This adds the user then into the RoleUser table (Admin > Security > Security Management > Security Roles > in one of the existing X030 Roles)*/
EXEC webGMR_Selection_ClusterSecurityLevel02RoleUserIDIns @zCheckWithinGroup

/*Automatically Inserts the UserID that is inserted in the WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser. This add the user then into the RoleUser table (Admin > Security > Security Management > Security Roles > in one of the existing X030 Roles)
insert user from CranSoft.dbo.RoleUser into security user with a like statement to get as well all the different clusters. If the user is in any PowerUser role, it will have a 1 AS IsApprover, else 0*/
EXEC webGMR_Selection_ClusterSecurityLevel02CranSoftRoleUserIDIns @zCheckWithinGroup -- insert the users from the All Security roles into the security roles table
*/
/*Users must be assigned to the X030 roles before running this procedure. This updates the ztGMR_ASSOCIATION_GROUP_NUMBER table with the Cluster info and all the user assigned to this Cluster concatenated with "<"
(the same SP behind the button from the Cluster Page)*/
EXEC webGMR_ASSOCIATION_GROUP_NUMBERClusterUserIDsUpd @zCheckWithinGroup
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_InitialRun]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_InitialRun] @zCheckWithinGroup int, @boaUserEmail nvarchar(200)
AS
BEGIN
EXEC webGMR_Selection_WfStatusRunningUpd @zCheckWithinGroup  --005  ------------------------------------------- This is Extra present in Orchestrate
 
EXEC webGMR_Selection_BackupOfTables @zCheckWithinGroup --010
 
EXEC webGMR_Selection_ztGMRDel @zCheckWithinGroup --100
 
EXEC webGMR_Selection_ztMatchResultIns @zCheckWithinGroup    --105 ---------------- SQL length issue 
--EXEC webGMR_Selection_ztMatchResultIns_V1 @zCheckWithinGroup  -- 105 ---------------- New SQL variable to solve length issue 
 
EXEC webGMR_Selection_ztGMR_ztMatchResultIns @zCheckWithinGroup --180
 
EXEC webGMR_Selection_ASSOCIATION_GROUP_RANK_RedefineUpd @zCheckWithinGroup --200
 
EXEC webGMR_Selection_zIDUpd @zCheckWithinGroup -- 210
 
EXEC webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpd @zCheckWithinGroup  --290
 
EXEC webGMR_Selection_MatchReviewTableStatusUpd @zCheckWithinGroup --410
 
EXEC webGMR_Selection_Status_zLeadSubordinateNotSetUpd @zCheckWithinGroup --420
 
EXEC webGMR_Selection_AutoIdentificationAndConfirmationUpd @zCheckWithinGroup --430
 
EXEC webGMR_Selection_BankDetails_BPCO_CUST_SUPPDelIns @zCheckWithinGroup --500
 
EXEC webGMR_Selection_CompanyCode_BPCO_CUST_SUPPDelIns @zCheckWithinGroup --510
 
EXEC webGMR_Selection_PurchNSalesOrg_BPCO_CUST_SUPPDelIns @zCheckWithinGroup --520
 
EXEC webGMR_Selection_TaxNumbers_BPCO_CUST_SUPPDelIns @zCheckWithinGroup --530
 
EXEC webGMR_Selection_Description_MATNDelIns @zCheckWithinGroup --600
 
EXEC webGMR_Selection_EAN_MATNDelIns @zCheckWithinGroup --610
 
EXEC webGMR_Selection_UoM_MATNDelIns @zCheckWithinGroup --620
 
EXEC webGMR_Selection_Valuation_MATNDelIns @zCheckWithinGroup --630
 
EXEC webGMR_Selection_Plants_MATNDelIns @zCheckWithinGroup --640
 
EXEC webGMR_Selection_PIR_MATNDelIns @zCheckWithinGroup --650
 
EXEC webGMR_Selection_PurchasingDocument_MATNDelIns @zCheckWithinGroup --660
 
EXEC webGMR_Selection_PurchasingSourceList_MATNDelIns @zCheckWithinGroup --670
 
EXEC webGMR_Selection_SalesOrder_MATNDelIns @zCheckWithinGroup --680
 
EXEC webGMR_Selection_BOMComponent_MATNDelIns @zCheckWithinGroup --690
 
EXEC webGMR_Selection_MaterialToBOMLink_MATNDelIns @zCheckWithinGroup  --700
 
EXEC webGMR_Selection_POText_MATNDelIns @zCheckWithinGroup --710
 
EXEC webGMR_Selection_StorageLocation_MATNDelIns @zCheckWithinGroup --720 
 
EXEC webGMR_Selection_zHierarchyLevel01Upd @zCheckWithinGroup --800
 
EXEC webGMR_Selection_zHierarchyLevel03Upd @zCheckWithinGroup --820
 
EXEC webGMR_Selection_zHierarchyLevel04Upd @zCheckWithinGroup --830
 
EXEC webGMR_Selection_zHierarchyLevel02Upd @zCheckWithinGroup --840
 
EXEC webGMR_Selection_zHierarchyLevel02SecurityRoleIns @zCheckWithinGroup --850
 
EXEC webGMR_Selection_ztGMR_NullTo0Upd @zCheckWithinGroup

EXEC webGMR_ASSOCIATION_GROUP_NUMBERCountUpdSel @zCheckWithinGroup --860

EXEC webGMR_Selection_HybridHierarchyAutomatedUpd @zCheckWithinGroup --870

EXEC webGMR_Selection_DropRecreateIndexUpd  --900
 
EXEC webGMR_Selection_ztGMR_DownloadPage_BPCO_CUST_SUPPIns @zCheckWithinGroup  --910
--GO 
--EXEC webGMR_Selection_MatchValue_DelIns @zCheckWithinGroup --950  
 
 
EXEC webGMR_Selection_ztGMRSingleRecords_Ins @zCheckWithinGroup -- 970
 
EXEC webGMR_SelectionSingleRecords_DropRecreateIndexUpd -- 972
 
 
EXEC webGMR_Selection_ExecutionAuditUpd @zCheckWithinGroup, @boaUserEmail --999
 
EXEC webGMR_Selection_zRunProcessUpd @zCheckWithinGroup  --1000
 
EXEC webGMR_Selection_WfStatusNewUpd @zCheckWithinGroup --1010  
 
EXEC webGMR_Selection_WfStatusCompletedUpd @zCheckWithinGroup --1020 

END




GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_MatchReviewTableStatusUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:          Carole Popp
-- Create date:     20200903
-- Description:     Updates the Status of each record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Selection_MatchReviewTableStatusUpd] 
@zCheckWithinGroup nvarchar(100)
AS
BEGIN

      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

UPDATE ztGMR 
SET [Status] = (SELECT CASE WHEN ((ISNULL(zMaster, 0) = 1 AND ISNULL(zDuplicate, 0) = 0 AND zDuplicateTo IS NULL AND ISNULL(zSubordinate, 0) = 0 AND zSubordinateTo IS NULL) OR
             ISNULL(zMaster, 0) = 0 AND (zDuplicate = 1 AND zDuplicateTo IS NOT NULL) OR
             ISNULL(zMaster, 0) = 0 AND (zSubordinate = 1 AND zSubordinateTo IS NOT NULL))
 AND ISNULL(ztGMR.BOASTATUS, '''') <> '1'
 THEN 'CranSoft.Status.Running' ELSE 'CranSoft.Status.Stopped' END)
WHERE  zCheckWithinGroup = @zCheckWithinGroup
END
 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_MatchValue_DelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_MatchValue_DelIns](
	@zCheckWithinGroup int
)
AS
BEGIN

	--preare table to store values
	DELETE FROM ztGMR_Appendix_MatchValue WHERE zCheckWithinGroup = @zCheckWithinGroup

	INSERT INTO ztGMR_Appendix_MatchValue(
		zSource, zSystem, zCheckWithinGroup, 
		Number, zNumber, PrimaryKey,
		GROUP_NUMBER01, GROUP_NUMBER02, GROUP_NUMBER03, GROUP_NUMBER04, GROUP_NUMBER05, GROUP_NUMBER06, GROUP_NUMBER07, GROUP_NUMBER08, GROUP_NUMBER09, GROUP_NUMBER10,
		GROUP_NUMBER11, GROUP_NUMBER12, GROUP_NUMBER13, GROUP_NUMBER14, GROUP_NUMBER15, GROUP_NUMBER16, GROUP_NUMBER17, GROUP_NUMBER18, GROUP_NUMBER19, GROUP_NUMBER20
		)
	SELECT zSource
		,zSystem
		,zCheckWithinGroup
		,Number
		,zNumber
		,CONCAT(REPLACE(zSystem,'_',''),'_',Number,'_',zType)
		,GROUP_NUMBER01
		,GROUP_NUMBER02
		,GROUP_NUMBER03
		,GROUP_NUMBER04
		,GROUP_NUMBER05
		,GROUP_NUMBER06
		,GROUP_NUMBER07
		,GROUP_NUMBER08
		,GROUP_NUMBER09
		,GROUP_NUMBER10
		,GROUP_NUMBER11
		,GROUP_NUMBER12
		,GROUP_NUMBER13
		,GROUP_NUMBER14
		,GROUP_NUMBER15
		,GROUP_NUMBER16
		,GROUP_NUMBER17
		,GROUP_NUMBER18
		,GROUP_NUMBER19
		,GROUP_NUMBER20
		FROM ztGMR
		WHERE zCheckWithinGroup = @zCheckWithinGroup
		AND ASSOCIATION_GROUP_NUMBER IS NOT NULL

	-- Read from batchgroup data
	DECLARE @MatchDB uniqueidentifier,
			@SystemType sysname,
			@ReviewType sysname,
			@Policy01 sysname, 
			@Policy02 sysname, 
			@Policy03 sysname,
			@Policy04 sysname,
			@Policy05 sysname, 
			@Policy06 sysname,
			@Policy07 sysname,
			@Policy08 sysname,
			@Policy09 sysname,
			@Policy10 sysname,
			@Policy11 sysname,
			@Policy12 sysname,
			@Policy13 sysname,
			@Policy14 sysname,
			@Policy15 sysname,
			@Policy16 sysname,
			@Policy17 sysname,
			@Policy18 sysname,
			@Policy19 sysname,
			@Policy20 sysname

	SELECT
		@MatchDB = zMatchResultDatabase,
		@SystemType = zSystem,
		@ReviewType = zReviewType,
		@Policy01 = GROUP_NUMBER01,
		@Policy02 = GROUP_NUMBER02,
		@Policy03 = GROUP_NUMBER03,
		@Policy04 = GROUP_NUMBER04,
		@Policy05 = GROUP_NUMBER05,
		@Policy06 = GROUP_NUMBER06,
		@Policy07 = GROUP_NUMBER07,
		@Policy08 = GROUP_NUMBER08,
		@Policy09 = GROUP_NUMBER09,
		@Policy10 = GROUP_NUMBER10,
		@Policy11 = GROUP_NUMBER11,
		@Policy12 = GROUP_NUMBER12,
		@Policy13 = GROUP_NUMBER13,
		@Policy14 = GROUP_NUMBER14,
		@Policy15 = GROUP_NUMBER15,
		@Policy16 = GROUP_NUMBER16,
		@Policy17 = GROUP_NUMBER17,
		@Policy18 = GROUP_NUMBER18,
		@Policy19 = GROUP_NUMBER19,
		@Policy20 = GROUP_NUMBER20

		FROM xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup

	--get database
	Declare @Database sysname = (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList WHERE DataSourceID = @MatchDB)

	DECLARE @ExecutionNumber int = 1
	--FOR EACH POLICY
	WHILE @ExecutionNumber < 20
	BEGIN

		DECLARE @Policy_CJT sysname = CASE
			WHEN @ExecutionNumber = 1  then REPLACE(@Policy01, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 2  then REPLACE(@Policy02, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 3  then REPLACE(@Policy03, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 4  then REPLACE(@Policy04, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 5  then REPLACE(@Policy05, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 6  then REPLACE(@Policy06, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 7  then REPLACE(@Policy07, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 8  then REPLACE(@Policy08, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 9  then REPLACE(@Policy09, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 10 then REPLACE(@Policy10, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 11 then REPLACE(@Policy11, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 12 then REPLACE(@Policy12, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 13 then REPLACE(@Policy13, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 14 then REPLACE(@Policy14, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 15 then REPLACE(@Policy15, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 16 then REPLACE(@Policy16, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 17 then REPLACE(@Policy17, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 18 then REPLACE(@Policy18, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 19 then REPLACE(@Policy19, 'GROUP_NUMBER_','CJT_')
			WHEN @ExecutionNumber = 20 then REPLACE(@Policy20, 'GROUP_NUMBER_','CJT_')

			ELSE '' END

		DECLARE @Policy_Number sysname = CASE
			WHEN @ExecutionNumber = 1  then REPLACE(@Policy01, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 2  then REPLACE(@Policy02, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 3  then REPLACE(@Policy03, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 4  then REPLACE(@Policy04, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 5  then REPLACE(@Policy05, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 6  then REPLACE(@Policy06, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 7  then REPLACE(@Policy07, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 8  then REPLACE(@Policy08, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 9  then REPLACE(@Policy09, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 10 then REPLACE(@Policy10, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 11 then REPLACE(@Policy11, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 12 then REPLACE(@Policy12, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 13 then REPLACE(@Policy13, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 14 then REPLACE(@Policy14, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 15 then REPLACE(@Policy15, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 16 then REPLACE(@Policy16, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 17 then REPLACE(@Policy17, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 18 then REPLACE(@Policy18, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 19 then REPLACE(@Policy19, 'GROUP_NUMBER_','')
			WHEN @ExecutionNumber = 20 then REPLACE(@Policy20, 'GROUP_NUMBER_','')
			ELSE '' END

		---ITERATE POLICY ROWS
		DECLARE @wa_priority int, @wa_policyID int, @wa_column nvarchar(150), @wa_database sysname, @wa_object sysname
		/*only works for SQL Server 2016 and upper*//*DROP TABLE IF EXISTS #temp_table_cursor*/

		IF OBJECT_ID('tempdb.dbo.#temp_table_cursor', 'U') IS NOT NULL
		DROP TABLE #temp_table_cursor;

		CREATE TABLE #temp_table_cursor([Priority] int, PolicyID int, PrimaryColumn nvarchar(150), PrimaryDataBase sysname, PrimarySystemObject sysname, RevisedPrimaryColumn sysname)
		DECLARE @sql_table_cursor nvarchar(MAX) = '
				INSERT INTO  #temp_table_cursor
				SELECT Priority, MatchingPolicy, PrimaryColumn, [Database] as PrimaryDataBase, PrimarySystemObject, RevisedPrimaryColumn
				FROM '+@Database+'.dbo.PolicyDetail
				INNER JOIN CranSoft.dbo.DataSource
				ON DataSourceID = PrimaryDataBase
				WHERE MatchingPolicy = '+@Policy_Number+'
					ORDER BY Priority ASC'

		EXEC sp_executesql @sql_table_cursor
		--OPEN CURSOR
		DECLARE PolicyDetailCursor CURSOR LOCAL FAST_FORWARD FOR
		SELECT [Priority], PolicyID, PrimaryColumn, PrimaryDataBase, PrimarySystemObject
			FROM #temp_table_cursor
					ORDER BY Priority ASC
		OPEN PolicyDetailCursor

		FETCH NEXT FROM PolicyDetailCursor
			INTO @wa_priority, @wa_policyID, @wa_column, @wa_database, @wa_object

		WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE @prep_table sysname = 'Pre_'+cast(@wa_policyID as nvarchar(10))+'_'+@wa_database+'_'+@wa_object

			DECLARE @sql_prep nvarchar(MAX)= 'UPDATE a
				SET MATCH_VALUE0'+CAST(@ExecutionNumber AS nvarchar(10))+' = 
					( CASE WHEN ISNULL(MATCH_VALUE0'+CAST(@ExecutionNumber AS nvarchar(10))+','''') = '''' THEN Value
						ELSE MATCH_VALUE0'+CAST(@ExecutionNumber AS nvarchar(10))+' + '' | ''+Value END )
				FROM ztGMR_Appendix_MatchValue a
				INNER JOIN (
					SELECT PrimaryKey, '+@wa_column+' as Value 
					FROM '+@Database+'.dbo.'+@prep_table+'
				) as b
				ON a.PrimaryKey = b.PrimaryKey
				WHERE a.zCheckWithinGroup = '+CAST(@zCheckWithinGroup AS nvarchar(10))+'
				'
			PRINT @sql_prep
			/*DECLARE @sql nvarchar(MAX) = '
				UPDATE a
				SET MatchValue0'+CAST(@ExecutionNumber AS nvarchar(10))+' = 
					( CASE WHEN MatchValue0'+CAST(@ExecutionNumber AS nvarchar(10))+' = '''' THEN Value
						ELSE MatchValue0'+CAST(@ExecutionNumber AS nvarchar(10))+' + '' | ''+Value END )
				FROM #temp_ztGMR_MatchingValues a
				INNER JOIN (
					SELECT DISTINCT ClusterNumberSerialized, 
					c1.PrimarySystemKey,
					REPLACE(REPLACE(c1.PrimarySystemKey,'''+@SystemType+'_'', '''' ),''_'+@ReviewType+''','''') as Number,
					c1.Primary_'+REPLACE(@wa_column,'_','')+' as Value
					FROM '+@Database+'.dbo.'+@Policy_CJT+' c1
					INNER JOIN '+@Database+'.dbo.'+@Policy_CJT+'_IsMatch c2
					ON c1.PrimaryInternalID = c2.PrimaryInternalID
					and c1.SecondaryInternalID = c2.SecondaryInternalID 
				) as b
				ON a.Number = b.Number
				AND LTRIM(a.GROUP_NUMBER0'+CAST(@ExecutionNumber AS nvarchar(10))+') = CAST(b.ClusterNumberSerialized as nvarchar(10))
				'
			*/
			--PRINT @sql
			EXEC sp_executesql @sql_prep
		
			FETCH NEXT FROM PolicyDetailCursor
				INTO @wa_priority, @wa_policyID, @wa_column, @wa_database, @wa_object
		END

		CLOSE PolicyDetailCursor
		DEALLOCATE PolicyDetailCursor
		--CLOSE CURSOR

		SELECT @ExecutionNumber = @ExecutionNumber+1

	END

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_MaterialToBOMLink_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_MaterialToBOMLink_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_MaterialToBOMLink'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_MaterialToBOMLink FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_MaterialToBOMLink
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_MaterialToBOMLink
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MAST_WERKS
,MAST_STLAN
,MAST_STLNR
,MAST_STLAL
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MAST_WERKS
,MAST_STLAN
,MAST_STLNR
,MAST_STLAL
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_PartnerFunctions_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   PROCEDURE [dbo].[webGMR_Selection_PartnerFunctions_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20250227
Description: Inital insert of BPCO, CUST, SUPP data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_BP_PartnerFunctions'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputPartnerFunctions FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('BPDD', 'BPCO', 'CUST', 'SUPP')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_PartnerFunctions
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_PartnerFunctions
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,KNVP_WYT3_VKORG_EKORG
,KNVP_WYT3_VTWEG
,KNVP_WYT3_LTSNR
,KNVP_WYT3_SPART
,KNVP_WYT3_WERKS
,KNVP_WYT3_PARVW
,KNVP_WYT3_PARZA
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,KNVP_WYT3_VKORG_EKORG
,KNVP_WYT3_VTWEG
,KNVP_WYT3_LTSNR
,KNVP_WYT3_SPART
,KNVP_WYT3_WERKS
,KNVP_WYT3_PARVW
,KNVP_WYT3_PARZA
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.PARTNER 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_PIR_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE Procedure [dbo].[webGMR_Selection_PIR_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_PIR'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_PIR FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_PIR
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_PIR
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,EINA_INFNR
,EINA_MATKL
,EINA_LIFNR
,EINE_EKORG
,EINE_ESOKZ
,EINE_WERKS
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,EINA_INFNR
,EINA_MATKL
,EINA_LIFNR
,EINE_EKORG
,EINE_ESOKZ
,EINE_WERKS
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Plants_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_Plants_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_Plants'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_Plants FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_Plants
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_Plants
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MARC_WERKS
,MARC_EKGRP
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MARC_WERKS
,MARC_EKGRP
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_POText_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE Procedure [dbo].[webGMR_Selection_POText_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_POText'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_POText FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_POText
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_POText
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,zCategory
,MAKT_SPRAS
,MAKT_MAKTX
,POText
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,zCategory
,MAKT_SPRAS
,MAKT_MAKTX
,POText
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_PurchasingDocument_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_PurchasingDocument_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_PurchasingDocument'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_PurchasingDocument FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_PurchasingDocument
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_PurchasingDocument
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,EKKO_EBELN
,EKKO_BUKRS
,EKKO_BSTYP
,EKPO_WERKS
,EKPO_EBELP
,EKPO_MATNR
,EKPO_MENGE
,EKPO_MEINS
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,EKKO_EBELN
,EKKO_BUKRS
,EKKO_BSTYP
,EKPO_WERKS
,EKPO_EBELP
,EKPO_MATNR
,EKPO_MENGE
,EKPO_MEINS
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_PurchasingSourceList_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_PurchasingSourceList_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_PurchasingSourceList'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_PurchasingSourceList FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_PurchasingSourceList
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_PurchasingSourceList
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,EORD_WERKS
,EORD_ZEORD
,EORD_LIFNR
,EORD_FLIFN
,EORD_EKORG
,EORD_VRTYP
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,EORD_WERKS
,EORD_ZEORD
,EORD_LIFNR
,EORD_FLIFN
,EORD_EKORG
,EORD_VRTYP
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_PurchNSalesOrg_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   PROCEDURE [dbo].[webGMR_Selection_PurchNSalesOrg_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Inital insert of BPCO, CUST, SUPP data

Author:    John Furzeman
Date:      20251113
Description: Add Deployment
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_BP_PurchNSalesOrg'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputPurchNSalesOrg FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('BPDD', 'BPCO', 'CUST', 'SUPP')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_PurchNSalesOrg
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_PurchNSalesOrg
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,KNVV_LFM1_VKORG_EKORG
,KNVV_LFM1_VTWEG
,KNVV_LFM1_SPART
,KNVV_LFM1_KDGRP_EKGRP
,KNVV_LFM1_VWERK
,KNVV_LFM1_KTGRD
,KNVV_LFM1_WAERS
,KNVV_LFM1_ZTERM
,KNVV_LFM1_INCO1
,KNVV_LFM1_INCO2
--,DeploymentID
--,DeploymentName
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,VKORG_EKORG AS KNVV_LFM1_VKORG_EKORG
,VTWEG       AS KNVV_LFM1_VTWEG
,SPART       AS KNVV_LFM1_SPART
,KDGRP_EKGRP AS KNVV_LFM1_KDGRP_EKGRP
,VWERK       AS KNVV_LFM1_VWERK
,KTGRD       AS KNVV_LFM1_KTGRD
,WAERS       AS KNVV_LFM1_WAERS
,ZTERM       AS KNVV_LFM1_ZTERM
,INCO1       AS KNVV_LFM1_INCO1
,INCO2       AS KNVV_LFM1_INCO2
--,zDeploymentID
--,zDeploymentName
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.PARTNER 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_SalesOrder_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE Procedure [dbo].[webGMR_Selection_SalesOrder_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_SalesOrder'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_SalesOrder FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_SalesOrder
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_SalesOrder
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,VBAK_VBELN
,VBAP_POSNR
,VBAP_MATNR
,VBAP_WERKS
,VBAP_ZMENG
,VBAP_ZIEME
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,VBAK_VBELN
,VBAP_POSNR
,VBAP_MATNR
,VBAP_WERKS
,VBAP_ZMENG
,VBAP_ZIEME
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Status_zLeadSubordinateNotSetUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:         Carole Popp
-- Create date:    20210219
-- Description:    Updates the Status of each record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Selection_Status_zLeadSubordinateNotSetUpd] 
@zCheckWithinGroup nvarchar(100)

AS

  BEGIN

      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

      UPDATE [webGMR_Status_zLeadSubordinateNotSetUpdSel]
      SET    [Status] = [StatusNew]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup
  END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_StorageLocation_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_StorageLocation_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_StorageLocation'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_StorageLocation FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_StorageLocation
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_StorageLocation
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MARD_WERKS
,MARD_LGORT
,MARD_PSTAT
,MARD_LVORM
,MARD_LFGJA
,MARD_LFMON
,MARD_LGPBE
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MARD_WERKS
,MARD_LGORT
,MARD_PSTAT
,MARD_LVORM
,MARD_LFGJA
,MARD_LFMON
,MARD_LGPBE
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_TaxNumbers_BPCO_CUST_SUPPDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE [dbo].[webGMR_Selection_TaxNumbers_BPCO_CUST_SUPPDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Inital insert of BPCO, CUST, SUPP data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  
  /*
  DECLARE @zMatchReviewInputDatabase nvarchar(50)= (SELECT zMatchReviewInputDatabase
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @zMatchReviewInputDatabaseName nvarchar(50) = (SELECT DataSourceName
         FROM   WRKMATCHREVIEW.dbo.webSQLDatabaseList
         WHERE  DataSourceID = '' + @zMatchReviewInputDatabase + '')
  DECLARE @zMatchReviewInputTable nvarchar(50) = (SELECT zMatchReviewInputTable
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

  DECLARE @MatchReviewInput nvarchar(200)		= @zMatchReviewInputDatabaseName + '.dbo.' + @zMatchReviewInputTable
  */

  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputTaxNumbers FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('BPDD', 'BPCO', 'CUST', 'SUPP')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_TaxNumbers
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_TaxNumbers
(
zSource
,zSystem
,zCheckWithinGroup
,Number
,zNumber
,STCEG
,STCD1
,STCD2
,STCD3
,STCD4
,STCD5
)
SELECT 
 ztGMR.zSource
,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,STCEG
,STCD1
,STCD2
,STCD3
,STCD4
,STCD5
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.PARTNER 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_UoM_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_UoM_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_UoM'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_UoM FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_UoM
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_UoM
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MEAN_MEINH
,MARA_BRGEW
,MARA_NTGEW
,MARA_LAENG
,MARA_BREIT
,MARA_HOEHE
,MARM_BRGEW
,MARM_LAENG
,MARM_HOEHE
,MARM_BREIT
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MEAN_MEINH
,MARA_BRGEW
,MARA_NTGEW
,MARA_LAENG
,MARA_BREIT
,MARA_HOEHE
,MARM_BRGEW
,MARM_LAENG
,MARM_HOEHE
,MARM_BREIT
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_Valuation_MATNDelIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_Valuation_MATNDelIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
UoM: Inital insert of MATN data
*/

  BEGIN
    ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)
  --DECLARE @MatchReviewInput nvarchar(50)		= 'MatchReviewInput_MM_Valuation'
  DECLARE @MatchReviewInput nvarchar(100) = (SELECT zMatchReviewInputMM_Valuation FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE  zCheckWithinGroup = @zCheckWithinGroup)
  IF @MatchReviewInput <> '' BEGIN

  IF @zReviewType IN ('MATN')
  BEGIN

  DELETE FROM dbo.ztGMR_Appendix_Valuation
  WHERE zCheckWithinGroup = @zCheckWithinGroup

  DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztGMR_Appendix_Valuation
(
zSource
--,zSystem
,zCheckWithinGroup
,Number
,zNumber
,MBEW_BWKEY
,MBEW_BWTAR
,MBEW_LBKUM
,MBEW_SALK3
,MBEW_VPRSV
,MBEW_VERPR
,MBEW_PEINH
,MBEW_BKLAS
)
SELECT 
 ztGMR.zSource
--,ztGMR.zSystem
,ztGMR.zCheckWithinGroup
,ztGMR.Number
,ztGMR.zNumber
,MBEW_BWKEY
,MBEW_BWTAR
,MBEW_LBKUM
,MBEW_SALK3
,MBEW_VPRSV
,MBEW_VERPR
,MBEW_PEINH
,MBEW_BKLAS
  FROM ztGMR INNER JOIN  '+@MatchReviewInput+'
       ON ztGMR.zSource = '+@MatchReviewInput+'.zSource
       AND ztGMR.Number = '+@MatchReviewInput+'.MATNR 
  WHERE ztGMR.zCheckWithinGroup = '+@zCheckWithinGroup+'
'
 EXECUTE sp_executesql @SQLQuery1
 --print @SQLQuery1
END
END
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_WfStatusCompletedUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_WfStatusCompletedUpd] @zCheckWithinGroup int
AS

BEGIN 

UPDATE xtGMR_Selection
SET WfStatus = 4
WHERE zCheckWithinGroup = @zCheckWithinGroup

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_WfStatusNewUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_WfStatusNewUpd] @zCheckWithinGroup int
AS

BEGIN 

UPDATE xtGMR_Selection
SET WfStatus = 1
WHERE WfStatus = 11 AND zCheckWithinGroup = @zCheckWithinGroup

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_WfStatusRunningUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_WfStatusRunningUpd] @zCheckWithinGroup int
AS

BEGIN 

UPDATE xtGMR_Selection
SET WfStatus = 11
WHERE zCheckWithinGroup = @zCheckWithinGroup

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel01Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel01Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel01Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList 
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel01Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)

	  DECLARE @zHierarchyLevel01Table nvarchar(200) = (SELECT zHierarchyLevel01Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel01Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel01Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel01 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel01 = zHierarchyLevel01New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel01Database+'.dbo.'+@zHierarchyLevel01Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel01Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel01Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel01Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel01Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel02SecurityRoleIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel02SecurityRoleIns] @zCheckWithinGroup as nvarchar(100)
AS

/*
Author:			Carole Popp
Date:			20220222
Description:	Automatic Security Role - Adds the Level02 Security Role
*/
  BEGIN
	  DECLARE @zHierarchyLevel02Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel02Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)

      DECLARE @zHierarchyLevel02Table nvarchar(200) = (SELECT zHierarchyLevel02Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
	
	  --PRINT @zHierarchyLevel02Database
	  --PRINT @zHierarchyLevel02Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel02Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles (zCheckWithinGroup, [SecurityRoleName], [Description], [SecurityDefinitionValue] )
SELECT distinct '+@zCheckWithinGroup+', ''X025_GMR_Level02_'' + CASE WHEN zHierarchyLevel02New like ''%,%'' THEN ''Cluster_'' + zHierarchyLevel02New ELSE zHierarchyLevel02New END AS Name, ''Allowed to see: '' + zHierarchyLevel02New AS Description, zHierarchyLevel02New AS SecurityDefinitionValue
FROM (SELECT DISTINCT zCheckWithinGroup, zHierarchyLevel02New FROM '+@zHierarchyLevel02Database+'.dbo.'+@zHierarchyLevel02Table+' WHERE zCheckWithinGroup = '+@zCheckWithinGroup+') AS a
LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles ON
SecurityRoleName = (''X025_GMR_Level02_'' + CASE WHEN zHierarchyLevel02New like ''%,%'' THEN ''Cluster_'' + zHierarchyLevel02New ELSE zHierarchyLevel02New END)
AND xtGMR_SecurityRoles.zCheckWithinGroup = a.zCheckWithinGroup
WHERE zHierarchyLevel02New IS NOT NULL AND SecurityRoleName IS NULL

'
--print @SQLQuery1
EXECUTE sp_executesql @SQLQuery1

END

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel02Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel02Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel02Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel02Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)

	  DECLARE @zHierarchyLevel02Table nvarchar(200) = (SELECT zHierarchyLevel02Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel02Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel02Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel02 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel02 = zHierarchyLevel02New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel02Database+'.dbo.'+@zHierarchyLevel02Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel02Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel02Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel02Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel02Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel03Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel03Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel03Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel03Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel03Table nvarchar(200) = (SELECT zHierarchyLevel03Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel03Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel03Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel03 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel03 = zHierarchyLevel03New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel03Database+'.dbo.'+@zHierarchyLevel03Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel03Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel03Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel03Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel03Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel04Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel04Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel04Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel04Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel04Table nvarchar(200) = (SELECT zHierarchyLevel04Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel04Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel04Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel04 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel04 = zHierarchyLevel04New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel04Database+'.dbo.'+@zHierarchyLevel04Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel04Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel04Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel04Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel04Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel05Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel05Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel05Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel05Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel05Table nvarchar(200) = (SELECT zHierarchyLevel05Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel05Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel05Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel05 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel05 = zHierarchyLevel05New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel05Database+'.dbo.'+@zHierarchyLevel05Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel05Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel05Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel05Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel05Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel06Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel06Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel06Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel06Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel06Table nvarchar(200) = (SELECT zHierarchyLevel06Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel06Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel06Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel06 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel06 = zHierarchyLevel06New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel06Database+'.dbo.'+@zHierarchyLevel06Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel06Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel06Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel06Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel06Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel07Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel07Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel07Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel07Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel07Table nvarchar(200) = (SELECT zHierarchyLevel07Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel07Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel07Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel07 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel07 = zHierarchyLevel07New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel07Database+'.dbo.'+@zHierarchyLevel07Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel07Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel07Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel07Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel07Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel08Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel08Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel08Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel08Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel08Table nvarchar(200) = (SELECT zHierarchyLevel08Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel08Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel08Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel08 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel08 = zHierarchyLevel08New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel08Database+'.dbo.'+@zHierarchyLevel08Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel08Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel08Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel08Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel08Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel09Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel09Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel09Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel09Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel09Table nvarchar(200) = (SELECT zHierarchyLevel09Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel09Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel09Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel09 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel09 = zHierarchyLevel09New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel09Database+'.dbo.'+@zHierarchyLevel09Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel09Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel09Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel09Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel09Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zHierarchyLevel10Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_Selection_zHierarchyLevel10Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel10Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel10Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel10Table nvarchar(200) = (SELECT zHierarchyLevel10Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel10Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel10Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel10 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel10 = zHierarchyLevel10New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel10Database+'.dbo.'+@zHierarchyLevel10Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel10Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel10Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel10Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel10Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zIDUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[webGMR_Selection_zIDUpd] 
@zCheckWithinGroup nvarchar(100)
AS
/*  Author: Carole Popp
  Date:  20200727
  Description: Updates the zID in ztGMR for all the ones that are not in a group and not identified. 
         All records should then have a zID value filled.
*/

 BEGIN

      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

     UPDATE ztGMR
     SET    zID = zSource + '_' + Number
     WHERE  ISNULL(zMaster, 0) = 0
            AND ISNULL(zSubordinate, 0) = 0
            AND ISNULL(zDuplicate, 0) = 0
            AND ISNULL(zID, '') <> zSource + '_' + Number
            AND ISNULL(zASSOCIATION_GROUP_NUMBER, 0) = 0
			AND zCheckWithinGroup = @zCheckWithinGroup
 END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_zRunProcessUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_zRunProcessUpd]
@zCheckWithinGroup nvarchar(100)
AS 
BEGIN
UPDATE xtGMR_Selection
SET zRunProcess = NULL
WHERE zCheckWithinGroup = @zCheckWithinGroup
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_Delta_AssignNewRecordToExistingAssignedGroupsUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[webGMR_Selection_ztGMR_Delta_AssignNewRecordToExistingAssignedGroupsUpd] 
@zCheckWithinGroup nvarchar(100)
AS
/*
Author: Carole Popp
Date: 20211203
Description:
Updates the zAssigned values for a new record that belongs to a group that was/is already assigned to someone. 
Will update only when that group belongs to only one person. 
In case two groups merge together in a delta and the new record matches with both groups, all the records from the new group are not assigned anymore.*/

BEGIN
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

      DECLARE @SQLUpdateDeltaAssignNewRecord as nvarchar(max)

      SET @SQLUpdateDeltaAssignNewRecord = '

UPDATE a
SET a.zAssignedTo = b.zAssignedTo
, zAssignedToOn = getdate()
--SELECT a.* 
FROM ztGMR_Delta_' + @zCheckWithinGroup + ' a
INNER JOIN 
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zAssignedTo 
FROM ztGMR_Delta_' + @zCheckWithinGroup + ' 
WHERE zAssignedTo IS NOT NULL AND zASSOCIATION_GROUP_NUMBER > 0 
GROUP BY zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zAssignedTo HAVING COUNT(DISTINCT zAssignedTo) = 1) b
ON a.zCheckWithinGroup = b.zCheckWithinGroup
AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER
WHERE ISNULL(a.zAssignedTo, '''') = '''' AND a.zASSOCIATION_GROUP_NUMBER > 0

'

      --print @SQLUpdateDeltaAssignNewRecord
      EXECUTE sp_executesql
        @SQLUpdateDeltaAssignNewRecord
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_Delta_NotRelatedzIDUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_Selection_ztGMR_Delta_NotRelatedzIDUpd]
@zCheckWithinGroup nvarchar(100) 

AS 

/*

Author:			Carole Popp
Date:			20200619
Description:	Resets all the records that have no related BPIdentifierID. (This could be either a Master that is not anymore there or a Subordinate.)
				--Subordinate or Duplicate related to Master
				--Duplicate related to Subordinate
*/

BEGIN

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END

DECLARE @SQLUpdate nvarchar(max)

SET @SQLUpdate =
'
--A Subordinate or a Duplicate have a valid SubordinateTo/DuplicateTo, but an invalid zID
UPDATE a
SET 
  a.zSubordinate = 0
, a.zSubordinateTo = NULL
, a.zLeadSubordinate = 0
, a.zDuplicate = 0
, a.zDuplicateTo = NULL
, a.zID = NULL
, a.zReadyForReview = 0
, a.zReadyForReviewOn = NULL
, a.zConfirmed = 0
, a.zConfirmedBy = NULL
, a.zConfirmedOn = NULL
, a.zRejected = 0
, a.zRejectedBy = NULL
, a.zRejectedOn = NULL
FROM ztGMR_Delta_'+@zCheckWithinGroup+' a
WHERE (a.zSubordinate = 1 OR a.zDuplicate = 1)
AND NOT 
EXISTS
	(
	SELECT zID 
	FROM ztGMR_Delta_'+@zCheckWithinGroup+' b
	WHERE b.zMaster = 1
	AND a.zCheckWithinGroup = b.zCheckWithinGroup
	AND a.zID = b.zID
	)




--A Duplicate that does not have anymore a record which is a Subordinate or a Master
UPDATE a
SET 
  a.zSubordinate = 0
, a.zSubordinateTo = NULL
, a.zLeadSubordinate = 0
, a.zDuplicate = 0
, a.zDuplicateTo = NULL
, a.zID = NULL
, a.zReadyForReview = 0
, a.zReadyForReviewOn = NULL
, a.zConfirmed = 0
, a.zConfirmedBy = NULL
, a.zConfirmedOn = NULL
, a.zRejected = 0
, a.zRejectedBy = NULL
, a.zRejectedOn = NULL
FROM ztGMR_Delta_'+@zCheckWithinGroup+' a
WHERE (a.zDuplicate = 1)
AND NOT 
EXISTS
	(
	SELECT zID
	FROM ztGMR_Delta_'+@zCheckWithinGroup+' b
	WHERE (b.zSubordinate = 1 or b.zMaster = 1)
	AND a.zCheckWithinGroup = b.zCheckWithinGroup
	AND a.zID = b.zID
	AND a.zDuplicateTo = b.zSource + ''_'' + b.Number
	)
	'


--print @SQLUpdate
EXECUTE sp_executesql @SQLUpdate
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_Delta_ReOpenMatchGroupsUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_Selection_ztGMR_Delta_ReOpenMatchGroupsUpd] @zCheckWithinGroup nvarchar(100)
AS
  /*
  
  Author:      Carole Popp
  Date:      20200617
  Description:  Update the table ztGMR_Delta + zCheckWithinGroup NUMBER and re-open Groups that have a new record in it
  Note: 20210813: Inserted HAVING COUNT(*) > 1
  Note: 20220727: second stored procedure, for when a group has an assigned person, the assignment will not be set to NULL
  
  */
  BEGIN
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

      DECLARE @SQLUpdateDeltaOldNewComparison as nvarchar(max)

      SET @SQLUpdateDeltaOldNewComparison = '
UPDATE a
SET zAssignedTo = NULL
, zAssignedToOn = NULL
, zReadyForReview = 0
, zReadyForReviewOn = NULL
, zConfirmed = 0
, zConfirmedOn = NULL
, zConfirmedBy = NULL
, zRejected = 0
, zRejectedOn = NULL
, zRejectedBy = NULL
, zSplit = 0

FROM ztGMR_Delta_' + @zCheckWithinGroup
                                            + ' a
INNER JOIN
(
SELECT zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup
FROM ztGMR_Delta_' + @zCheckWithinGroup + ' 
WHERE 
zAssignedTo IS NULL AND ISNULL(zReadyForReview, 0) = 0 AND ISNULL(zConfirmed, 0) = 0
OR
zAssignedTo IS NULL AND ISNULL(zReadyForReview, 0) = 0 AND ISNULL(zRejected, 0) = 0

GROUP BY zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup
--HAVING COUNT(*) > 1
) b

ON
    a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER
AND a.zCheckWithinGroup = b.zCheckWithinGroup



UPDATE a
SET 
  zReadyForReview = 0
, zReadyForReviewOn = NULL
, zConfirmed = 0
, zConfirmedOn = NULL
, zConfirmedBy = NULL
, zRejected = 0
, zRejectedOn = NULL
, zRejectedBy = NULL
, zSplit = 0

FROM ztGMR_Delta_' + @zCheckWithinGroup
                                            + ' a
INNER JOIN
(
SELECT zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup
FROM ztGMR_Delta_' + @zCheckWithinGroup + ' 
WHERE 
ISNULL(zReadyForReview, 0) = 0 AND ISNULL(zConfirmed, 0) = 0
OR
ISNULL(zReadyForReview, 0) = 0 AND ISNULL(zRejected, 0) = 0

GROUP BY zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup
--HAVING COUNT(*) > 1
) b

ON
    a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER
AND a.zCheckWithinGroup = b.zCheckWithinGroup



'

      --print @SQLUpdateDeltaOldNewComparison
      EXECUTE sp_executesql
        @SQLUpdateDeltaOldNewComparison


  END 


GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_DownloadPage_BPCO_CUST_SUPPIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   PROCEDURE [dbo].[webGMR_Selection_ztGMR_DownloadPage_BPCO_CUST_SUPPIns]
@zCheckWithinGroup as nvarchar(100)

AS

/*

Author:			Carole Popp
Date:			20210428
Description:	
1. Delete and Insert into ztGMR_DownloadPage

exec webMR_Selection_ztGMR_DownloadPage_BPCO_CUST_SUPPIns 1


*/

---------------------------------------------------------------------------------------------------------------------------------------------

  BEGIN
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

  DECLARE @zReviewType nvarchar(50)				= (SELECT zReviewType FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup)

  --IF @zReviewType IN ('BPCO', 'CUST', 'SUPP')
  IF @zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP')
  BEGIN

DECLARE 
  @SQLQueryBackup as nvarchar(200)
, @SQLQueryDelete as nvarchar(200)
, @SQLQueryInsert1 as nvarchar(MAX)
, @SQLQueryInsert2 as nvarchar(MAX)
, @SQLQueryInsert3 as nvarchar(MAX)
, @SQLQueryInsert4 as nvarchar(MAX)
, @SQLQueryInsert5 as nvarchar(MAX)


	
/*Delete if zCheckWithinGroup exists already in the ztGMR table*/
DELETE FROM ztGMR_DownloadPage 
WHERE zCheckWithinGroup = @zCheckWithinGroup


/*Insert into ztGMR_DownloadPage*/

SET @SQLQueryInsert1 = 
'INSERT INTO WRKMATCHREVIEW.dbo.ztGMR_DownloadPage
([zSource]
,[zSystem]
,[zType]
,[zCheckWithinGroup]
,[Number]
,[zNumber]
,[zMaster]
,[zSubordinate]
,[zLeadSubordinate]
,[zDuplicate]
,[zSubordinateTo]
,[zDuplicateTo]
,[zID]
,[zAttribute01]
,[zAttribute02]
,[zAttribute03]
,[zAttribute04]
,[zAttribute05]
,[zAttribute06]
,[zAttribute07]
,[zAttribute08]
,[zAttribute09]
,[zAttribute10]
,[zAttribute11]
,[zAttribute12]
,[zAttribute13]
,[zAttribute14]
,[zAttribute15]
,[zAttribute16]
,[zAttribute17]
,[zAttribute18]
,[zAttribute19]
,[zAttribute20]
,[zAttribute21]
,[zAttribute22]
,[zAttribute23]
,[zAttribute24]
,[zAttribute25]
,[zAttribute26]
,[zAttribute27]
,[zAttribute28]
,[zAttribute29]
,[zAttribute30]
,[zASSOCIATION_GROUP_NUMBER]
,[GROUP_NUMBER01]
,[GROUP_SCORE01]
,[GROUP_NUMBER02]
,[GROUP_SCORE02]
,[GROUP_NUMBER03]
,[GROUP_SCORE03]
,[GROUP_NUMBER04]
,[GROUP_SCORE04]
,[GROUP_NUMBER05]
,[GROUP_SCORE05]
,[GROUP_NUMBER06]
,[GROUP_SCORE06]
,[GROUP_NUMBER07]
,[GROUP_SCORE07]
,[GROUP_NUMBER08]
,[GROUP_SCORE08]
,[GROUP_NUMBER09]
,[GROUP_SCORE09]
,[GROUP_NUMBER10]
,[GROUP_SCORE10]
,[GROUP_NUMBER11]
,[GROUP_SCORE11]
,[GROUP_NUMBER12]
,[GROUP_SCORE12]
,[GROUP_NUMBER13]
,[GROUP_SCORE13]
,[GROUP_NUMBER14]
,[GROUP_SCORE14]
,[GROUP_NUMBER15]
,[GROUP_SCORE15]
,[GROUP_NUMBER16]
,[GROUP_SCORE16]
,[GROUP_NUMBER17]
,[GROUP_SCORE17]
,[GROUP_NUMBER18]
,[GROUP_SCORE18]
,[GROUP_NUMBER19]
,[GROUP_SCORE19]
,[GROUP_NUMBER20]
,[GROUP_SCORE20]
,[zAssignedTo]
,[zAssignedToOn]
,[zReadyForReview]
,[zReadyForReviewOn]
,[zConfirmed]
,[zConfirmedOn]
,[zConfirmedBy]
,[zRejected]
,[zRejectedOn]
,[zRejectedBy]
,[zSplit]
,[Status]
,[AddedBy]
,[AddedOn]
,[AddedVia]
,[ChangedBy]
,[ChangedOn]
,[ChangedVia]
,[boaStatus]

'
SET @SQLQueryInsert2 = 

'
,[STCEG]
,[STCD1]
,[STCD2]
,[STCD3]
,[STCD4]
,[STCD5]
,[KNB1_LFB1_BUKRS1]
,[KNB1_LFB1_ZUAWA1]
,[KNB1_LFB1_AKONT1]
,[KNB1_LFB1_ALTKN1]
,[KNB1_LFB1_ZTERM1]
,[KNB1_LFB1_BEGRU1]
,[KNB1_LFB1_BUKRS2]
,[KNB1_LFB1_ZUAWA2]
,[KNB1_LFB1_AKONT2]
,[KNB1_LFB1_ALTKN2]
,[KNB1_LFB1_ZTERM2]
,[KNB1_LFB1_BEGRU2]
,[KNB1_LFB1_BUKRS3]
,[KNB1_LFB1_ZUAWA3]
,[KNB1_LFB1_AKONT3]
,[KNB1_LFB1_ALTKN3]
,[KNB1_LFB1_ZTERM3]
,[KNB1_LFB1_BEGRU3]
,[KNVV_LFM1_VKORG_EKORG1]
,[KNVV_LFM1_VTWEG1]
,[KNVV_LFM1_SPART1]
,[KNVV_LFM1_KDGRP_EKGRP1]
,[KNVV_LFM1_VWERK1]
,[KNVV_LFM1_KTGRD1]
,[KNVV_LFM1_WAERS1]
,[KNVV_LFM1_ZTERM1]
,[KNVV_LFM1_INCO11]
,[KNVV_LFM1_INCO21]
,[KNVV_LFM1_VKORG_EKORG2]
,[KNVV_LFM1_VTWEG2]
,[KNVV_LFM1_SPART2]
,[KNVV_LFM1_KDGRP_EKGRP2]
,[KNVV_LFM1_VWERK2]
,[KNVV_LFM1_KTGRD2]
,[KNVV_LFM1_WAERS2]
,[KNVV_LFM1_ZTERM2]
,[KNVV_LFM1_INCO12]
,[KNVV_LFM1_INCO22]
,[KNVV_LFM1_VKORG_EKORG3]
,[KNVV_LFM1_VTWEG3]
,[KNVV_LFM1_SPART3]
,[KNVV_LFM1_KDGRP_EKGRP3]
,[KNVV_LFM1_VWERK3]
,[KNVV_LFM1_KTGRD3]
,[KNVV_LFM1_WAERS3]
,[KNVV_LFM1_ZTERM3]
,[KNVV_LFM1_INCO13]
,[KNVV_LFM1_INCO23]
,[KNBK_LFBK_TIBAN_BANKS1]
,[KNBK_LFBK_TIBAN_BANKL1]
,[KNBK_LFBK_TIBAN_BANKN1]
,[KNBK_LFBK_TIBAN_IBAN1]
,[KNBK_LFBK_TIBAN_BKONT1]
,[KNBK_LFBK_TIBAN_BANKS2]
,[KNBK_LFBK_TIBAN_BANKL2]
,[KNBK_LFBK_TIBAN_BANKN2]
,[KNBK_LFBK_TIBAN_IBAN2]
,[KNBK_LFBK_TIBAN_BKONT2]
,[KNBK_LFBK_TIBAN_BANKS3]
,[KNBK_LFBK_TIBAN_BANKL3]
,[KNBK_LFBK_TIBAN_BANKN3]
,[KNBK_LFBK_TIBAN_IBAN3]
,[KNBK_LFBK_TIBAN_BKONT3])
'
SET @SQLQueryInsert3 = 

'
SELECT 
[zSource]
,[zSystem]
,[zType]
,[zCheckWithinGroup]
,[Number]
,[zNumber]
,[zMaster]
,[zSubordinate]
,[zLeadSubordinate]
,[zDuplicate]
,[zSubordinateTo]
,[zDuplicateTo]
,[zID]
,[zAttribute01]
,[zAttribute02]
,[zAttribute03]
,[zAttribute04]
,[zAttribute05]
,[zAttribute06]
,[zAttribute07]
,[zAttribute08]
,[zAttribute09]
,[zAttribute10]
,[zAttribute11]
,[zAttribute12]
,[zAttribute13]
,[zAttribute14]
,[zAttribute15]
,[zAttribute16]
,[zAttribute17]
,[zAttribute18]
,[zAttribute19]
,[zAttribute20]
,[zAttribute21]
,[zAttribute22]
,[zAttribute23]
,[zAttribute24]
,[zAttribute25]
,[zAttribute26]
,[zAttribute27]
,[zAttribute28]
,[zAttribute29]
,[zAttribute30]
,[zASSOCIATION_GROUP_NUMBER]
,[GROUP_NUMBER01]
,[GROUP_SCORE01]
,[GROUP_NUMBER02]
,[GROUP_SCORE02]
,[GROUP_NUMBER03]
,[GROUP_SCORE03]
,[GROUP_NUMBER04]
,[GROUP_SCORE04]
,[GROUP_NUMBER05]
,[GROUP_SCORE05]
,[GROUP_NUMBER06]
,[GROUP_SCORE06]
,[GROUP_NUMBER07]
,[GROUP_SCORE07]
,[GROUP_NUMBER08]
,[GROUP_SCORE08]
,[GROUP_NUMBER09]
,[GROUP_SCORE09]
,[GROUP_NUMBER10]
,[GROUP_SCORE10]
,[GROUP_NUMBER11]
,[GROUP_SCORE11]
,[GROUP_NUMBER12]
,[GROUP_SCORE12]
,[GROUP_NUMBER13]
,[GROUP_SCORE13]
,[GROUP_NUMBER14]
,[GROUP_SCORE14]
,[GROUP_NUMBER15]
,[GROUP_SCORE15]
,[GROUP_NUMBER16]
,[GROUP_SCORE16]
,[GROUP_NUMBER17]
,[GROUP_SCORE17]
,[GROUP_NUMBER18]
,[GROUP_SCORE18]
,[GROUP_NUMBER19]
,[GROUP_SCORE19]
,[GROUP_NUMBER20]
,[GROUP_SCORE20]
,[zAssignedTo]
,[zAssignedToOn]
,[zReadyForReview]
,[zReadyForReviewOn]
,[zConfirmed]
,[zConfirmedOn]
,[zConfirmedBy]
,[zRejected]
,[zRejectedOn]
,[zRejectedBy]
,[zSplit]
,[Status]
,[AddedBy]
,[AddedOn]
,[AddedVia]
,[ChangedBy]
,[ChangedOn]
,[ChangedVia]
,[boaStatus]
'
SET @SQLQueryInsert4 = 

'
,[STCEG]
,[STCD1]
,[STCD2]
,[STCD3]
,[STCD4]
,[STCD5]
,[KNB1_LFB1_BUKRS1]
,[KNB1_LFB1_ZUAWA1]
,[KNB1_LFB1_AKONT1]
,[KNB1_LFB1_ALTKN1]
,[KNB1_LFB1_ZTERM1]
,[KNB1_LFB1_BEGRU1]
,[KNB1_LFB1_BUKRS2]
,[KNB1_LFB1_ZUAWA2]
,[KNB1_LFB1_AKONT2]
,[KNB1_LFB1_ALTKN2]
,[KNB1_LFB1_ZTERM2]
,[KNB1_LFB1_BEGRU2]
,[KNB1_LFB1_BUKRS3]
,[KNB1_LFB1_ZUAWA3]
,[KNB1_LFB1_AKONT3]
,[KNB1_LFB1_ALTKN3]
,[KNB1_LFB1_ZTERM3]
,[KNB1_LFB1_BEGRU3]
,[KNVV_LFM1_VKORG_EKORG1]
,[KNVV_LFM1_VTWEG1]
,[KNVV_LFM1_SPART1]
,[KNVV_LFM1_KDGRP_EKGRP1]
,[KNVV_LFM1_VWERK1]
,[KNVV_LFM1_KTGRD1]
,[KNVV_LFM1_WAERS1]
,[KNVV_LFM1_ZTERM1]
,[KNVV_LFM1_INCO11]
,[KNVV_LFM1_INCO21]
,[KNVV_LFM1_VKORG_EKORG2]
,[KNVV_LFM1_VTWEG2]
,[KNVV_LFM1_SPART2]
,[KNVV_LFM1_KDGRP_EKGRP2]
,[KNVV_LFM1_VWERK2]
,[KNVV_LFM1_KTGRD2]
,[KNVV_LFM1_WAERS2]
,[KNVV_LFM1_ZTERM2]
,[KNVV_LFM1_INCO12]
,[KNVV_LFM1_INCO22]
,[KNVV_LFM1_VKORG_EKORG3]
,[KNVV_LFM1_VTWEG3]
,[KNVV_LFM1_SPART3]
,[KNVV_LFM1_KDGRP_EKGRP3]
,[KNVV_LFM1_VWERK3]
,[KNVV_LFM1_KTGRD3]
,[KNVV_LFM1_WAERS3]
,[KNVV_LFM1_ZTERM3]
,[KNVV_LFM1_INCO13]
,[KNVV_LFM1_INCO23]
,[KNBK_LFBK_TIBAN_BANKS1]
,[KNBK_LFBK_TIBAN_BANKL1]
,[KNBK_LFBK_TIBAN_BANKN1]
,[KNBK_LFBK_TIBAN_IBAN1]
,[KNBK_LFBK_TIBAN_BKONT1]
,[KNBK_LFBK_TIBAN_BANKS2]
,[KNBK_LFBK_TIBAN_BANKL2]
,[KNBK_LFBK_TIBAN_BANKN2]
,[KNBK_LFBK_TIBAN_IBAN2]
,[KNBK_LFBK_TIBAN_BKONT2]
,[KNBK_LFBK_TIBAN_BANKS3]
,[KNBK_LFBK_TIBAN_BANKL3]
,[KNBK_LFBK_TIBAN_BANKN3]
,[KNBK_LFBK_TIBAN_IBAN3]
,[KNBK_LFBK_TIBAN_BKONT3]

FROM WRKMATCHREVIEW.[dbo].[webGMR_DownloadPageInsSel]

WHERE zCheckWithinGroup = '+@zCheckWithinGroup+'
'

SET @SQLQueryInsert5 = @SQLQueryInsert1 + @SQLQueryInsert2 + @SQLQueryInsert3 + @SQLQueryInsert4

--PRINT @SQLQueryInsert1
--PRINT @SQLQueryInsert2
--PRINT @SQLQueryInsert3
--PRINT @SQLQueryInsert4
EXECUTE sp_executesql @SQLQueryInsert5

END
END



GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_NullTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create PROCEDURE [dbo].[webGMR_Selection_ztGMR_NullTo0Upd]
@zCheckWithinGroup int
AS
BEGIN

      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END


UPDATE ztGMR
SET zMaster = 0
WHERE zMaster IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zSubordinate = 0
WHERE zSubordinate IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zLeadSubordinate = 0
WHERE zLeadSubordinate IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zDuplicate = 0
WHERE zDuplicate IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zReadyForReview = 0
WHERE zReadyForReview IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zConfirmed = 0
WHERE zConfirmed IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zRejected = 0
WHERE zRejected IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zSplit = 0
WHERE zSplit IS NULL AND zCheckWithinGroup = @zCheckWithinGroup

UPDATE ztGMR
SET zDoubleCheck = 0
WHERE zDoubleCheck IS NULL AND zCheckWithinGroup = @zCheckWithinGroup
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_ztGMR_DeltaIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_ztGMR_ztGMR_DeltaIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Insert of the Delta data into ztGMR.
*/

  BEGIN

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END



DELETE FROM ztGMR WHERE zCheckWithinGroup = @zCheckWithinGroup

DECLARE @SQLQuery as nvarchar(MAX) = '
INSERT INTO dbo.ztGMR
(
zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zCheckWithinGroup
,zMaster
,zSubordinate
,zDuplicate
,zSubordinateTo
,zDuplicateTo
,zLeadSubordinate
,zID
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,GROUP_NUMBER01
,GROUP_SCORE01
,GROUP_NUMBER02
,GROUP_SCORE02
,GROUP_NUMBER03
,GROUP_SCORE03
,GROUP_NUMBER04
,GROUP_SCORE04
,GROUP_NUMBER05
,GROUP_SCORE05
,GROUP_NUMBER06
,GROUP_SCORE06
,GROUP_NUMBER07
,GROUP_SCORE07
,GROUP_NUMBER08
,GROUP_SCORE08
,GROUP_NUMBER09
,GROUP_SCORE09
,GROUP_NUMBER10
,GROUP_SCORE10
,GROUP_NUMBER11
,GROUP_SCORE11
,GROUP_NUMBER12
,GROUP_SCORE12
,GROUP_NUMBER13
,GROUP_SCORE13
,GROUP_NUMBER14
,GROUP_SCORE14
,GROUP_NUMBER15
,GROUP_SCORE15
,GROUP_NUMBER16
,GROUP_SCORE16
,GROUP_NUMBER17
,GROUP_SCORE17
,GROUP_NUMBER18
,GROUP_SCORE18
,GROUP_NUMBER19
,GROUP_SCORE19
,GROUP_NUMBER20
,GROUP_SCORE20
,zAssignedTo
,zAssignedToOn
,zReadyForReview
,zReadyForReviewOn
,zConfirmed
,zConfirmedOn
,zConfirmedBy
,zRejected
,zRejectedOn
,zRejectedBy
,zSplit
,zDoubleCheck
,AddedBy
,AddedOn
,AddedVia
,ChangedBy
,ChangedOn
,ChangedVia
,Status
,boaStatus
)
'
DECLARE @SQLQuery2 as nvarchar(MAX) = '

SELECT 
zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zCheckWithinGroup
,zMaster
,zSubordinate
,zDuplicate
,zSubordinateTo
,zDuplicateTo
,zLeadSubordinate
,zID
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
--,ASSOCIATION_GROUP_SCORE
,GROUP_NUMBER01
,GROUP_SCORE01
,GROUP_NUMBER02
,GROUP_SCORE02
,GROUP_NUMBER03
,GROUP_SCORE03
,GROUP_NUMBER04
,GROUP_SCORE04
,GROUP_NUMBER05
,GROUP_SCORE05
,GROUP_NUMBER06
,GROUP_SCORE06
,GROUP_NUMBER07
,GROUP_SCORE07
,GROUP_NUMBER08
,GROUP_SCORE08
,GROUP_NUMBER09
,GROUP_SCORE09
,GROUP_NUMBER10
,GROUP_SCORE10
,GROUP_NUMBER11
,GROUP_SCORE11
,GROUP_NUMBER12
,GROUP_SCORE12
,GROUP_NUMBER13
,GROUP_SCORE13
,GROUP_NUMBER14
,GROUP_SCORE14
,GROUP_NUMBER15
,GROUP_SCORE15
,GROUP_NUMBER16
,GROUP_SCORE16
,GROUP_NUMBER17
,GROUP_SCORE17
,GROUP_NUMBER18
,GROUP_SCORE18
,GROUP_NUMBER19
,GROUP_SCORE19
,GROUP_NUMBER20
,GROUP_SCORE20
,zAssignedTo
,zAssignedToOn
,zReadyForReview
,zReadyForReviewOn
,zConfirmed
,zConfirmedOn
,zConfirmedBy
,zRejected
,zRejectedOn
,zRejectedBy
,zSplit
,zDoubleCheck
,''Transform''  AS AddedBy
,Getdate()      AS AddedOn
,''webGMR_Selection_ztGMR_ztGMR_DeltaIns'' AS AddedVia
,ChangedBy
,ChangedOn
,ChangedVia
,Status
,boaStatus
  FROM ztGMR_Delta_'+@zCheckWithinGroup+' 
  WHERE zCheckWithinGroup = '+@zCheckWithinGroup+'
  '

DECLARE @SQLQuery3 nvarchar(max) = @SQLQuery + @SQLQuery2 

EXEC sp_executesql @SQLQuery3


END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMR_ztMatchResultIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE Procedure [dbo].[webGMR_Selection_ztGMR_ztMatchResultIns]
@zCheckWithinGroup nvarchar(100)
AS

/*

Author:    Carole Popp
Date:      20210628
Description: Insert of the Match Result data into ztGMR.
*/

  BEGIN

----------
--overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
----------
DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)
DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
   FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
   WHERE  zRunProcess = 'Delta'
          AND zCheckWithinGroup = @zCheckWithinGroup)

IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
      SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
ELSE IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
      SET @zCheckWithinGroup = @zCheckWithinGroup
  END



DELETE FROM ztGMR WHERE zCheckWithinGroup = @zCheckWithinGroup


INSERT INTO dbo.ztGMR
(
zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zCheckWithinGroup
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,GROUP_NUMBER01
,GROUP_SCORE01
,GROUP_NUMBER02
,GROUP_SCORE02
,GROUP_NUMBER03
,GROUP_SCORE03
,GROUP_NUMBER04
,GROUP_SCORE04
,GROUP_NUMBER05
,GROUP_SCORE05
,GROUP_NUMBER06
,GROUP_SCORE06
,GROUP_NUMBER07
,GROUP_SCORE07
,GROUP_NUMBER08
,GROUP_SCORE08
,GROUP_NUMBER09
,GROUP_SCORE09
,GROUP_NUMBER10
,GROUP_SCORE10
,GROUP_NUMBER11
,GROUP_SCORE11
,GROUP_NUMBER12
,GROUP_SCORE12
,GROUP_NUMBER13
,GROUP_SCORE13
,GROUP_NUMBER14
,GROUP_SCORE14
,GROUP_NUMBER15
,GROUP_SCORE15
,GROUP_NUMBER16
,GROUP_SCORE16
,GROUP_NUMBER17
,GROUP_SCORE17
,GROUP_NUMBER18
,GROUP_SCORE18
,GROUP_NUMBER19
,GROUP_SCORE19
,GROUP_NUMBER20
,GROUP_SCORE20
,AddedBy
,AddedOn
,AddedVia
)
SELECT 
zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zCheckWithinGroup
,FlagAttribute01
,Attribute01
,zAttribute01
,FlagAttribute02
,Attribute02
,zAttribute02
,FlagAttribute03
,Attribute03
,zAttribute03
,FlagAttribute04
,Attribute04
,zAttribute04
,FlagAttribute05
,Attribute05
,zAttribute05
,FlagAttribute06
,Attribute06
,zAttribute06
,FlagAttribute07
,Attribute07
,zAttribute07
,FlagAttribute08
,Attribute08
,zAttribute08
,FlagAttribute09
,Attribute09
,zAttribute09
,FlagAttribute10
,Attribute10
,zAttribute10
,FlagAttribute11
,Attribute11
,zAttribute11
,FlagAttribute12
,Attribute12
,zAttribute12
,FlagAttribute13
,Attribute13
,zAttribute13
,FlagAttribute14
,Attribute14
,zAttribute14
,FlagAttribute15
,Attribute15
,zAttribute15
,FlagAttribute16
,Attribute16
,zAttribute16
,FlagAttribute17
,Attribute17
,zAttribute17
,FlagAttribute18
,Attribute18
,zAttribute18
,FlagAttribute19
,Attribute19
,zAttribute19
,FlagAttribute20
,Attribute20
,zAttribute20
,FlagAttribute21
,Attribute21
,zAttribute21
,FlagAttribute22
,Attribute22
,zAttribute22
,FlagAttribute23
,Attribute23
,zAttribute23
,FlagAttribute24
,Attribute24
,zAttribute24
,FlagAttribute25
,Attribute25
,zAttribute25
,FlagAttribute26
,Attribute26
,zAttribute26
,FlagAttribute27
,Attribute27
,zAttribute27
,FlagAttribute28
,Attribute28
,zAttribute28
,FlagAttribute29
,Attribute29
,zAttribute29
,FlagAttribute30
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
--,ASSOCIATION_GROUP_SCORE
,GROUP_NUMBER01
,GROUP_SCORE01
,GROUP_NUMBER02
,GROUP_SCORE02
,GROUP_NUMBER03
,GROUP_SCORE03
,GROUP_NUMBER04
,GROUP_SCORE04
,GROUP_NUMBER05
,GROUP_SCORE05
,GROUP_NUMBER06
,GROUP_SCORE06
,GROUP_NUMBER07
,GROUP_SCORE07
,GROUP_NUMBER08
,GROUP_SCORE08
,GROUP_NUMBER09
,GROUP_SCORE09
,GROUP_NUMBER10
,GROUP_SCORE10
,GROUP_NUMBER11
,GROUP_SCORE11
,GROUP_NUMBER12
,GROUP_SCORE12
,GROUP_NUMBER13
,GROUP_SCORE13
,GROUP_NUMBER14
,GROUP_SCORE14
,GROUP_NUMBER15
,GROUP_SCORE15
,GROUP_NUMBER16
,GROUP_SCORE16
,GROUP_NUMBER17
,GROUP_SCORE17
,GROUP_NUMBER18
,GROUP_SCORE18
,GROUP_NUMBER19
,GROUP_SCORE19
,GROUP_NUMBER20
,GROUP_SCORE20
,AddedBy
,AddedOn
,AddedVia
  FROM ztMatchResult 
  WHERE zCheckWithinGroup = @zCheckWithinGroup

END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMRDel]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[webGMR_Selection_ztGMRDel]
@zCheckWithinGroup nvarchar(100)
AS
/*

Author:      Carole Popp
Date:		 20210628
Description: Deletes the zCheckWithinGroup entries from the Match Review tables if the zCheckWithinGroup will be overwritten @NewzCheckWithinGroupNeeded = 0 
Modified:	 20231110 - The comments table should not be deleted when running a delta. 
Added:		 20260518 - deleting as well the ztGMR_SingleRecords table

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
  DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0) FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zRunProcess = 'Delta' AND zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0) FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zRunProcess = 'Delta' AND zCheckWithinGroup = @zCheckWithinGroup)


  IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
  SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
  ELSE
  IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
  SET @zCheckWithinGroup = @zCheckWithinGroup
  END
  
      ----------------
      --Header table
      ----------------
      DELETE FROM ztGMR
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

	  DELETE FROM ztGMR_SingleRecords
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      -----------------
      --Appendix tables
      -----------------

	  -- BPCO, BPDD, SUPP, CUST

      DELETE FROM [dbo].[ztGMR_Appendix_BankDetails]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      DELETE FROM [dbo].[ztGMR_Appendix_CompanyCode]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      DELETE FROM [dbo].[ztGMR_Appendix_PurchNSalesOrg]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      DELETE FROM [dbo].[ztGMR_Appendix_TaxNumbers]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

	  -- MATN

      DELETE FROM [dbo].[ztGMR_Appendix_Description]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      DELETE FROM [dbo].[ztGMR_Appendix_EAN]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

      DELETE FROM [dbo].[ztGMR_Appendix_UoM]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

	  -----------------
      --Further tables
      -----------------

      DECLARE @zRunProcess nvarchar(50) = (SELECT zRunProcess FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zCheckWithinGroup = @zCheckWithinGroup) 

	  DELETE FROM [dbo].[ztGMR_Comments]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup 
	  AND @zRunProcess = 'Initial'

	  DELETE FROM [dbo].[ztGMR_DownloadPage]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztGMRSingleRecords_Ins]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_Selection_ztGMRSingleRecords_Ins]
@zCheckWithinGroup nvarchar(100)
AS
/*
 
Author:    Alejandro Belloti
Date:     20250220
Description:  Remove data from ztGMR and inserts it into ztGMR_SingleRecords for the corresponding batch group
*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
  DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0) FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zRunProcess = 'Delta' AND zCheckWithinGroup = @zCheckWithinGroup)
  DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0) FROM WRKMATCHREVIEW.dbo.xtGMR_Selection WHERE zRunProcess = 'Delta' AND zCheckWithinGroup = @zCheckWithinGroup)
 
 
  IF @NewzCheckWithinGroupNeeded = 1
  BEGIN
  SET @zCheckWithinGroup = @zNewzCheckWithinGroup
  END
  ELSE
  IF @NewzCheckWithinGroupNeeded = 0
  BEGIN
  SET @zCheckWithinGroup = @zCheckWithinGroup
  END
      ----------------
      --Header table
      ----------------
     INSERT INTO ztGMR_SingleRecords
		SELECT * FROM ztGMR
	WHERE  zCheckWithinGroup = @zCheckWithinGroup AND ASSOCIATION_GROUP_NUMBER IS NULL

		DELETE FROM ztGMR
      WHERE  zCheckWithinGroup = @zCheckWithinGroup AND ASSOCIATION_GROUP_NUMBER IS NULL
 
     END
	 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Selection_ztMatchResultIns]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE Procedure [dbo].[webGMR_Selection_ztMatchResultIns] @zCheckWithinGroup nvarchar(100)
AS
  /*
  
  Author:    Carole Popp
  Date:      20210628
  Description: Insert of match output and match review input into ztMatchResult. The sources and the keyfield = inputnumber.
  */
  BEGIN
      DECLARE @zReviewType nvarchar(50) = (SELECT zReviewType
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zMatchResultDatabase nvarchar(50) = (SELECT DataSourceName
         FROM   WRKMATCHREVIEW.dbo.webSQLDatabaseList
                INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection
                        ON zMatchResultDatabase = DataSourceID
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zMatchResultTable nvarchar(50) = (SELECT zMatchResultTable
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zMatchReviewInputDatabase nvarchar(50)= (SELECT zMatchReviewInputDatabase
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zMatchReviewInputDatabaseName nvarchar(50) = (SELECT DataSourceName
         FROM   WRKMATCHREVIEW.dbo.webSQLDatabaseList
         WHERE  DataSourceID = '' + @zMatchReviewInputDatabase + '')
      DECLARE @zMatchReviewInputTable nvarchar(50) = (SELECT zMatchReviewInputTable
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_01 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER01, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_01 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE01, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_02 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER02, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_02 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE02, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_03 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER03, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_03 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE03, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_04 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER04, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_04 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE04, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_05 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER05, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_05 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE05, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_06 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER06, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_06 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE06, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_07 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER07, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_07 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE07, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_08 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER08, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_08 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE08, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_09 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER09, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_09 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE09, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_10 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER10, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_10 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE10, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_11 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER11, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_11 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE11, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_12 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER12, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_12 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE12, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_13 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER13, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_13 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE13, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_14 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER14, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_14 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE14, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_15 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER15, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_15 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE15, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_16 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER16, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_16 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE16, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_17 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER17, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_17 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE17, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_18 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER18, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_18 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE18, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_19 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER19, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_19 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE19, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_NUMBER_20 nvarchar(100) = (SELECT ISNULL(GROUP_NUMBER20, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @GROUP_SCORE_20 nvarchar(100) = (SELECT ISNULL(GROUP_SCORE20, '''''')
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputNumber nvarchar(100) = (SELECT zInputNumber
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputzNumber nvarchar(100) = (SELECT zInputzNumber
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute01 nvarchar(100) = (SELECT zInputAttribute01
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute02 nvarchar(100) = (SELECT zInputAttribute02
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute03 nvarchar(100) = (SELECT zInputAttribute03
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute04 nvarchar(100) = (SELECT zInputAttribute04
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute05 nvarchar(100) = (SELECT zInputAttribute05
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute06 nvarchar(100) = (SELECT zInputAttribute06
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute07 nvarchar(100) = (SELECT zInputAttribute07
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute08 nvarchar(100) = (SELECT zInputAttribute08
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute09 nvarchar(100) = (SELECT zInputAttribute09
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute10 nvarchar(100) = (SELECT zInputAttribute10
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute11 nvarchar(100) = (SELECT zInputAttribute11
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute12 nvarchar(100) = (SELECT zInputAttribute12
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute13 nvarchar(100) = (SELECT zInputAttribute13
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute14 nvarchar(100) = (SELECT zInputAttribute14
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute15 nvarchar(100) = (SELECT zInputAttribute15
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute16 nvarchar(100) = (SELECT zInputAttribute16
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute17 nvarchar(100) = (SELECT zInputAttribute17
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute18 nvarchar(100) = (SELECT zInputAttribute18
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute19 nvarchar(100) = (SELECT zInputAttribute19
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute20 nvarchar(100) = (SELECT zInputAttribute20
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute21 nvarchar(100) = (SELECT zInputAttribute21
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute22 nvarchar(100) = (SELECT zInputAttribute22
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute23 nvarchar(100) = (SELECT zInputAttribute23
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute24 nvarchar(100) = (SELECT zInputAttribute24
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute25 nvarchar(100) = (SELECT zInputAttribute25
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute26 nvarchar(100) = (SELECT zInputAttribute26
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute27 nvarchar(100) = (SELECT zInputAttribute27
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute28 nvarchar(100) = (SELECT zInputAttribute28
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute29 nvarchar(100) = (SELECT zInputAttribute29
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zInputAttribute30 nvarchar(100) = (SELECT zInputAttribute30
         FROM   xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputNumber nvarchar(80) = (SELECT CASE
                  WHEN z.zInputNumber NOT IN (SELECT ColumnName
                                              FROM   webSQLColumnList
                                              WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                     AND TableName = @zMatchReviewInputTable
                                                     AND ColumnName = @zInputNumber) THEN ISNULL(zInputNumber, '''''')
                  ELSE @zMatchReviewInputTable + '.' + @zInputNumber
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputzNumber nvarchar(80) = (SELECT CASE
                  WHEN z.zInputzNumber NOT IN (SELECT ColumnName
                                               FROM   webSQLColumnList
                                               WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                      AND TableName = @zMatchReviewInputTable
                                                      AND ColumnName = @zInputzNumber) THEN ISNULL(zInputzNumber, '''''')
                  ELSE @zMatchReviewInputTable + '.' + @zInputzNumber
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute01 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute01 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute01) THEN ISNULL(zInputAttribute01, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute01
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute02 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute02 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute02) THEN ISNULL(zInputAttribute02, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute02
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute03 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute03 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute03) THEN ISNULL(zInputAttribute03, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute03
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute04 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute04 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute04) THEN ISNULL(zInputAttribute04, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute04
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute05 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute05 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute05) THEN ISNULL(zInputAttribute05, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute05
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute06 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute06 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute06) THEN ISNULL(zInputAttribute06, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute06
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute07 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute07 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute07) THEN ISNULL(zInputAttribute07, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute07
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute08 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute08 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute08) THEN ISNULL(zInputAttribute08, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute08
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute09 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute09 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute09) THEN ISNULL(zInputAttribute09, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute09
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute10 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute10 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute10) THEN ISNULL(zInputAttribute10, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute10
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute11 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute11 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute11) THEN ISNULL(zInputAttribute11, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute11
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute12 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute12 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute12) THEN ISNULL(zInputAttribute12, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute12
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute13 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute13 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute13) THEN ISNULL(zInputAttribute13, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute13
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute14 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute14 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute14) THEN ISNULL(zInputAttribute14, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute14
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute15 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute15 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute15) THEN ISNULL(zInputAttribute15, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute15
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute16 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute16 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute16) THEN ISNULL(zInputAttribute16, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute16
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute17 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute17 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute17) THEN ISNULL(zInputAttribute17, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute17
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute18 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute18 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute18) THEN ISNULL(zInputAttribute18, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute18
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute19 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute19 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute19) THEN ISNULL(zInputAttribute19, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute19
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute20 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute20 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute20) THEN ISNULL(zInputAttribute20, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute20
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute21 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute21 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute21) THEN ISNULL(zInputAttribute21, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute21
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute22 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute22 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute22) THEN ISNULL(zInputAttribute22, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute22
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute23 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute23 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute23) THEN ISNULL(zInputAttribute23, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute23
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute24 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute24 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute24) THEN ISNULL(zInputAttribute24, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute24
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute25 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute25 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute25) THEN ISNULL(zInputAttribute25, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute25
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute26 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute26 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute26) THEN ISNULL(zInputAttribute26, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute26
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute27 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute27 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute27) THEN ISNULL(zInputAttribute27, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute27
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute28 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute28 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute28) THEN ISNULL(zInputAttribute28, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute28
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute29 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute29 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute29) THEN ISNULL(zInputAttribute29, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute29
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @InputAttribute30 nvarchar(80) = (SELECT CASE
                  WHEN z.zInputAttribute30 NOT IN (SELECT ColumnName
                                                   FROM   webSQLColumnList
                                                   WHERE  DataSourceID = @zMatchReviewInputDatabase
                                                          AND TableName = @zMatchReviewInputTable
                                                          AND ColumnName = @zInputAttribute30) THEN ISNULL(zInputAttribute30, '''''')
                  ELSE @zMatchReviewInputTable + '.'
                       + @zInputAttribute30
                END AS InputValue
         FROM   xtGMR_Selection z
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)
      ----------
      --overwrite the variable zCheckWithinGroup to the new set one, if a new one is needed.
      ----------
      DECLARE @NewzCheckWithinGroupNeeded int = (SELECT ISNULL(NewzCheckWithinGroupNeeded, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)
      DECLARE @zNewzCheckWithinGroup nvarchar(100) = (SELECT ISNULL(zNewzCheckWithinGroup, 0)
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zRunProcess = 'Delta'
                AND zCheckWithinGroup = @zCheckWithinGroup)

      IF @NewzCheckWithinGroupNeeded = 1
        BEGIN
            SET @zCheckWithinGroup = @zNewzCheckWithinGroup
        END
      ELSE IF @NewzCheckWithinGroupNeeded = 0
        BEGIN
            SET @zCheckWithinGroup = @zCheckWithinGroup
        END

      --IF @zReviewType IN ('BPDD', 'BPCO', 'CUST', 'SUPP')
      --BEGIN
      DELETE FROM ztMatchResult
      WHERE  zCheckWithinGroup = @zCheckWithinGroup

	  --print '@zMatchReviewInputTable: ' + @zMatchReviewInputTable
	  --print '@zReviewType: ' + @zReviewType
	  --print '@zCheckWithinGroup: ' + @zCheckWithinGroup
	  --print '@InputNumber: ' + @InputNumber
	  --print '@InputAttribute01: ' + @InputAttribute01
	  --print '@InputAttribute02: ' + @InputAttribute02
	  --print '@InputAttribute03: ' + @InputAttribute03
	  --print '@InputAttribute04: ' + @InputAttribute04
	  --print '@InputAttribute05: ' + @InputAttribute05
	  --print '@InputAttribute06: ' + @InputAttribute06
	  --print '@InputAttribute07: ' + @InputAttribute07
	  --print '@InputAttribute08: ' + @InputAttribute08
	  --print '@InputAttribute09: ' + @InputAttribute09
	  --print '@InputAttribute10: ' + @InputAttribute10
	  --
	  --print '@InputAttribute11: ' + @InputAttribute11
	  --print '@InputAttribute12: ' + @InputAttribute12
	  --print '@InputAttribute13: ' + @InputAttribute13
	  --print '@InputAttribute14: ' + @InputAttribute14
	  --print '@InputAttribute15: ' + @InputAttribute15
	  --print '@InputAttribute16: ' + @InputAttribute16
	  --print '@InputAttribute17: ' + @InputAttribute17
	  --print '@InputAttribute18: ' + @InputAttribute18
	  --print '@InputAttribute19: ' + @InputAttribute19
	  --print '@InputAttribute20: ' + @InputAttribute20
	  --
	  --print '@InputAttribute21: ' + @InputAttribute21
	  --print '@InputAttribute22: ' + @InputAttribute22
	  --print '@InputAttribute23: ' + @InputAttribute23
	  --print '@InputAttribute24: ' + @InputAttribute24
	  --print '@InputAttribute25: ' + @InputAttribute25
	  --print '@InputAttribute26: ' + @InputAttribute26
	  --print '@InputAttribute27: ' + @InputAttribute27
	  --print '@InputAttribute28: ' + @InputAttribute28
	  --print '@InputAttribute29: ' + @InputAttribute29
	  --print '@InputAttribute30: ' + @InputAttribute30





      DECLARE @SQLQuery1 nvarchar(MAX) = '
INSERT INTO dbo.ztMatchResult
(
zSource
,zSystem
,zType
,zReviewType
,zCheckWithinGroup
,Number
,zNumber
,Attribute01
,zAttribute01
,Attribute02
,zAttribute02
,Attribute03
,zAttribute03
,Attribute04
,zAttribute04
,Attribute05
,zAttribute05
,Attribute06
,zAttribute06
,Attribute07
,zAttribute07
,Attribute08
,zAttribute08
,Attribute09
,zAttribute09
,Attribute10
,zAttribute10
,Attribute11
,zAttribute11
,Attribute12
,zAttribute12
,Attribute13
,zAttribute13
,Attribute14
,zAttribute14
,Attribute15
,zAttribute15
,Attribute16
,zAttribute16
,Attribute17
,zAttribute17
,Attribute18
,zAttribute18
,Attribute19
,zAttribute19
,Attribute20
,zAttribute20
,Attribute21
,zAttribute21
,Attribute22
,zAttribute22
,Attribute23
,zAttribute23
,Attribute24
,zAttribute24
,Attribute25
,zAttribute25
,Attribute26
,zAttribute26
,Attribute27
,zAttribute27
,Attribute28
,zAttribute28
,Attribute29
,zAttribute29
,Attribute30
,zAttribute30
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,ASSOCIATION_GROUP_SCORE
,GROUP_NUMBER01
,GROUP_SCORE01
,GROUP_NUMBER02
,GROUP_SCORE02
,GROUP_NUMBER03
,GROUP_SCORE03
,GROUP_NUMBER04
,GROUP_SCORE04
,GROUP_NUMBER05
,GROUP_SCORE05
,GROUP_NUMBER06
,GROUP_SCORE06
,GROUP_NUMBER07
,GROUP_SCORE07
,GROUP_NUMBER08
,GROUP_SCORE08
,GROUP_NUMBER09
,GROUP_SCORE09
,GROUP_NUMBER10
,GROUP_SCORE10
,GROUP_NUMBER11
,GROUP_SCORE11
,GROUP_NUMBER12
,GROUP_SCORE12
,GROUP_NUMBER13
,GROUP_SCORE13
,GROUP_NUMBER14
,GROUP_SCORE14
,GROUP_NUMBER15
,GROUP_SCORE15
,GROUP_NUMBER16
,GROUP_SCORE16
,GROUP_NUMBER17
,GROUP_SCORE17
,GROUP_NUMBER18
,GROUP_SCORE18
,GROUP_NUMBER19
,GROUP_SCORE19
,GROUP_NUMBER20
,GROUP_SCORE20
,AddedBy
,AddedOn
,AddedVia
)
'
      DECLARE @SQLQuery2 nvarchar(MAX) = '
SELECT 
' + @zMatchReviewInputTable + '.zSource
,'
        + @zMatchReviewInputTable + '.zSystem
,'
        + @zMatchReviewInputTable + '.zType
,''' + @zReviewType
        + ''' AS zReviewType
,' + @zCheckWithinGroup + ' AS zCheckWithinGroup
,' + @InputNumber + '    AS Number
,'
        + @InputzNumber + '   AS zNumber
,' + @InputAttribute01 + ' AS Attribute01
,'
        + @InputAttribute01 + ' AS zAttribute01
,' + @InputAttribute02 + ' AS Attribute02
,'
        + @InputAttribute02 + ' AS zAttribute02
,' + @InputAttribute03 + ' AS Attribute03
,'
        + @InputAttribute03 + ' AS zAttribute03
,' + @InputAttribute04 + ' AS Attribute04
,'
        + @InputAttribute04 + ' AS zAttribute04
,' + @InputAttribute05 + ' AS Attribute05
,'
        + @InputAttribute05 + ' AS zAttribute05
,' + @InputAttribute06 + ' AS Attribute06
,'
        + @InputAttribute06 + ' AS zAttribute06
,' + @InputAttribute07 + ' AS Attribute07
,'
        + @InputAttribute07 + ' AS zAttribute07
,' + @InputAttribute08 + ' AS Attribute08
,'
        + @InputAttribute08 + ' AS zAttribute08
,' + @InputAttribute09 + ' AS Attribute09
,'
        + @InputAttribute09 + ' AS zAttribute09
,' + @InputAttribute10 + ' AS Attribute10
,'
        + @InputAttribute10 + ' AS zAttribute10
,' + @InputAttribute11 + ' AS Attribute11
,'
        + @InputAttribute11 + ' AS zAttribute11
,' + @InputAttribute12 + ' AS Attribute12
,'
        + @InputAttribute12 + ' AS zAttribute12
,' + @InputAttribute13 + ' AS Attribute13
,'
        + @InputAttribute13 + ' AS zAttribute13
,' + @InputAttribute14 + ' AS Attribute14
,'
        + @InputAttribute14 + ' AS zAttribute14
,' + @InputAttribute15 + ' AS Attribute15
,'
        + @InputAttribute15 + ' AS zAttribute15
,' + @InputAttribute16 + ' AS Attribute16
,'
        + @InputAttribute16 + ' AS zAttribute16
,' + @InputAttribute17 + ' AS Attribute17
,'
        + @InputAttribute17 + ' AS zAttribute17
,' + @InputAttribute18 + ' AS Attribute18
,'
        + @InputAttribute18 + ' AS zAttribute18
,' + @InputAttribute19 + ' AS Attribute19
,'
        + @InputAttribute19 + ' AS zAttribute19
,' + @InputAttribute20 + ' AS Attribute20
,'
        + @InputAttribute20 + ' AS zAttribute20
,' + @InputAttribute21 + ' AS Attribute21
,'
        + @InputAttribute21 + ' AS zAttribute21
,' + @InputAttribute22 + ' AS Attribute22
,'
        + @InputAttribute22 + ' AS zAttribute22
,' + @InputAttribute23 + ' AS Attribute23
,'
        + @InputAttribute23 + ' AS zAttribute23
,' + @InputAttribute24 + ' AS Attribute24
,'
        + @InputAttribute24 + ' AS zAttribute24
,' + @InputAttribute25 + ' AS Attribute25
,'
        + @InputAttribute25 + ' AS zAttribute25
,' + @InputAttribute26 + ' AS Attribute26
,'
        + @InputAttribute26 + ' AS zAttribute26
,' + @InputAttribute27 + ' AS Attribute27
,'
        + @InputAttribute27 + ' AS zAttribute27
,' + @InputAttribute28 + ' AS Attribute28
,'
        + @InputAttribute28 + ' AS zAttribute28
,' + @InputAttribute29 + ' AS Attribute29
,'
        + @InputAttribute29 + ' AS zAttribute29
,' + @InputAttribute30 + ' AS Attribute30
,'
        + @InputAttribute30 + ' AS zAttribute30
,ASSOCIATION_GROUP_NUMBER
,ASSOCIATION_GROUP_NUMBER AS zASSOCIATION_GROUP_NUMBER
,NULL AS ASSOCIATION_GROUP_SCORE
'
      DECLARE @SQLQuery3 nvarchar(MAX) = '
,' + @GROUP_NUMBER_01 + ' AS GROUP_NUMBER01
,' + @GROUP_SCORE_01 + ' AS GROUP_SCORE01
,'
        + @GROUP_NUMBER_02 + ' AS GROUP_NUMBER02
,' + @GROUP_SCORE_02 + ' AS GROUP_SCORE02
,'
        + @GROUP_NUMBER_03 + ' AS GROUP_NUMBER03
,' + @GROUP_SCORE_03 + ' AS GROUP_SCORE03
,'
        + @GROUP_NUMBER_04 + ' AS GROUP_NUMBER04
,' + @GROUP_SCORE_04 + ' AS GROUP_SCORE04
,'
        + @GROUP_NUMBER_05 + ' AS GROUP_NUMBER05
,' + @GROUP_SCORE_05 + ' AS GROUP_SCORE05
,'
        + @GROUP_NUMBER_06 + ' AS GROUP_NUMBER06
,' + @GROUP_SCORE_06 + ' AS GROUP_SCORE06
,'
        + @GROUP_NUMBER_07 + ' AS GROUP_NUMBER07 
,' + @GROUP_SCORE_07 + ' AS GROUP_SCORE07  
,'
        + @GROUP_NUMBER_08 + ' AS GROUP_NUMBER08 
,' + @GROUP_SCORE_08 + ' AS GROUP_SCORE08  
,'
        + @GROUP_NUMBER_09 + ' AS GROUP_NUMBER09 
,' + @GROUP_SCORE_09 + ' AS GROUP_SCORE09  
,'
        + @GROUP_NUMBER_10 + ' AS GROUP_NUMBER10 
,' + @GROUP_SCORE_10 + ' AS GROUP_SCORE10  
,'
        + @GROUP_NUMBER_11 + ' AS GROUP_NUMBER11 
,' + @GROUP_SCORE_11 + ' AS GROUP_SCORE11  
,'
        + @GROUP_NUMBER_12 + ' AS GROUP_NUMBER12 
,' + @GROUP_SCORE_12 + ' AS GROUP_SCORE12  
,'
        + @GROUP_NUMBER_13 + ' AS GROUP_NUMBER13 
,' + @GROUP_SCORE_13 + ' AS GROUP_SCORE13  
,'
        + @GROUP_NUMBER_14 + ' AS GROUP_NUMBER14 
,' + @GROUP_SCORE_14 + ' AS GROUP_SCORE14  
,'
        + @GROUP_NUMBER_15 + ' AS GROUP_NUMBER15 
,' + @GROUP_SCORE_15 + ' AS GROUP_SCORE15  
,'
        + @GROUP_NUMBER_16 + ' AS GROUP_NUMBER16 
,' + @GROUP_SCORE_16 + ' AS GROUP_SCORE16  
,'
        + @GROUP_NUMBER_17 + ' AS GROUP_NUMBER17 
,' + @GROUP_SCORE_17 + ' AS GROUP_SCORE17  
,'
        + @GROUP_NUMBER_18 + ' AS GROUP_NUMBER18 
,' + @GROUP_SCORE_18 + ' AS GROUP_SCORE18  
,'
        + @GROUP_NUMBER_19 + ' AS GROUP_NUMBER19 
,' + @GROUP_SCORE_19 + ' AS GROUP_SCORE19  
,'
        + @GROUP_NUMBER_20 + ' AS GROUP_NUMBER20 
,' + @GROUP_SCORE_20
        + ' AS GROUP_SCORE20  
,''Transform''  AS AddedBy
,Getdate()      AS AddedOn
,''trGMR_InitialInsSel'' AS AddedVia
  FROM   ' + @zMatchReviewInputDatabaseName
        + '.dbo.' + @zMatchReviewInputTable
        + '
         LEFT OUTER JOIN '
        + @zMatchResultDatabase + '.dbo.'
        + @zMatchResultTable
        + '
                      ON '
        + @zMatchReviewInputTable + '.zSource = '
        + @zMatchResultTable
        + '.zSource
                     AND LTRIM(RTRIM(REPLACE(REPLACE('
        + @InputNumber
        + ',''-'',''''),''_'',''''))) = '
        + @zMatchResultTable + '.KeyField 
'
      DECLARE @SQLQuery4 nvarchar(max) = @SQLQuery1 + @SQLQuery2 + @SQLQuery3

      EXECUTE sp_executesql @SQLQuery4

  --print @SQLQuery1
  --print @SQLQuery2
  --print @SQLQuery3
  --END
  END 


GO
/****** Object:  StoredProcedure [dbo].[webGMR_SelectionSingleRecords_DropRecreateIndexUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

	 CREATE PROCEDURE [dbo].[webGMR_SelectionSingleRecords_DropRecreateIndexUpd]
AS
BEGIN
 
	DROP INDEX [IX_zSource] ON [dbo].[ztGMR_SingleRecords]
	DROP INDEX [IX_zCheckWithinGroup] ON [dbo].[ztGMR_SingleRecords]
	DROP INDEX [IX_Number] ON [dbo].[ztGMR_SingleRecords]
 
	CREATE NONCLUSTERED INDEX [IX_Number] ON [dbo].[ztGMR_SingleRecords](	[Number] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
 
	CREATE NONCLUSTERED INDEX [IX_zCheckWithinGroup] ON [dbo].[ztGMR_SingleRecords](	[zCheckWithinGroup] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
 
	CREATE NONCLUSTERED INDEX [IX_zSource] ON [dbo].[ztGMR_SingleRecords](	[zSource] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
 
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_SingleRecordsSplitSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  
CREATE PROCEDURE [dbo].[webGMR_SingleRecordsSplitSetTo1Upd]
@zSource nvarchar(50),
@Number nvarchar(50),
@zCheckWithinGroup nvarchar(4), 
@boaUserEmail nvarchar(50)
AS
  BEGIN
 
  
	IF EXISTS ( SELECT 1 FROM ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup)
		BEGIN
				DELETE ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup
					INSERT INTO ztGMR
					SELECT * FROM ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup
				DELETE ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup
		END
	ELSE
		BEGIN
			INSERT INTO ztGMR
					SELECT * FROM ztGMR_SingleRecords where zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup
			DELETE ztGMR_SingleRecords WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup
	END
 
 
 
      UPDATE ztGMR
      SET    boaStatus = 4,
			 zSplit = 1,
             /*CP 20210817: The zAssignedTo and zAssignedToOn fields get filled with the boaUser 
			 when Split is clicked on, so that the user has its record assigned to directly in the Split Pool. It used to be NULL before*/
			 zAssignedTo = @boaUserEmail,
             zAssignedToOn = getdate(),
             zASSOCIATION_GROUP_NUMBER = NULL,
             zRejected = 0,
             zRejectedOn = NULL,
             zRejectedBy = NULL
      WHERE  zSource = @zSource
             AND [Number] = @Number
             AND zCheckWithinGroup = @zCheckWithinGroup
 
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Split_NewASSOCIATION_GROUP_NUMBERUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_Split_NewASSOCIATION_GROUP_NUMBERUpd]
@zCheckWithinGroup int,
@zID   nvarchar(50)

AS
  /*
  
  Author:       Carole Popp
  Date:                                20210409
  Description:  When clicking on Ready For Review/Confirm in the Split Pool, the record gets a new ASSOCIATION_GROUP_NUMBER and zASSOCIATION_GROUP_NUMBER. 
				Then the group goes into the Ready For Review Pool.
                In order to see it in the Pool, the new Ranking need to be set as well and the zSplit is set back to 0. 
  */
  BEGIN



DECLARE @zASSOCIATION_GROUP_NUMBER int = 
(SELECT MAX(zASSOCIATION_GROUP_NUMBER) + 1 AS zASSOCIATION_GROUP_NUMBER
FROM ztGMR
WHERE zCheckWithinGroup = @zCheckWithinGroup
GROUP BY zCheckWithinGroup)


/*for testing: SELECT zCheckWithinGroup, DENSE_RANK() OVER (ORDER BY zID) + @zASSOCIATION_GROUP_NUMBER AS zASSOCIATION_GROUP_NUMBER, zID, zSource, Number
FROM ztGMR
WHERE zSplit = 1 AND zID IS NOT NULL
*/

UPDATE ztGMR
SET ASSOCIATION_GROUP_RANK = 'M'
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND zID = @zID
AND zMaster = 1

UPDATE ztGMR
SET ASSOCIATION_GROUP_RANK = 'S'
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND zID = @zID
AND zMaster <> 1

UPDATE ztGMR
SET ASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
,   zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
,	zSplit = 0
WHERE zCheckWithinGroup = @zCheckWithinGroup
AND zID = @zID


END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_SplitSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[webGMR_SplitSetTo1Upd]
@zSource nvarchar(50),
@Number nvarchar(50),
@zCheckWithinGroup nvarchar(4), 
@boaUserEmail nvarchar(50)
AS
  BEGIN
      UPDATE ztGMR
      SET    boaStatus = 4,
			 zSplit = 1,
             /*CP 20210817: The zAssignedTo and zAssignedToOn fields get filled with the boaUser 
			 when Split is clicked on, so that the user has its record assigned to directly in the Split Pool. It used to be NULL before*/
			 zAssignedTo = @boaUserEmail,
             zAssignedToOn = getdate(),
             zASSOCIATION_GROUP_NUMBER = NULL,
             zRejected = 0,
             zRejectedOn = NULL,
             zRejectedBy = NULL
      WHERE  zSource = @zSource
             AND [Number] = @Number
             AND zCheckWithinGroup = @zCheckWithinGroup

  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Status_RowValidationFailureUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================================================================================================================================================================================
--
-- Author:			John Furzeman
-- Create Date:		16 Sep 2025
-- Description:		Set red status image for row failing validation. 
--                  Configured in OnValidate event to 'Run On Validate Fail' only
--
-- ==============================================================================================================================================================================================================
CREATE PROCEDURE [dbo].[webGMR_Status_RowValidationFailureUpd]
@zCheckWithinGroup int,
@zSource nvarchar(50),
@Number nvarchar(50)
AS
BEGIN

	UPDATE ztGMR
	SET [Status] = 'CranSoft.Object.LightRed'
	WHERE zCheckWithinGroup = @zCheckWithinGroup
	AND zSource = @zSource
	AND Number = @Number

END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:         Carole Popp
-- Create date:    20210219
-- Description:    Updates the Status of each record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpd] 
@zCheckWithinGroup int

AS
  BEGIN
      UPDATE [webGMR_Status_zLeadSubordinateNotSetSplitUpdSel]
      SET    [Status] = [StatusNew]
      WHERE  zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_Status_zLeadSubordinateNotSetUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:         Carole Popp
-- Create date:    20210219
-- Description:    Updates the Status of each record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_Status_zLeadSubordinateNotSetUpd] 
@zCheckWithinGroup int,
@ZASSOCIATION_GROUP_NUMBER int

AS
  BEGIN
      UPDATE [webGMR_Status_zLeadSubordinateNotSetUpdSel]
      SET    [Status] = [StatusNew]
      WHERE  ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_StatusSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:          Carole Popp
-- Create date:		13.01.2020
-- Description:     Updates the Status of each record in Split Pool
-- =============================================

CREATE PROCEDURE [dbo].[webGMR_StatusSplitUpd]
@zCheckWithinGroup         nvarchar(50)

AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET [Status] = (SELECT CASE WHEN ((ISNULL(zMaster, 0) = 1 AND ISNULL(zDuplicate, 0) = 0 AND zDuplicateTo IS NULL AND ISNULL(zSubordinate, 0) = 0 AND zSubordinateTo IS NULL) OR
             ISNULL(zMaster, 0) = 0 AND (zDuplicate = 1 AND zDuplicateTo IS NOT NULL) OR
             ISNULL(zMaster, 0) = 0 AND (zSubordinate = 1 AND zSubordinateTo IS NOT NULL))
			 AND ISNULL(ztGMR.BOASTATUS, '') <> 1
			 THEN 'CranSoft.Status.Running' ELSE 'CranSoft.Status.Stopped' END)
	WHERE  (dbo.ztGMR.zSplit = 1)
    AND zCheckWithinGroup = @zCheckWithinGroup

	
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_StatusUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
 
 
-- =============================================
-- Author:          Carole Popp
-- Create date:    13.01.2020
-- Description:     Updates the Status of each record
-- Update: 07.04.2026 - Additional check on sub and dup = 0
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_StatusUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
  BEGIN
      UPDATE [dbo].[ztGMR]
      SET    [Status] = (SELECT CASE
                                  WHEN ( ( ISNULL(zMaster, 0) = 1
                                           AND ISNULL(zDuplicate, 0) = 0
                                           AND zDuplicateTo IS NULL
                                           AND ISNULL(zSubordinate, 0) = 0
                                           AND zSubordinateTo IS NULL )
                                          OR ISNULL(zMaster, 0) = 0
                                             AND (zSubordinate = 0 AND zDuplicate = 1
                                                   AND zDuplicateTo IS NOT NULL )
                                          OR ISNULL(zMaster, 0) = 0
                                             AND ( zDuplicate = 0 AND zSubordinate = 1
                                                   AND zSubordinateTo IS NOT NULL ) )
                                       AND ISNULL(ztGMR.BOASTATUS, '') <> 1 THEN 'CranSoft.Status.Running'
                                  ELSE 'CranSoft.Status.Stopped'
                                END)
      WHERE  zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_UndoAssignedTo_FillInNameDateUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UndoAssignedTo_FillInNameDateUpd]

		@zCheckWithinGroup nvarchar(4),
		@zASSOCIATION_GROUP_NUMBER nvarchar(10)

AS
BEGIN
		UPDATE webGMR_UndoAssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = zAssignedToNew ,
		    zAssignedToOn = zAssignedToOnNew

			where zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
			AND zCheckWithinGroup = @zCheckWithinGroup
			

	
END



GO
/****** Object:  StoredProcedure [dbo].[webGMR_UndoSplitSetAssignedToUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 -- =============================================
-- Author:    Alexander Jenal
-- Create date: 24.10.2019
-- Description:  Updating zAssignedTo after Undo Split
 
-- UPDATES:
-- Author: Alejandro Belloti
-- Update Date: 2025.02.19
-- Description: No need for change for Split Records since this only affects the rest of the elemnts of the group of the split record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UndoSplitSetAssignedToUpd]  @zSource                  nvarchar(50),
                                                               @Number                  nvarchar(50),
                                                               @ASSOCIATION_GROUP_NUMBER nvarchar(50),
															   @zCheckWithinGroup		 nvarchar(4)
AS
  BEGIN
 
  IF @ASSOCIATION_GROUP_NUMBER IS NOT NULL
		BEGIN
			  UPDATE webGMR_UndoSplitSetAssignedToUpdSel
			  SET    zAssignedTo = zAssignedToNew,
					 zAssignedToOn = zAssignedToOnNew
			  WHERE  zSource = @zSource
					 AND Number = @Number
					 AND zCheckWithinGroup = @zCheckWithinGroup
					 AND zASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
		END
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_UndoSplitSetTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		Alejandro Belloti
-- Create date: 2025/02/19
-- Description:	Adapt UndoSplit to handle ztGMR_SingleRecords table. If a record was not part of a group before being in the split pool it should return to single records page.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UndoSplitSetTo0Upd] 
	@zSource nvarchar(50),
	@Number nvarchar(50),
	@ASSOCIATION_GROUP_NUMBER nvarchar(50),
	@zCheckWithinGroup nvarchar(4)
 
AS
BEGIN
	IF @ASSOCIATION_GROUP_NUMBER IS NOT NULL
		BEGIN
 
				UPDATE ztGMR
 
				SET zSplit = 0,
				zAssignedTo = NULL,
				zAssignedToOn = NULL,
				zASSOCIATION_GROUP_NUMBER = ASSOCIATION_GROUP_NUMBER,
				zReadyForReview = 0,
				zReadyForReviewOn = NULL,
				zConfirmed = 0,
				zConfirmedOn = NULL,
				zConfirmedBy = NULL,
				zRejected = 0,
				zRejectedOn	 = NULL,
				zRejectedBy = NULL
		WHERE zSource = @zSource 
		AND Number = @Number
		AND zCheckWithinGroup = @zCheckWithinGroup
		--AND ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
		END
	ELSE
		BEGIN
			INSERT INTO ztGMR_SingleRecords	
				SELECT * FROM ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup --and ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
 
			DELETE ztGMR WHERE zSource = @zSource AND Number = @Number and zCheckWithinGroup = @zCheckWithinGroup --and ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
 
				UPDATE ztGMR_SingleRecords
 
				SET zSplit = 0,
				zAssignedTo = NULL,
				zAssignedToOn = NULL,
				zASSOCIATION_GROUP_NUMBER = NULL,
				zReadyForReview = 0,
				zReadyForReviewOn = NULL,
				zConfirmed = 0,
				zConfirmedOn = NULL,
				zConfirmedBy = NULL,
				zRejected = 0,
				zRejectedOn	 = NULL,
				zRejectedBy = NULL
		WHERE zSource = @zSource 
		AND Number = @Number
		AND zCheckWithinGroup = @zCheckWithinGroup
		--AND ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
		END
 
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_UndoSplitSetToReadyForReviewTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UndoSplitSetToReadyForReviewTo0Upd] 
	

	@ASSOCIATION_GROUP_NUMBER nvarchar(50),
	@zCheckWithinGroup nvarchar(4)

AS
BEGIN
		UPDATE ztGMR

		SET zReadyForReview = 0,
		zReadyForReviewOn = NULL
		
      WHERE  ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup



END





GO
/****** Object:  StoredProcedure [dbo].[webGMR_UndoSplitSetTozConfirmedTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:    Alexander Jenal
-- Create date: 2019. 12.10 
-- Description:  Set zConfirmed = 0 when Record goes back into a confirmed group
 
-- UPDATES:
-- Author: Alejandro Belloti
-- Update Date: 2025.02.19
-- Description: No need for change for Split Records since this only affects the rest of the elemnts of the group of the split record
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UndoSplitSetTozConfirmedTo0Upd] @ASSOCIATION_GROUP_NUMBER nvarchar(50),
                                                              @zCheckWithinGroup        nvarchar(50)
AS
  BEGIN
 
  IF @ASSOCIATION_GROUP_NUMBER IS NOT NULL
		BEGIN
			  UPDATE ztGMR
			  SET    zConfirmed = 0,
					 zConfirmedOn = NULL,
					 zConfirmedBy = NULL
			  WHERE  ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER
					 AND zCheckWithinGroup = @zCheckWithinGroup
		END
  END
 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdateAllAszMasterAndzIDInGroupsUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		Carole Popp
-- Create date: 20220329
-- Description:	Update all records from a group as Masters and set zID.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdateAllAszMasterAndzIDInGroupsUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zID = zSource + '_' + [Number]
	, zMaster = 1
	, [Status] = 'CranSoft.Status.Running'
	WHERE zMaster = 0 AND zSubordinate = 0 AND zDuplicate = 0
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND ZASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezDuplicateToSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezDuplicateToSplitUpd]
@zCheckWithinGroup int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zDuplicateTo = NULL
	WHERE ISNULL(zDuplicate, 0) = 0 AND ISNULL(zDuplicateTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND zSplit = 1
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezDuplicateToUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezDuplicateToUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zDuplicateTo = NULL
	WHERE ISNULL(zDuplicate, 0) = 0 AND ISNULL(zDuplicateTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND (zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
	OR zSplit = 1)
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zDuplicateSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


    CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zDuplicateSplitUpd]  
	@zCheckWithinGroup         nvarchar(50)  
	AS      
	BEGIN        
	UPDATE [dbo].[webGMR_UpdatezID_zDuplicateSplitUpdSel]        
	SET    zID = zIDNew           
	WHERE  zCheckWithinGroup = @zCheckWithinGroup    
	END    

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zDuplicateUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zDuplicateUpd]
@zCheckWithinGroup         nvarchar(50),
@zASSOCIATION_GROUP_NUMBER nvarchar(10)
AS

  BEGIN
      UPDATE [dbo].[webGMR_UpdatezID_zDuplicateUpdSel]
      SET    zID = zIDNew
         WHERE  zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
      AND zCheckWithinGroup = @zCheckWithinGroup
  END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

    CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpd]  
	@zCheckWithinGroup         nvarchar(50)  
	AS      
	BEGIN        
	UPDATE [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpdSel]        
	SET    zID = zIDNew           
	WHERE  zCheckWithinGroup = @zCheckWithinGroup    
	END    

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zSameInstanceUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zSameInstanceUpd]
@zCheckWithinGroup         nvarchar(50),
@zASSOCIATION_GROUP_NUMBER nvarchar(10)
AS

  BEGIN
      UPDATE [dbo].[webGMR_UpdatezID_zSameInstanceUpdSel]
      SET    zID = zIDNew
         WHERE  zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
      AND zCheckWithinGroup = @zCheckWithinGroup
  END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zSubordinateSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zSubordinateSplitUpd]
@zCheckWithinGroup int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zID = zSubordinateTo
	WHERE ISNULL(zID, '') <> ISNULL(zSubordinateTo, '')
	AND zSubordinate = 1
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND ZSPLIT = 1

	
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezID_zSubordinateUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezID_zSubordinateUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zID = zSubordinateTo
	WHERE ISNULL(zID, '') <> ISNULL(zSubordinateTo, '')
	AND zSubordinate = 1
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND ZASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER

	
END

GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezIDSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_UpdatezIDSplitUpd] 
@zCheckWithinGroup int
AS
  BEGIN
      /*   20200723 - Check if the new update is working fine. This updates all Single and not yet identified records with a zID value.
        This is then for the zBPDedup needed for the binding fields.
      
         UPDATE [dbo].[ztGMR]
         SET zID = NULL
         WHERE        ISNULL(zMaster, 0) = 0
               AND ISNULL(zSubordinate, 0) = 0
               AND ISNULL(zDuplicate, 0) = 0
                      AND zAssignedTo IS NOT NULL
                      AND zID IS NOT NULL
        AND zCheckWithinGroup = @zCheckWithinGroup
         */
      UPDATE [dbo].[ztGMR]
      SET    zID = zSource + '_' + Number
      --SELECT * FROM ztGMR
      WHERE  ISNULL(zMaster, 0) = 0
             AND ISNULL(zSubordinate, 0) = 0
             AND ISNULL(zDuplicate, 0) = 0
             --AND zAssignedTo IS NOT NULL
             --AND zID IS NOT NULL
             AND ISNULL(zID, '') <> zSource + '_' + Number
             --/*20200820: removed*/AND ISNULL(zASSOCIATION_GROUP_NUMBER, 0) = 0
             AND zCheckWithinGroup = @zCheckWithinGroup
			 AND ZSPLIT = 1
  END 


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezIDUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_UpdatezIDUpd] 
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
  BEGIN
      /*   20200723 - Check if the new update is working fine. This updates all Single and not yet identified records with a zID value.
        This is then for the zBPDedup needed for the binding fields.
      
         UPDATE [dbo].[ztGMR]
         SET zID = NULL
         WHERE        ISNULL(zMaster, 0) = 0
               AND ISNULL(zSubordinate, 0) = 0
               AND ISNULL(zDuplicate, 0) = 0
                      AND zAssignedTo IS NOT NULL
                      AND zID IS NOT NULL
        AND zCheckWithinGroup = @zCheckWithinGroup
         */
      UPDATE [dbo].[ztGMR]
      SET    zID = zSource + '_' + Number
      --SELECT * FROM ztGMR
      WHERE  ISNULL(zMaster, 0) = 0
             AND ISNULL(zSubordinate, 0) = 0
             AND ISNULL(zDuplicate, 0) = 0
             --AND zAssignedTo IS NOT NULL
             --AND zID IS NOT NULL
             AND ISNULL(zID, '') <> zSource + '_' + Number
             --/*20200820: removed*/AND ISNULL(zASSOCIATION_GROUP_NUMBER, 0) = 0
             AND zCheckWithinGroup = @zCheckWithinGroup
			 AND ZASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
  END 


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezIDzMasterSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezIDzMasterSplitUpd]
@zCheckWithinGroup int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zID = zSource + '_' + [Number]
	WHERE  (zMaster = 1) AND (ISNULL(zID, N'') <> zSource + '_' + [Number])
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND ZSPLIT = 1
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezIDzMasterUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezIDzMasterUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zID = zSource + '_' + [Number]
	WHERE  (zMaster = 1) AND (ISNULL(zID, N'') <> zSource + '_' + [Number])
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND ZASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezSameInstanceToSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezSameInstanceToSplitUpd]
@zCheckWithinGroup int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zSameInstanceTo = NULL
	WHERE ISNULL(zSameInstance, 0) = 0 AND ISNULL(zSameInstanceTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND zSplit = 1
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezSameInstanceToUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezSameInstanceToUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zSameInstanceTo = NULL
	WHERE ISNULL(zSameInstance, 0) = 0 AND ISNULL(zSameInstanceTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND (zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
	OR zSplit = 1)
	
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezSubordinateToSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezSubordinateToSplitUpd]
@zCheckWithinGroup int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zSubordinateTo = NULL
	WHERE ISNULL(zSubordinate, 0) = 0 AND ISNULL(zSubordinateTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND zSplit = 1
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_UpdatezSubordinateToUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_UpdatezSubordinateToUpd]
@zCheckWithinGroup int,
@zASSOCIATION_GROUP_NUMBER int
AS
BEGIN
	
	UPDATE [dbo].[ztGMR]
	SET zSubordinateTo = NULL
	WHERE ISNULL(zSubordinate, 0) = 0 AND ISNULL(zSubordinateTo, '') <> ''
	AND zCheckWithinGroup = @zCheckWithinGroup
	AND (zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
	OR zSplit = 1)
END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_XREF]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
-- =============================================
-- Author:		Carole Popp
-- Create date: 20210720
-- Description:	XRef table creation and update
-- Note: Not SKP related: The tables should be in another database e.g. sdbMatchReview when others should have access to the table.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_XREF]
AS
BEGIN
 
DECLARE @time        nvarchar(50)  = GETDATE()
DECLARE @year        nvarchar(50)  = (SELECT CONVERT(VARCHAR(4), DATEPART(yy, @time)))
DECLARE @month       nvarchar(50)  = (SELECT CONVERT(VARCHAR(2), FORMAT(DATEPART(mm,@time),'00')))
DECLARE @day         nvarchar(50)  = (SELECT CONVERT(VARCHAR(2), FORMAT(DATEPART(dd,@time),'00')))
DECLARE @hour        nvarchar(50)  = (SELECT CONVERT(VARCHAR(2), FORMAT(DATEPART(hh,@time),'00')))
DECLARE @minute      nvarchar(50)  = (SELECT CONVERT(VARCHAR(2), FORMAT(DATEPART(mi,@time),'00')))
DECLARE @sysdatetime nvarchar(50)  = @year + @month + @day + '_' + @hour + @minute
 
 
/*Create a Backup*/
--DECLARE @SQLQueryBackup nvarchar(200) = ('SELECT * INTO WRKMATCHREVIEW.dbo.xtGMR_XREF_bak'+@sysdatetime+' FROM WRKMATCHREVIEW.dbo.xtGMR_XREF')
--PRINT @SQLQueryBackup
 
----PP 08052026---------------------------
DECLARE @BatchValue NVARCHAR(5);
 
DECLARE batch_cursor CURSOR FOR
SELECT [zCheckWithinGroup]
FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection]
WHERE [XREF] = 1
 
OPEN batch_cursor;
 
FETCH NEXT FROM batch_cursor INTO @BatchValue;
 
WHILE @@FETCH_STATUS = 0
BEGIN
 
    EXEC dbo.webGMR_Selection_BPDD_MasterSystem_AutomaticFlagsInfoUpd
        @zCheckWithinGroup = @BatchValue;
 
    FETCH NEXT FROM batch_cursor INTO @BatchValue;
END;
 
CLOSE batch_cursor;
DEALLOCATE batch_cursor;
 
--------------------------------
 
IF (OBJECT_ID('xtGMR_XREF') IS NOT NULL)      
  BEGIN DROP TABLE xtGMR_XREF END
END
 
BEGIN
CREATE TABLE [dbo].[xtGMR_XREF](
	[zCheckWithinGroup] [int] NOT NULL,
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [int] NULL,
	[zSubordinate] [int] NULL,
	[zLeadSubordinate] [int] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicate] [int] NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[ID] [nvarchar](50) NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[zDoubleCheck] [int] NULL,
	[zReadyForReview] [int] NULL,
	[zConfirmed] [int] NULL,
	[FlagAttribute01] [bit] NULL,
    [zAttribute01] [nvarchar](80) NULL,
    [FlagAttribute02] [bit] NULL,
    [zAttribute02] [nvarchar](80) NULL,
    [FlagAttribute03] [bit] NULL,
    [zAttribute03] [nvarchar](80) NULL,
    [FlagAttribute04] [bit] NULL,
    [zAttribute04] [nvarchar](80) NULL,
    [FlagAttribute05] [bit] NULL,
    [zAttribute05] [nvarchar](80) NULL,
    [FlagAttribute06] [bit] NULL,
    [zAttribute06] [nvarchar](80) NULL,
    [FlagAttribute07] [bit] NULL,
    [zAttribute07] [nvarchar](80) NULL,
    [FlagAttribute08] [bit] NULL,
    [zAttribute08] [nvarchar](80) NULL,
    [FlagAttribute09] [bit] NULL,
    [zAttribute09] [nvarchar](80) NULL,
    [FlagAttribute10] [bit] NULL,
    [zAttribute10] [nvarchar](80) NULL,
    [FlagAttribute11] [bit] NULL,
    [zAttribute11] [nvarchar](80) NULL,
    [FlagAttribute12] [bit] NULL,
    [zAttribute12] [nvarchar](80) NULL,
    [FlagAttribute13] [bit] NULL,
    [zAttribute13] [nvarchar](80) NULL,
    [FlagAttribute14] [bit] NULL,
    [zAttribute14] [nvarchar](80) NULL,
    [FlagAttribute15] [bit] NULL,
    [zAttribute15] [nvarchar](80) NULL,
    [FlagAttribute16] [bit] NULL,
    [zAttribute16] [nvarchar](80) NULL,
    [FlagAttribute17] [bit] NULL,
    [zAttribute17] [nvarchar](80) NULL,
    [FlagAttribute18] [bit] NULL,
    [zAttribute18] [nvarchar](80) NULL,
    [FlagAttribute19] [bit] NULL,
    [zAttribute19] [nvarchar](80) NULL,
    [FlagAttribute20] [bit] NULL,
    [zAttribute20] [nvarchar](80) NULL,
    [FlagAttribute21] [bit] NULL,
    [zAttribute21] [nvarchar](80) NULL,
    [FlagAttribute22] [bit] NULL,
    [zAttribute22] [nvarchar](80) NULL,
    [FlagAttribute23] [bit] NULL,
    [zAttribute23] [nvarchar](80) NULL,
    [FlagAttribute24] [bit] NULL,
    [zAttribute24] [nvarchar](80) NULL,
    [FlagAttribute25] [bit] NULL,
    [zAttribute25] [nvarchar](80) NULL,
    [FlagAttribute26] [bit] NULL,
    [zAttribute26] [nvarchar](80) NULL,
    [FlagAttribute27] [bit] NULL,
    [zAttribute27] [nvarchar](80) NULL,
    [FlagAttribute28] [bit] NULL,
    [zAttribute28] [nvarchar](80) NULL,
    [FlagAttribute29] [bit] NULL,
    [zAttribute29] [nvarchar](80) NULL,
    [FlagAttribute30] [bit] NULL,
    [zAttribute30] [nvarchar](80) NULL,
CONSTRAINT [PK_xtGMR_XREF] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zSource] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
 
END
 
BEGIN
/*1. Insert the latest data from ztGMR max: zCheckWithinGroup -- Master */
INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_XREF
SELECT 
zCheckWithinGroup
,zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zSubordinateTo
,zDuplicate
,zDuplicateTo
,zID
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,zDoubleCheck
,zReadyForReview
,zConfirmed
,FlagAttribute01
,zAttribute01
,FlagAttribute02
,zAttribute02
,FlagAttribute03
,zAttribute03
,FlagAttribute04
,zAttribute04
,FlagAttribute05
,zAttribute05
,FlagAttribute06
,zAttribute06
,FlagAttribute07
,zAttribute07
,FlagAttribute08
,zAttribute08
,FlagAttribute09
,zAttribute09
,FlagAttribute10
,zAttribute10
,FlagAttribute11
,zAttribute11
,FlagAttribute12
,zAttribute12
,FlagAttribute13
,zAttribute13
,FlagAttribute14
,zAttribute14
,FlagAttribute15
,zAttribute15
,FlagAttribute16
,zAttribute16
,FlagAttribute17
,zAttribute17
,FlagAttribute18
,zAttribute18
,FlagAttribute19
,zAttribute19
,FlagAttribute20
,zAttribute20
,FlagAttribute21
,zAttribute21
,FlagAttribute22
,zAttribute22
,FlagAttribute23
,zAttribute23
,FlagAttribute24
,zAttribute24
,FlagAttribute25
,zAttribute25
,FlagAttribute26
,zAttribute26
,FlagAttribute27
,zAttribute27
,FlagAttribute28
,zAttribute28
,FlagAttribute29
,zAttribute29
,FlagAttribute30
,zAttribute30
FROM ztGMR
WHERE --zCheckWithinGroup = (SELECT MAX(ztGMR.zCheckWithinGroup) FROM ztGMR)
      --AND 
	  zMaster = 1 
	  /*PP 08052026*/
	  --AND zConfirmed = 1
/*PP 08052026*/
AND zCheckWithinGroup IN (SELECT [zCheckWithinGroup]  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection] WHERE [XREF] = 1) -- Batch flagged for loading to XREF
END
 
BEGIN
/*2. Insert the latest data from ztBPIdentifier max: zCheckWithinGroup -- Master --> All the ones that are not confirmed, i.e. also the single ones*/
INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_XREF
SELECT 
zCheckWithinGroup
,zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,1 AS zMaster
,0 AS zSubordinate
,0 AS zLeadSubordinate
,NULL AS zSubordinateTo
,0 AS zDuplicate
,NULL AS zDuplicateTo
,zSource + '_' + Number AS zID
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,zDoubleCheck
,zReadyForReview
,zConfirmed
,FlagAttribute01
,zAttribute01
,FlagAttribute02
,zAttribute02
,FlagAttribute03
,zAttribute03
,FlagAttribute04
,zAttribute04
,FlagAttribute05
,zAttribute05
,FlagAttribute06
,zAttribute06
,FlagAttribute07
,zAttribute07
,FlagAttribute08
,zAttribute08
,FlagAttribute09
,zAttribute09
,FlagAttribute10
,zAttribute10
,FlagAttribute11
,zAttribute11
,FlagAttribute12
,zAttribute12
,FlagAttribute13
,zAttribute13
,FlagAttribute14
,zAttribute14
,FlagAttribute15
,zAttribute15
,FlagAttribute16
,zAttribute16
,FlagAttribute17
,zAttribute17
,FlagAttribute18
,zAttribute18
,FlagAttribute19
,zAttribute19
,FlagAttribute20
,zAttribute20
,FlagAttribute21
,zAttribute21
,FlagAttribute22
,zAttribute22
,FlagAttribute23
,zAttribute23
,FlagAttribute24
,zAttribute24
,FlagAttribute25
,zAttribute25
,FlagAttribute26
,zAttribute26
,FlagAttribute27
,zAttribute27
,FlagAttribute28
,zAttribute28
,FlagAttribute29
,zAttribute29
,FlagAttribute30
,zAttribute30
FROM ztGMR
WHERE --zCheckWithinGroup = (SELECT MAX(ztGMR.zCheckWithinGroup) FROM ztGMR)
      --AND 
	  --zConfirmed = 0 
/*PP 08052026*/
zMaster = 0 and zSubordinate = 0 and zDuplicate = 0
/*PP 08052026*/
AND zCheckWithinGroup IN (SELECT [zCheckWithinGroup]  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection] WHERE [XREF] = 1) -- Batch flagged for loading to XREF
END
 
BEGIN
/*3. Insert the latest data from ztGMR max: zCheckWithinGroup -- Subordinate */
INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_XREF
SELECT 
zCheckWithinGroup
,zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zSubordinateTo
,zDuplicate
,zDuplicateTo
,zID
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,zDoubleCheck
,zReadyForReview
,zConfirmed
,FlagAttribute01
,zAttribute01
,FlagAttribute02
,zAttribute02
,FlagAttribute03
,zAttribute03
,FlagAttribute04
,zAttribute04
,FlagAttribute05
,zAttribute05
,FlagAttribute06
,zAttribute06
,FlagAttribute07
,zAttribute07
,FlagAttribute08
,zAttribute08
,FlagAttribute09
,zAttribute09
,FlagAttribute10
,zAttribute10
,FlagAttribute11
,zAttribute11
,FlagAttribute12
,zAttribute12
,FlagAttribute13
,zAttribute13
,FlagAttribute14
,zAttribute14
,FlagAttribute15
,zAttribute15
,FlagAttribute16
,zAttribute16
,FlagAttribute17
,zAttribute17
,FlagAttribute18
,zAttribute18
,FlagAttribute19
,zAttribute19
,FlagAttribute20
,zAttribute20
,FlagAttribute21
,zAttribute21
,FlagAttribute22
,zAttribute22
,FlagAttribute23
,zAttribute23
,FlagAttribute24
,zAttribute24
,FlagAttribute25
,zAttribute25
,FlagAttribute26
,zAttribute26
,FlagAttribute27
,zAttribute27
,FlagAttribute28
,zAttribute28
,FlagAttribute29
,zAttribute29
,FlagAttribute30
,zAttribute30
FROM ztGMR
WHERE --zCheckWithinGroup = (SELECT MAX(ztGMR.zCheckWithinGroup) FROM ztGMR)
      --AND 
	  zSubordinate = 1 
	  /*PP 08052026*/
	  --AND zConfirmed = 1
/*PP 08052026*/
AND zCheckWithinGroup IN (SELECT [zCheckWithinGroup]  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection] WHERE [XREF] = 1) -- Batch flagged for loading to XREF
END
 
BEGIN
/*4. Insert the latest data from ztGMR max: zCheckWithinGroup -- Duplicate */
INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_XREF
SELECT 
zCheckWithinGroup
,zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zSubordinateTo
,zDuplicate
,zDuplicateTo
,zID
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,zDoubleCheck
,zReadyForReview
,zConfirmed
,FlagAttribute01
,zAttribute01
,FlagAttribute02
,zAttribute02
,FlagAttribute03
,zAttribute03
,FlagAttribute04
,zAttribute04
,FlagAttribute05
,zAttribute05
,FlagAttribute06
,zAttribute06
,FlagAttribute07
,zAttribute07
,FlagAttribute08
,zAttribute08
,FlagAttribute09
,zAttribute09
,FlagAttribute10
,zAttribute10
,FlagAttribute11
,zAttribute11
,FlagAttribute12
,zAttribute12
,FlagAttribute13
,zAttribute13
,FlagAttribute14
,zAttribute14
,FlagAttribute15
,zAttribute15
,FlagAttribute16
,zAttribute16
,FlagAttribute17
,zAttribute17
,FlagAttribute18
,zAttribute18
,FlagAttribute19
,zAttribute19
,FlagAttribute20
,zAttribute20
,FlagAttribute21
,zAttribute21
,FlagAttribute22
,zAttribute22
,FlagAttribute23
,zAttribute23
,FlagAttribute24
,zAttribute24
,FlagAttribute25
,zAttribute25
,FlagAttribute26
,zAttribute26
,FlagAttribute27
,zAttribute27
,FlagAttribute28
,zAttribute28
,FlagAttribute29
,zAttribute29
,FlagAttribute30
,zAttribute30
FROM ztGMR
WHERE --zCheckWithinGroup = (SELECT MAX(ztGMR.zCheckWithinGroup) FROM ztGMR)
      --AND 
	  zDuplicate = 1 
	  /*PP 08052026*/
	  --AND zConfirmed = 1
/*PP 08052026*/
AND zCheckWithinGroup IN (SELECT [zCheckWithinGroup]  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection] WHERE [XREF] = 1) -- Batch flagged for loading to XREF
END
 
BEGIN
/*5. 07/04/2026 PP. Insert the latest data from ztGMR_SingleRecords */
INSERT INTO WRKMATCHREVIEW.dbo.xtGMR_XREF
SELECT 
zCheckWithinGroup
,zSource
,zSystem
,zType
,zReviewType
,Number
,zNumber
,1 AS zMaster
,0 AS zSubordinate
,0 AS zLeadSubordinate
,NULL AS zSubordinateTo
,0 AS zDuplicate
,NULL AS zDuplicateTo
,zSource + '_' + Number AS zID
,ASSOCIATION_GROUP_NUMBER
,zASSOCIATION_GROUP_NUMBER
,zDoubleCheck
,zReadyForReview
,zConfirmed
,FlagAttribute01
,zAttribute01
,FlagAttribute02
,zAttribute02
,FlagAttribute03
,zAttribute03
,FlagAttribute04
,zAttribute04
,FlagAttribute05
,zAttribute05
,FlagAttribute06
,zAttribute06
,FlagAttribute07
,zAttribute07
,FlagAttribute08
,zAttribute08
,FlagAttribute09
,zAttribute09
,FlagAttribute10
,zAttribute10
,FlagAttribute11
,zAttribute11
,FlagAttribute12
,zAttribute12
,FlagAttribute13
,zAttribute13
,FlagAttribute14
,zAttribute14
,FlagAttribute15
,zAttribute15
,FlagAttribute16
,zAttribute16
,FlagAttribute17
,zAttribute17
,FlagAttribute18
,zAttribute18
,FlagAttribute19
,zAttribute19
,FlagAttribute20
,zAttribute20
,FlagAttribute21
,zAttribute21
,FlagAttribute22
,zAttribute22
,FlagAttribute23
,zAttribute23
,FlagAttribute24
,zAttribute24
,FlagAttribute25
,zAttribute25
,FlagAttribute26
,zAttribute26
,FlagAttribute27
,zAttribute27
,FlagAttribute28
,zAttribute28
,FlagAttribute29
,zAttribute29
,FlagAttribute30
,zAttribute30
FROM ztGMR_SingleRecords
WHERE
/*PP 08052026*/
zCheckWithinGroup IN (SELECT [zCheckWithinGroup]  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_Selection] WHERE [XREF] = 1) -- Batch flagged for loading to XREF
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_zAssignedToOnUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_zAssignedToOnUpd] @zCheckWithinGroup int, @Number nvarchar(50)
AS
BEGIN
UPDATE ztGMR
SET zAssignedToOn = (CASE WHEN zAssignedTo IS NOT NULL THEN getdate() ELSE NULL END)
WHERE Number = @Number
AND zCheckWithinGroup = @zCheckWithinGroup
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_zAssignedToSomeOneUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



create PROCEDURE [dbo].[webGMR_zAssignedToSomeOneUpd] @zCheckWithinGroup int, @ZASSOCIATION_GROUP_NUMBER int
AS
BEGIN
UPDATE webGMR_zAssignedToSomeOneUpdSel
SET zAssignedTo = zAssignedToNew
,	zAssignedToOn = zAssignedToOnNew
WHERE ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup
END



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02Upd] @zCheckWithinGroup int
AS
BEGIN
/*procedure to update ztGMR from the ztClusterConfig table*/
/*20250924: removed MatchScenario as not a critical column */

UPDATE ztGMR
SET 
  ztGMR.Cluster					= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Cluster
, ztGMR.ClusterReviewer			= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Reviewer
, ztGMR.ClusterDoubleChecker	= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.DoubleChecker
, ztGMR.ClusterValidator		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Validator
, ztGMR.ClusterValidator2		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Validator2
, ztGMR.ClusterValidator3		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Validator3
, ztGMR.ClusterApprover			= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.Approver
, ztGMR.ClusterPowerUser		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.PowerUser
--select *
FROM ztGMR
INNER JOIN webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel
ON  ztGMR.zCheckWithinGroup = webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.zCheckWithinGroup
AND ztGMR.ZASSOCIATION_GROUP_NUMBER = webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel.ZASSOCIATION_GROUP_NUMBER
WHERE ztGMR.zCheckWithinGroup = @zCheckWithinGroup



/*procedure to update ztGMR from the ztClusterConfig table for the NoCluster ReviewerGroups*/
UPDATE ztGMR
SET 
  ztGMR.Cluster					= ztClusterConfig.Cluster
, ztGMR.ClusterReviewer			= ztClusterConfig.Reviewer
, ztGMR.ClusterDoubleChecker	= ztClusterConfig.DoubleChecker
, ztGMR.ClusterValidator		= ztClusterConfig.Validator
, ztGMR.ClusterValidator2		= ztClusterConfig.Validator2
, ztGMR.ClusterValidator3		= ztClusterConfig.Validator3
, ztGMR.ClusterApprover			= ztClusterConfig.Approver
, ztGMR.ClusterPowerUser		= ztClusterConfig.PowerUser
--select *
FROM ztGMR
INNER JOIN ztClusterConfig
ON  ztGMR.zCheckWithinGroup = ztClusterConfig.zCheckWithinGroup
--AND ztGMR.zAttribute17 = ztClusterConfig.MatchScenario
WHERE ztGMR.zCheckWithinGroup = @zCheckWithinGroup
AND ZASSOCIATION_GROUP_NUMBER > 0 
AND ztGMR.Cluster IS NULL
AND ztClusterConfig.ClusterReviewerGroup = 'NoCluster'
END
GO
/****** Object:  StoredProcedure [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpd] @zCheckWithinGroup int
AS
UPDATE ztGMR
SET 
  ztGMR.Cluster					= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Cluster
, ztGMR.ClusterReviewer			= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Reviewer
, ztGMR.ClusterDoubleChecker	= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.DoubleChecker
, ztGMR.ClusterValidator		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Validator
, ztGMR.ClusterValidator2		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Validator2
, ztGMR.ClusterValidator3		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Validator3
, ztGMR.ClusterApprover			= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.Approver
, ztGMR.ClusterPowerUser		= webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.PowerUser
--select *
FROM ztGMR
INNER JOIN webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel
ON  ztGMR.zCheckWithinGroup = webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.zCheckWithinGroup
AND ztGMR.ZASSOCIATION_GROUP_NUMBER = webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionUpdSel.ZASSOCIATION_GROUP_NUMBER
WHERE ztGMR.zCheckWithinGroup = @zCheckWithinGroup
GO
/****** Object:  StoredProcedure [dbo].[webGMR_zDoubleCheckSetTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zDoubleCheck to 0
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zDoubleCheckSetTo0Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zDoubleCheck = 0 
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zDoubleCheckSetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zDoubleCheck to 1
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zDoubleCheckSetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zDoubleCheck = 1 
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zGroupAttribute01Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMR_zGroupAttribute01Upd]
 @zCheckWithinGroup nvarchar(10)
,@zID nvarchar(50)
,@Number nvarchar(50)
,@zSource nvarchar(50)
,@zGroupAttribute01 nvarchar(80)

/*

Author:			Carole Popp
Date:			20220426
Description:	Update zGroupAttribute01 for all the other records that have the same zID.
*/
AS

UPDATE a
SET a.zGroupAttribute01 = b.zGroupAttribute01

--SELECT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, a.zID, a.zGroupAttribute01, b.zGroupAttribute01 AS NewValue, a.Number, a.zSource
FROM ztGMR a INNER JOIN
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zID, zGroupAttribute01, Number, zSource 
 FROM ztGMR
 WHERE zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID AND Number = @Number AND zSource = @zSource) AS b
ON  a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID 
AND a.Number <> b.Number
AND a.zSource <> b.zSource



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zGroupAttribute02Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_zGroupAttribute02Upd]
 @zCheckWithinGroup nvarchar(10)
,@zID nvarchar(50)
,@Number nvarchar(50)
,@zSource nvarchar(50)
,@zGroupAttribute02 nvarchar(80)

/*

Author:			Carole Popp
Date:			20220426
Description:	Update zGroupAttribute02 for all the other records that have the same zID.
*/
AS

UPDATE a
SET a.zGroupAttribute02 = b.zGroupAttribute02

--SELECT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, a.zID, a.zGroupAttribute02, b.zGroupAttribute02 AS NewValue, a.Number, a.zSource
FROM ztGMR a INNER JOIN
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zID, zGroupAttribute02, Number, zSource 
 FROM ztGMR
 WHERE zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID AND Number = @Number AND zSource = @zSource) AS b
ON  a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID 
AND a.Number <> b.Number
AND a.zSource <> b.zSource



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zGroupAttribute03Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_zGroupAttribute03Upd]
 @zCheckWithinGroup nvarchar(10)
,@zID nvarchar(50)
,@Number nvarchar(50)
,@zSource nvarchar(50)
,@zGroupAttribute03 nvarchar(80)

/*

Author:			Carole Popp
Date:			20320426
Description:	Update zGroupAttribute03 for all the other records that have the same zID.
*/
AS

UPDATE a
SET a.zGroupAttribute03 = b.zGroupAttribute03

--SELECT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, a.zID, a.zGroupAttribute03, b.zGroupAttribute03 AS NewValue, a.Number, a.zSource
FROM ztGMR a INNER JOIN
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zID, zGroupAttribute03, Number, zSource 
 FROM ztGMR
 WHERE zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID AND Number = @Number AND zSource = @zSource) AS b
ON  a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID 
AND a.Number <> b.Number
AND a.zSource <> b.zSource



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zGroupAttribute04Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_zGroupAttribute04Upd]
 @zCheckWithinGroup nvarchar(10)
,@zID nvarchar(50)
,@Number nvarchar(50)
,@zSource nvarchar(50)
,@zGroupAttribute04 nvarchar(80)

/*

Author:			Carole Popp
Date:			20420426
Description:	Update zGroupAttribute04 for all the other records that have the same zID.
*/
AS

UPDATE a
SET a.zGroupAttribute04 = b.zGroupAttribute04

--SELECT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, a.zID, a.zGroupAttribute04, b.zGroupAttribute04 AS NewValue, a.Number, a.zSource
FROM ztGMR a INNER JOIN
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zID, zGroupAttribute04, Number, zSource 
 FROM ztGMR
 WHERE zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID AND Number = @Number AND zSource = @zSource) AS b
ON  a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID 
AND a.Number <> b.Number
AND a.zSource <> b.zSource



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zGroupAttribute05Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[webGMR_zGroupAttribute05Upd]
 @zCheckWithinGroup nvarchar(10)
,@zID nvarchar(50)
,@Number nvarchar(50)
,@zSource nvarchar(50)
,@zGroupAttribute05 nvarchar(80)

/*

Author:			Carole Popp
Date:			20520526
Description:	Update zGroupAttribute05 for all the other records that have the same zID.
*/
AS

UPDATE a
SET a.zGroupAttribute05 = b.zGroupAttribute05

--SELECT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, a.zID, a.zGroupAttribute05, b.zGroupAttribute05 AS NewValue, a.Number, a.zSource
FROM ztGMR a INNER JOIN
(SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zID, zGroupAttribute05, Number, zSource 
 FROM ztGMR
 WHERE zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID AND Number = @Number AND zSource = @zSource) AS b
ON  a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID 
AND a.Number <> b.Number
AND a.zSource <> b.zSource



GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel01Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel01Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool


*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel01Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel01Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)

	  DECLARE @zHierarchyLevel01Table nvarchar(200) = (SELECT zHierarchyLevel01Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel01Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel01Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel01 = zHierarchyLevel01New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel01Database+'.dbo.'+@zHierarchyLevel01Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel01Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel01Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel01Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel01Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel02Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel02Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel02Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel02Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)

	  DECLARE @zHierarchyLevel02Table nvarchar(200) = (SELECT zHierarchyLevel02Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel02Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel02Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel02 = zHierarchyLevel02New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel02Database+'.dbo.'+@zHierarchyLevel02Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel02Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel02Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel02Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel02Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel03Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel03Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel03Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel03Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel03Table nvarchar(200) = (SELECT zHierarchyLevel03Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel03Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel03Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '
			BEGIN
			UPDATE a
			SET a.zHierarchyLevel03 = NULL
			FROM ztGMR a
			WHERE a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			END

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel03 = zHierarchyLevel03New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel03Database+'.dbo.'+@zHierarchyLevel03Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel03Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel03Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel03Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel03Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel04Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel04Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel04Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel04Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel04Table nvarchar(200) = (SELECT zHierarchyLevel04Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel04Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel04Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel04 = zHierarchyLevel04New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel04Database+'.dbo.'+@zHierarchyLevel04Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel04Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel04Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel04Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel04Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel05Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel05Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel05Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel05Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel05Table nvarchar(200) = (SELECT zHierarchyLevel05Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel05Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel05Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel05 = zHierarchyLevel05New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel05Database+'.dbo.'+@zHierarchyLevel05Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel05Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel05Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel05Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel05Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel06Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel06Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel06Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel06Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel06Table nvarchar(200) = (SELECT zHierarchyLevel06Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel06Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel06Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel06 = zHierarchyLevel06New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel06Database+'.dbo.'+@zHierarchyLevel06Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel06Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel06Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel06Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel06Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel08Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel08Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel08Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel08Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel08Table nvarchar(200) = (SELECT zHierarchyLevel08Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel08Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel08Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel08 = zHierarchyLevel08New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel08Database+'.dbo.'+@zHierarchyLevel08Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel08Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel08Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel08Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel08Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel09Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel09Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel09Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel09Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel09Table nvarchar(200) = (SELECT zHierarchyLevel09Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel09Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel09Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel09 = zHierarchyLevel09New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel09Database+'.dbo.'+@zHierarchyLevel09Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel09Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel09Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel09Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel09Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zHierarchyLevel10Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[webGMR_zHierarchyLevel10Upd] @zCheckWithinGroup as nvarchar(100)
AS
/*

Author:   Carole Popp
Date:     20220217
Description: Updates the zHierarchyLevel field with the selected view in the parameter. If not found it is NULL.
-------------With Join on view webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel that checks if a group has different zHierarchy values in it. 
-------------This SP is used for Move in groups, Move in Single records, Split in groups and Submit in Split Pool

*/
  ---------------------------------------------------------------------------------------------------------------------------------------------
  BEGIN
      DECLARE @zHierarchyLevel10Database nvarchar(50)	= (SELECT DataSourceName FROM WRKMATCHREVIEW.dbo.webSQLDatabaseList
												   INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_Selection ON zHierarchyLevel10Database = DataSourceID WHERE zCheckWithinGroup = @zCheckWithinGroup)
	  
	  DECLARE @zHierarchyLevel10Table nvarchar(200) = (SELECT zHierarchyLevel10Table
         FROM   WRKMATCHREVIEW.dbo.xtGMR_Selection
         WHERE  zCheckWithinGroup = @zCheckWithinGroup)

	  --PRINT @zHierarchyLevel10Table
	  --PRINT @zCheckWithinGroup

      IF @zHierarchyLevel10Table IS NOT NULL
        BEGIN
		DECLARE @SQLQuery1 nvarchar(MAX) = '

			BEGIN
			UPDATE a
			SET a.zHierarchyLevel10 = zHierarchyLevel10New
			FROM ztGMR a
			INNER JOIN '+@zHierarchyLevel10Database+'.dbo.'+@zHierarchyLevel10Table+'
			ON  a.zCheckWithinGroup = '+@zHierarchyLevel10Table+'.zCheckWithinGroup
			--AND a.zSource = '+@zHierarchyLevel10Table+'.zSource
			--AND a.Number = '+@zHierarchyLevel10Table+'.Number
			AND a.zASSOCIATION_GROUP_NUMBER = '+@zHierarchyLevel10Table+'.zASSOCIATION_GROUP_NUMBER
			AND a.zCheckWithinGroup = '+@zCheckWithinGroup+'
			INNER JOIN webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel
			ON a.zCheckWithinGroup = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
			AND a.zASSOCIATION_GROUP_NUMBER = webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
			END
			'
			--print @SQLQuery1
			EXECUTE sp_executesql @SQLQuery1
        END

  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:         Carole Popp
-- Create date:    20210219
-- Description:    Set zLeadSubordinate to 1 when there is only one Subordinate for the zID.
-- =============================================
create PROCEDURE [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpd] 
@zCheckWithinGroup int,
@zID nvarchar(50)

AS
  BEGIN
      UPDATE [webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel]
      SET    zLeadSubordinate = zLeadSubordinateNew
      WHERE  zID = @zID
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 

GO
/****** Object:  StoredProcedure [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:         Carole Popp
-- Create date:    20210219
-- Description:    Set zLeadSubordinate to 1 when there is only one Subordinate for the zID.
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpd] 
@zCheckWithinGroup int,
@ZASSOCIATION_GROUP_NUMBER int

AS
  BEGIN
      UPDATE [webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel]
      SET    zLeadSubordinate = zLeadSubordinateNew
      WHERE  ZASSOCIATION_GROUP_NUMBER = @ZASSOCIATION_GROUP_NUMBER
             AND zCheckWithinGroup = @zCheckWithinGroup
  END 
GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidation2SetTo0Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation2 to 0
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidation2SetTo0Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation2 = 0 
, zSentForValidation2By = NULL
, zSentForValidation2On = NULL
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidation2SetTo1Upd]    Script Date: 6/1/2026 8:40:49 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation2 to 1
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidation2SetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation2 = 1 
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidation3SetTo0Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation3 to 0
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidation3SetTo0Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation3 = 0 
, zSentForValidation3By = NULL
, zSentForValidation3On = NULL
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidation3SetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation3 to 1
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidation3SetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation3 = 1 
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidationSetTo0Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation to 0
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidationSetTo0Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation = 0 
, zSentForValidationBy = NULL
, zSentForValidationOn = NULL
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMR_zSentForValidationSetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zSentForValidation to 1
-- =============================================
CREATE PROCEDURE [dbo].[webGMR_zSentForValidationSetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zASSOCIATION_GROUP_NUMBER int

AS
BEGIN
UPDATE ztGMR
SET zSentForValidation = 1 
WHERE zASSOCIATION_GROUP_NUMBER = @zASSOCIATION_GROUP_NUMBER
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_AssignedTo_FillInNameDateUpd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_AssignedTo_FillInNameDateUpd]

		@zCheckWithinGroup nvarchar(4),
		@Number nvarchar(50),
		@boaUserEmail nvarchar(255),
		@zSource nvarchar(50) --added this line: 20190131

AS
BEGIN
		UPDATE webGMROverViewSplitPool_AssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = @boaUserEmail ,
		    zAssignedToOn = zAssignedToOnNew

			where zCheckWithinGroup = @zCheckWithinGroup AND Number = @Number
			AND zSource = @zSource --added this line: 20190131
	
END



GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_AssignedToGroup_FillInNameDateUpd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_AssignedToGroup_FillInNameDateUpd]

		@zCheckWithinGroup nvarchar(50),
		@zID nvarchar(50),
		@boaUserEmail nvarchar(255)

AS
BEGIN
		UPDATE webGMROverViewSplitPool_AssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = @boaUserEmail ,
		    zAssignedToOn = zAssignedToOnNew

			where zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID

	
END




GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_ConfirmedSetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_ConfirmedSetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zID nvarchar(50),
                @boaUserEmail nvarchar(255)

AS
BEGIN
UPDATE webGMR_ConfirmedSetTo1UpdSel

SET zConfirmed = zConfirmedNew 
, zConfirmedOn = zConfirmedOnNew
, zConfirmedBy = @boaUserEmail
, zDoubleCheck = zDoubleCheckNew
WHERE zID = @zID
AND zCheckWithinGroup = @zCheckWithinGroup

END
GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_ReadyForReviewSetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_ReadyForReviewSetTo1Upd] 
	
	@zCheckWithinGroup nvarchar(50),
	@zID nvarchar(50) --re-added it
	--09.01.2019 removed this line again, as zDuplicate = 1 records also have now the zID populated. @ASSOCIATION_GROUP_NUMBER nvarchar(50)  	

AS
BEGIN
		UPDATE webGMROverviewSplitPool_ReadyForReviewSetTo1UpdSel

		SET zReadyForReview = zReadyForReviewNew 
		, zReadyForReviewOn = zReadyForReviewOnNew
		, zRejected = zRejectedNew
WHERE zCheckWithinGroup = @zCheckWithinGroup 
--09.01.2019 removed. AND ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER 
AND zID = @zID --re-added it


END


GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_RejectedSetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_RejectedSetTo1Upd] 
	
	@zCheckWithinGroup nvarchar(50),
	@zID nvarchar(50),
	@boaUserEmail nvarchar(255)

AS
BEGIN
		UPDATE webGMR_RejectedSetTo1UpdSel

		SET zRejected = zRejectedNew 
		, zRejectedOn = zRejectedOnNew
		, zRejectedBy = @boaUserEmail
		, zReadyForReview = zReadyForReviewNew
		, zReadyForReviewOn = zReadyForReviewOnNew
		, zConfirmed = zConfirmedNew
		, zConfirmedOn = zConfirmedOnNew
		, zConfirmedBy = zConfirmedByNew
		
WHERE zID = @zID
AND zCheckWithinGroup = @zCheckWithinGroup


END





GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateForGroupsUpd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateForGroupsUpd]

		@zCheckWithinGroup nvarchar(50),
		@zID nvarchar(50)
AS
BEGIN
		UPDATE webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = zAssignedToNew ,
		    zAssignedToOn = zAssignedToOnNew

			where zCheckWithinGroup = @zCheckWithinGroup AND zID = @zID

	
END





GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpd]

		@zCheckWithinGroup nvarchar(50),
		@Number nvarchar(50),
		@zSource nvarchar(50) --added this line: 20190131

AS
BEGIN
		UPDATE webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpdSel

		SET zAssignedTo = zAssignedToNew ,
		    zAssignedToOn = zAssignedToOnNew

			where zCheckWithinGroup = @zCheckWithinGroup AND [Number] = @Number
			AND zSource = @zSource --added this line: 20190131

	
END




GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpd] 
	
	@zSource nvarchar(50),
	@ASSOCIATION_GROUP_NUMBER nvarchar(50),
	@zCheckWithinGroup nvarchar(4)

AS
BEGIN
		UPDATE webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel

		SET zReadyForReview = zReadyForReviewNew,
		zReadyForReviewOn = zReadyForReviewOnNew,
		zConfirmed = zConfirmedNew,
		zConfirmedOn = zConfirmedOnNew,
		zConfirmedBy = zConfirmedByNew,
		zID = zIDNew

WHERE zCheckWithinGroup = @zCheckWithinGroup		
AND zSource = @zSource 
--AND ASSOCIATION_GROUP_NUMBER = @ASSOCIATION_GROUP_NUMBER



END






GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_zDoubleCheckSetTo0Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zDoubleCheck to 0
-- =============================================
create PROCEDURE [dbo].[webGMROverviewSplitPool_zDoubleCheckSetTo0Upd] 
                
                @zCheckWithinGroup int,
                @zID nvarchar(50)

AS
BEGIN
UPDATE ztGMR
SET zDoubleCheck = 0 
WHERE zID = @zID
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webGMROverviewSplitPool_zDoubleCheckSetTo1Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- =============================================
-- Author:                            Carole Popp
-- Create date: 20210430
-- Description:    Sets the zDoubleCheck to 1
-- =============================================
create PROCEDURE [dbo].[webGMROverviewSplitPool_zDoubleCheckSetTo1Upd] 
                
                @zCheckWithinGroup int,
                @zID nvarchar(50)

AS
BEGIN
UPDATE ztGMR
SET zDoubleCheck = 1 
WHERE zID = @zID
AND zCheckWithinGroup = @zCheckWithinGroup

END


GO
/****** Object:  StoredProcedure [dbo].[webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_TABLENAME_Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_TABLENAME_Upd] 
  @TableName nvarchar(50),
  @ExtractID nvarchar(50)
AS

DECLARE @URLInitial nvarchar(250)
DECLARE @URLExtension nvarchar(250)
DECLARE @APIUsername varchar(100)
DECLARE @APIPassword nvarchar(255);
DECLARE @RequestHeaders nvarchar(max)

IF @TableName <> 'SYSTEMSCOMPONENTS'
BEGIN

SET @URLInitial = (SELECT [URL] FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @URLExtension = (SELECT URLExtension FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @APIUsername = (SELECT APIUsername FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @APIPassword = (SELECT APIPassword FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @RequestHeaders = [dbo].[BasicAuthHeader] (@APIUsername,@APIPassword)

Exec webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_Upd  @URLInitial,@URLExtension,@RequestHeaders,@TableName, @ExtractID

Exec webKnowledgeTierExtract_JSON_TABLES_Ins NULL, @ExtractID, @TableName

END

IF @TableName = 'SYSTEMSCOMPONENTS'

BEGIN
DECLARE @SystemID nvarchar(50)
SET @SystemID = (SELECT SystemID FROM KnowledgeTierExtract WHERE ExtractID = @ExtractID)

SET @URLInitial = (SELECT [URL] FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @URLExtension = (SELECT REPLACE(URLExtension, '{id}', @SystemID) FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @APIUsername = (SELECT APIUsername FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @APIPassword = (SELECT APIPassword FROM GETAPIRESULTS WHERE TABLENAME = @TableName AND ExtractID = @ExtractID)
SET @RequestHeaders = [dbo].[BasicAuthHeader] (@APIUsername,@APIPassword)


Exec webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_Upd  @URLInitial,@URLExtension,@RequestHeaders,@TableName, @ExtractID

Exec webKnowledgeTierExtract_JSON_TABLES_Ins NULL, @ExtractID, @TableName

END

GO
/****** Object:  StoredProcedure [dbo].[webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_Upd]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_Upd] 
  @URLInitial nvarchar(250),
  @URLExtension nvarchar(250),
  @RequestHeaders nvarchar(max),
  @TableName nvarchar(50),
  @ExtractID nvarchar(50)

AS
SET TEXTSIZE 2147483647

DECLARE @FirstPass nvarchar(1) = ''
DECLARE @URL nvarchar(250) = CONCAT(@URLInitial,@URLExtension);
DECLARE @SQL nvarchar(max) = NULL
DECLARE @JSONString nvarchar(max) = NULL
DECLARE @CursorSQL nvarchar(max) = 'NULL '
DECLARE @XMLCursor nvarchar(max) = NULL
DECLARE @ERROR_MSG NVARCHAR(150)
DECLARE @Action nvarchar(10) = N'Get'
DECLARE @ContentType nvarchar(50) = 'application/json'
DECLARE @RequestPayload nvarchar(max)


BEGIN
--	SET @RequestHeaders = [dbo].[BasicAuthHeader] (@Username,@Password)
	WHILE  @CursorSQL <> ''
		BEGIN
--	        DECLARE @Params NVARCHAR(MAX) =  CONCAT('Action:',@Action,CHAR(10),'RequestHeaders:',@RequestHeaders,CHAR(10),'RequestPayload:',@RequestPayload,CHAR(10),'URL:',@URL,CHAR(10),'ContentYYpe:',@ContentType)
--			RAISERROR('%s',16,1, @Params) WITH NOWAIT
			SELECT @JSONString = [dbo].Syniti_API (@Action,@RequestHeaders, @RequestPayLoad,@URL,@contentType)
			Select concat('@Action ',@Action,' @RequestPayload ',@RequestPayload,' @URL ',@URL)
			SELECT @JSONString as JSONTEXT
			SET @SQL = 'SELECT @CursorSQL = (SELECT JSON_VALUE(N''' + REPLACE(@JSONString,'''','''''') + ''' ,''$.cursor''))'
			execute sp_executesql @SQL, N'@CursorSQL nvarchar(max) output',@CursorSQL=@CursorSQL  out
--			SELECT @CursorSQL as cursorsql, len(@CursorSQL)
			SET @URL = @URLInitial + @URLExtension + '?cursor=' + @CursorSQL
			IF @FirstPass <> '' SELECT @JSONString = REPLACE(@JSONSTRING,'{"data":[','')
SELECT CONCAT(@TableName,' Length= ',LEN(@JSONString))
--			IF LEN(@JSONString) > 14 
			--IF @JSONString <> '' SELECT @JSONString = LEFT(@JSONString,CHARINDEX('],"cursor":', @JSONString)-1)	
			IF @JSONString <> '' AND @JSONString like '],"cursor":' SELECT @JSONString = LEFT(@JSONString,CHARINDEX('],"cursor":', @JSONString)-1)	
			IF @JSONString = '' Select @XMLCursor =  CONCAT(@XMLCursor,@JSONString)
			ELSE  Select @XMLCursor =  CONCAT(@XMLCursor,@FirstPass,@JSONString)
			SET @FirstPass = ','
		END

		Select @XMLCursor =  CONCAT(@XMLCursor,'],"cursor":""}')
		SELECT CONCAT('Updating GETAPI ',@tableName,' JSON Record = ',@XMLCursor)
		UPDATE GETAPIRESULTS
			SET GETRESULTS = @XMLCursor
			, LastUpdate = GETDATE()
			Where @URLInitial = GETAPIRESULTS.URL and GETAPIRESULTS.URLEXTENSION = @URLExtension 
			AND ExtractID = @ExtractID
END
GO
/****** Object:  StoredProcedure [dbo].[webKnowledgeTierExtract_JSON_TABLES_Ins]    Script Date: 6/1/2026 8:40:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[webKnowledgeTierExtract_JSON_TABLES_Ins] 
@InitializeTranslationTables nvarchar(50) = NULL, @ExtractID nvarchar(50), @TableName nvarchar(255)
AS
BEGIN
DECLARE @TableNameGETAPI nvarchar(255)
DECLARE @SQL nvarchar(255)

set @TableNameGETAPI = @TableName

declare cur CURSOR LOCAL for 
    Select Table_Name From WRKMATCHREVIEW.INFORMATION_SCHEMA.TABLES
	Where TABLE_NAME not like '%AGENTS%'--AND TABLE_NAME <> 'JSON_AGENTS'
	AND TABLE_NAME like '%JSON[_]'+@TableName
	OR TABLE_NAME like '%JSON[_]'+@TableName+'[_]%'
	ORDER BY TABLE_NAME
Open Cur;
FETCH NEXT FROM cur into @TableName

While @@FETCH_STATUS = 0 
BEGIN
	DECLARE @ViewName nvarchar(255) 
	DECLARE @CleanTable nvarchar(255)
	SELECT @ViewName = STUFF(@TableName,1,4,'')
	--SELECT @CleanTable  = 'TRUNCATE TABLE WRKMATCHREVIEW.dbo.' + @TableName
	SELECT @CleanTable  = 'DELETE FROM WRKMATCHREVIEW.dbo.' + @TableName + ' WHERE ExtractID = ''' + @ExtractID + ''''
	SELECT @SQL = 'INSERT INTO WRKMATCHREVIEW.dbo.' + @TableName + ' SELECT * FROM WRKMATCHREVIEW.dbo.ImportJSONFILE' + @ViewName + ' WHERE ExtractID = ''' + @ExtractID + ''''
	IF Object_id('WRKMATCHREVIEW.dbo.'+@TableName,'U') IS NOT NULL
	BEGIN
	SELECT @SQL
		EXEC sp_executesql @CleanTable
		EXEC sp_executesql @SQL
		IF @InitializeTranslationTables = 'RESET'
			BEGIN 
				--SELECT @CleanTable  = 'TRUNCATE TABLE WRKMATCHREVIEW.dbo.JSON' + @ViewName +';'
				SELECT @CleanTable  = 'DELETE FROM WRKMATCHREVIEW.dbo.JSON' + @ViewName  + ' WHERE ExtractID = ''' + @ExtractID + '''' +';'
				SELECT @SQL = 'INSERT INTO WRKMATCHREVIEW.dbo.JSON' + @ViewName + ' SELECT * FROM WRKMATCHREVIEW.dbo.TRANSLATIONS_REF' + @ViewName + ' WHERE ExtractID = ''' + @ExtractID + ''''
				EXEC sp_executesql @CleanTable
				EXEC sp_executesql @SQL
			END
		ELSE
			IF @InitializeTranslationTables IS NOT NULL 
			BEGIN 
				--SELECT @CleanTable  = 'TRUNCATE TABLE WRKMATCHREVIEW.dbo.TRANSLATIONS_REF' + @ViewName +';'
				SELECT @CleanTable  = 'TRUNCATE TABLE WRKMATCHREVIEW.dbo.TRANSLATIONS_REF' + @ViewName  + ' WHERE ExtractID = ''' + @ExtractID + '''' +';'
				SELECT @SQL = 'INSERT INTO WRKMATCHREVIEW.dbo.TRANSLATIONS_REF' + @ViewName + ' SELECT * FROM WRKMATCHREVIEW.dbo.JSON' + @ViewName + ' WHERE ExtractID = ''' + @ExtractID + ''''
				EXEC sp_executesql @CleanTable
				EXEC sp_executesql @SQL
			END

	END

	/*EXEC webKnowledgeTierExtract_GETAPIRESULTS_ID_Ins @ExtractID, @TableNameGETAPI*/

	FETCH NEXT FROM Cur into @TableName
END
Close Cur;
Deallocate Cur;

/*Check what it does
EXEC WRKMATCHREVIEW.dbo.API_MIG_JSON_ENFORCEMENTS_RUL_ID_INS @ExtractID
EXEC WRKMATCHREVIEW.dbo.API_MIG_JSON_DATAQUALITYJOBS_ENF_ID_INS @ExtractID
*/
END

GO
