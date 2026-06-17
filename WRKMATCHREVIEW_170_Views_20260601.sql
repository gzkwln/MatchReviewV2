USE [WRKMATCHREVIEW]
GO
/****** Object:  View [dbo].[BOAUsersEmailSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[BOAUsersEmailSel]
AS
  /* - Trying to import it into SKP 20230425
SELECT DISTINCT [User].UserID, Name, WindowsUserName, EMailAddress, EMailAddress AS UserEmail
FROM     CranSoft.dbo.[User]
INNER JOIN CranSoft.dbo.usrSecurityDefinitionUserSummarySel ON [User].UserID = usrSecurityDefinitionUserSummarySel.UserID
  WHERE SecurityDefinitionName = 'MatchReview.GMR.zCheckWithinGroup'
  AND KeyName = 'zCheckWithinGroup'
AND  (EMailAddress IS NOT NULL)

*/
/*
  SELECT name UserID, name Name, email EmailAddress, email UserEmail 
  FROM JSON_USERS 
  WHERE REPLACE(active, 'true', '1') = '1'
  */

  SELECT name UserID, name Name, ztMatchReviewUser.email EmailAddress, ztMatchReviewUser.email UserEmail , ztMatchReviewUser.active 
  FROM ztMatchReviewUser 
  INNER JOIN JSON_USERS
  ON JSON_USERS.email = ztMatchReviewUser.email
  WHERE REPLACE(ztMatchReviewUser.active, 'true', '1') = '1'

GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordCompletedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_ByRecordCompletedHor]
AS
SELECT DISTINCT 
dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.Type, dbo.ztGMR_Comments.Completed, dbo.ztGMR_Comments.[To], dbo.ztGMR_Comments.CC, dbo.ztGMR_Comments.BCC, 
dbo.ztGMR_Comments.Subject, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Comment, 1, 40) + '... </em> ' AS CommentPreview, dbo.ztGMR_Comments.Comment, 
dbo.ztGMR_Comments.Body, dbo.ztGMR_Comments.Email_Attachment, dbo.ztGMR_Comments.[Group], dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zCheckWithinGroup, 
dbo.ztGMR_Comments.AddedBy, dbo.ztGMR_Comments.AddedOn, dbo.ztGMR_Comments.AddedVia, dbo.ztGMR_Comments.ChangedBy, dbo.ztGMR_Comments.ChangedOn, 
dbo.ztGMR_Comments.ChangedVia, dbo.ztGMR_Comments.BoaStatus, 'AllCompletedComments' AS AllCompletedComments, dbo.ztGMR_Comments.EMailSentOn, 
dbo.ztGMR_Comments.Response, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Response, 1, 40) + '... </em> ' AS ResponsePreview, dbo.ztGMR_Comments.ResponseSentOn, 
dbo.ztGMR.zSource, dbo.ztGMR.Number
FROM dbo.ztGMR_Comments 
INNER JOIN
dbo.ztGMR 
ON dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup 
AND dbo.ztGMR_Comments.zSource = dbo.ztGMR.zSource 
AND dbo.ztGMR_Comments.Number = dbo.ztGMR.Number 
LEFT OUTER JOIN dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail
WHERE        (dbo.ztGMR_Comments.Completed = 1)
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_ByRecordHor]
AS
SELECT DISTINCT 
dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.Type,  
dbo.ztGMR_Comments.Subject, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Comment, 1, 40) + '... </em> ' AS CommentPreview, 
dbo.ztGMR_Comments.Comment, dbo.ztGMR_Comments.Body, dbo.ztGMR_Comments.Email_Attachment, dbo.ztGMR_Comments.[Group], dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, 
dbo.ztGMR.zCheckWithinGroup, dbo.ztGMR_Comments.AddedBy, dbo.ztGMR_Comments.AddedOn, dbo.ztGMR_Comments.AddedVia, dbo.ztGMR_Comments.ChangedBy, 
BOAUsersEmailSel_1.EMailAddress AS [From], dbo.ztGMR_Comments.[To], dbo.ztGMR_Comments.CC, dbo.ztGMR_Comments.BCC,
dbo.ztGMR_Comments.ChangedOn, dbo.ztGMR_Comments.ChangedVia, dbo.ztGMR_Comments.BoaStatus, 'AllCompletedComments' AS AllCompletedComments, 'SendEmail' AS SendEmail, 
dbo.ztGMR_Comments.EMailSentOn, dbo.ztGMR_Comments.Response, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Response, 1, 40) + '... </em> ' AS ResponsePreview, 
'SendResponse' AS SendResponse, dbo.ztGMR_Comments.ResponseSentOn, dbo.ztGMR.Number, dbo.ztGMR.zSource
, dbo.ztGMR_Comments.Completed
FROM dbo.ztGMR_Comments 
INNER JOIN dbo.ztGMR 
ON  dbo.ztGMR_Comments.Number = dbo.ztGMR.Number 
AND dbo.ztGMR_Comments.zSource = dbo.ztGMR.zSource 
AND dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup 
LEFT OUTER JOIN dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 
ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail
WHERE (dbo.ztGMR_Comments.Completed = 0)
GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupCompletedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupCompletedHor]
AS
SELECT DISTINCT 
dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.Type, dbo.ztGMR_Comments.Completed,  
dbo.ztGMR_Comments.[To], dbo.ztGMR_Comments.CC, dbo.ztGMR_Comments.BCC, dbo.ztGMR_Comments.Subject, 
'<em> ' + SUBSTRING(dbo.ztGMR_Comments.Comment, 1, 40) + '... </em> ' AS CommentPreview, dbo.ztGMR_Comments.Comment, dbo.ztGMR_Comments.Body, 
dbo.ztGMR_Comments.Email_Attachment, dbo.ztGMR_Comments.[Group], dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zCheckWithinGroup, 
dbo.ztGMR_Comments.AddedBy, dbo.ztGMR_Comments.AddedOn, dbo.ztGMR_Comments.AddedVia, dbo.ztGMR_Comments.ChangedBy, 
dbo.ztGMR_Comments.ChangedOn, dbo.ztGMR_Comments.ChangedVia, dbo.ztGMR_Comments.BoaStatus, 'AllCompletedComments' AS AllCompletedComments, 
dbo.ztGMR_Comments.EMailSentOn, dbo.ztGMR_Comments.Response, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Response, 1, 40) 
+ '... </em> ' AS ResponsePreview, dbo.ztGMR_Comments.ResponseSentOn
FROM dbo.ztGMR_Comments 
INNER JOIN dbo.ztGMR 
ON  dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup 
AND dbo.ztGMR_Comments.zASSOCIATION_GROUP_NUMBER = dbo.ztGMR.zASSOCIATION_GROUP_NUMBER 
LEFT OUTER JOIN dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail
WHERE (dbo.ztGMR_Comments.Completed = 1)

GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupHor]
AS
SELECT DISTINCT 
dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.Type, 
dbo.ztGMR_Comments.Subject, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Comment, 1, 40) + '... </em> ' AS CommentPreview, dbo.ztGMR_Comments.Comment, 
dbo.ztGMR_Comments.Email_Attachment, dbo.ztGMR_Comments.[Group], dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zCheckWithinGroup, dbo.ztGMR.zID,
BOAUsersEmailSel_1.EMailAddress AS [From], dbo.ztGMR_Comments.[To], dbo.ztGMR_Comments.CC, dbo.ztGMR_Comments.BCC, dbo.ztGMR_Comments.Body, 
dbo.ztGMR_Comments.AddedBy, dbo.ztGMR_Comments.AddedOn, dbo.ztGMR_Comments.AddedVia, dbo.ztGMR_Comments.ChangedBy, 
dbo.ztGMR_Comments.ChangedOn, dbo.ztGMR_Comments.ChangedVia, dbo.ztGMR_Comments.BoaStatus, 'AllCompletedComments' AS AllCompletedComments, 
'SendEmail' AS SendEmail, dbo.ztGMR_Comments.EMailSentOn, dbo.ztGMR_Comments.Response, '<em> ' + SUBSTRING(dbo.ztGMR_Comments.Response, 1, 40) 
+ '... </em> ' AS ResponsePreview, 'SendResponse' AS SendResponse, dbo.ztGMR_Comments.ResponseSentOn
, dbo.ztGMR_Comments.Completed
FROM dbo.ztGMR_Comments 
INNER JOIN dbo.ztGMR 
ON  dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup 
AND dbo.ztGMR_Comments.zID = dbo.ztGMR.zID 
LEFT OUTER JOIN dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail
WHERE (dbo.ztGMR_Comments.Completed = 0)

GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel01UpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_zHierarchyLevel01UpdSel010]
AS
SELECT 
 ztGMR.zCheckWithinGroup
,ztGMR.zASSOCIATION_GROUP_NUMBER
,ztGMR.zSource
,ztGMR.Number
,ztGMR.zHierarchyLevel01
,CASE WHEN CountView.Count > 1 THEN 'global' ELSE 'local' END AS zHierarchyLevel01New
FROM ztGMR
INNER JOIN
/*Count of different BUKRS per zASSOCIATION_GROUP_NUMBER*/
(
select ztGMR.zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, COUNT(DISTINCT KNB1_LFB1_BUKRS) AS Count from WRKMATCHREVIEW.dbo.ztGMR
LEFT OUTER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_CompanyCode
ON ztGMR.zCheckWithinGroup = ztGMR_Appendix_CompanyCode.zCheckWithinGroup
AND ztGMR.zSource = ztGMR_Appendix_CompanyCode.zSource
AND ztGMR.Number = ztGMR_Appendix_CompanyCode.Number
WHERE zASSOCIATION_GROUP_NUMBER > 0 AND KNB1_LFB1_BUKRS IS NOT NULL
GROUP BY ztGMR.zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER
) AS CountView
ON ztGMR.zCheckWithinGroup = CountView.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = CountView.zASSOCIATION_GROUP_NUMBER
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel01UpdSel020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_zHierarchyLevel01UpdSel020]
AS
SELECT 
 ztGMR.zCheckWithinGroup
,ztGMR.zASSOCIATION_GROUP_NUMBER
,ztGMR.zSource
,ztGMR.Number
,ztGMR.zHierarchyLevel01
,'NoCompanyCode' AS zHierarchyLevel01New
FROM ztGMR
LEFT OUTER JOIN webGMR_zHierarchyLevel01UpdSel010
ON ztGMR.zCheckWithinGroup = webGMR_zHierarchyLevel01UpdSel010.zCheckWithinGroup
AND ztGMR.zSource = webGMR_zHierarchyLevel01UpdSel010.zSource
AND ztGMR.Number = webGMR_zHierarchyLevel01UpdSel010.Number
WHERE ztGMR.ZASSOCIATION_GROUP_NUMBER IS NOT NULL
AND webGMR_zHierarchyLevel01UpdSel010.zHierarchyLevel01New IS NULL
 
GO
/****** Object:  View [dbo].[webUserEmailList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webUserEmailList]
AS
SELECT UserID, Name, EMailAddress, UserEmail
FROM     dbo.BOAUsersEmailSel

GO
/****** Object:  View [dbo].[webGMR_SecurityRolesUserHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_SecurityRolesUserHor]
AS
SELECT zCheckWithinGroup, SecurityRoleName, xtGMR_SecurityRolesUser.UserEmail, Name, IsReviewer, IsApprover
FROM xtGMR_SecurityRolesUser
LEFT OUTER JOIN webUserEmailList
ON xtGMR_SecurityRolesUser.UserEmail = webUserEmailList.UserEmail
GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupVer]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupVer]
AS
SELECT DISTINCT 
'General' AS General
, dbo.ztGMR_Comments.Type
, dbo.BOAUsersEmailSel.Name
, BOAUsersEmailSel_1.EMailAddress AS [From]
, dbo.ztGMR_Comments.[To]
, dbo.ztGMR_Comments.CC
, dbo.ztGMR_Comments.BCC
, dbo.ztGMR_Comments.Subject
, dbo.ztGMR_Comments.Comment
, 'Dear #Name#&nbsp;<div><br></div><div>A message has been assigned to you in the Consolidation Tool from #AddedBy# on the #AddedOn#.</div><div>- Last changed by #ChangedBy# on the #ChangedOn#</div><div><br></div><div><b>Comment/Question:&nbsp;</b></div><div>#Comment#</div><div><br></div><div>Please click once done the Completed Checkbox to True on the Page.</div><div><br></div><div>Best Regards,</div><div>Syniti Consolidation</div><div><br></div>' AS Body
, dbo.ztGMR_Comments.Email_Attachment, dbo.ztGMR_Comments.[Group], dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zCheckWithinGroup
, dbo.ztGMR_Comments.Completed
, dbo.ztGMR_Comments.BoaStatus
, 'SendEMail' AS SendEMail
, dbo.ztGMR_Comments.EMailSentOn
, dbo.ztGMR_Comments.Response
, 'Dear #AddedBy#&nbsp;<div><br></div><div>Your message to #Name# has been responded in the Consolidation Tool on the #ChangedOn#.</div><div><br></div><div><b>Response:&nbsp;</b></div><div>#Response#</div><div><br></div><div>Please click once done the Completed Checkbox to True on the Page.</div><div><br></div><div>Best Regards,</div><div>Syniti Consolidation</div><div><br></div>' AS ResponseBody
, 'SendResponse' AS SendResponse
, dbo.ztGMR_Comments.ResponseSentOn
, 'Information' AS Information
, dbo.ztGMR_Comments.AddedBy
, dbo.ztGMR_Comments.AddedOn
, dbo.ztGMR_Comments.AddedVia
, dbo.ztGMR_Comments.ChangedBy
, dbo.ztGMR_Comments.ChangedOn
, dbo.ztGMR_Comments.ChangedVia
, dbo.ztGMR_Comments.ID
FROM  dbo.ztGMR_Comments 
INNER JOIN
dbo.ztGMR ON dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup AND dbo.ztGMR_Comments.zID = dbo.ztGMR.zID 
LEFT OUTER JOIN
dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail 
LEFT OUTER JOIN
dbo.BOAUsersEmailSel ON dbo.ztGMR_Comments.[To] = dbo.BOAUsersEmailSel.EMailAddress
GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupEmailWORKFLOW]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupEmailWORKFLOW]
AS
SELECT        ID, Type, Name, [From], [To], CC, BCC, Subject, Comment, Body, Email_Attachment, [Group], zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup, Completed, AddedBy, AddedOn, AddedVia, ChangedBy, 
                         ChangedOn, ChangedVia, BoaStatus, SendEMail, EMailSentOn
FROM            dbo.webztGMR_Comments_IdentifiedGroupVer

GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupResponseWORKFLOW]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupResponseWORKFLOW]
AS
SELECT        ID, Type, Name, [To] AS [From], [From] AS [To], CC, BCC, 'Response: '+ Subject AS Subject, ResponseBody AS Body, Email_Attachment, [Group], zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup, Completed, AddedBy, AddedOn, AddedVia, ChangedBy, 
                         ChangedOn, ChangedVia, BoaStatus, SendEMail, EMailSentOn
FROM            dbo.webztGMR_Comments_IdentifiedGroupVer
GO
/****** Object:  View [dbo].[boaUserzCheckWithinGroupSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






  CREATE VIEW [dbo].[boaUserzCheckWithinGroupSel]
  AS
  /* - Trying to import it into SKP 20230425
  SELECT [Value] AS zCheckWithinGroup, UserID, EmailAddress AS UserEmail FROM CranSoft.dbo.usrSecurityDefinitionUserSummarySel
  WHERE SecurityDefinitionName = 'MatchReview.GMR.zCheckWithinGroup'
  AND KeyName = 'zCheckWithinGroup'
  */
  /*
  SELECT zCheckWithinGroup, name UserID, email UserEmail 
  FROM JSON_USERS 
  CROSS JOIN xtGMR_Selection
  WHERE REPLACE(active, 'true', '1') = '1'*/
  /*
  SELECT zCheckWithinGroup, name UserName, ztMatchReviewUser.email UserID, ztMatchReviewUser.email UserEmail , ztMatchReviewUser.active 
  FROM ztMatchReviewUser 
  INNER JOIN JSON_USERS
  ON JSON_USERS.email = ztMatchReviewUser.email
  CROSS JOIN xtGMR_Selection
  WHERE REPLACE(ztMatchReviewUser.active, 'true', '1') = '1'
  */

  SELECT DISTINCT zCheckWithinGroup, name UserName, ztMatchReviewUser.email UserID, ztMatchReviewUser.email UserEmail , ztMatchReviewUser.active 
  FROM ztMatchReviewUser 
  INNER JOIN JSON_USERS
  ON JSON_USERS.email = ztMatchReviewUser.email
  INNER JOIN ztMatchReviewUserGroup
  ON ztMatchReviewUserGroup.email = ztMatchReviewUser.email
  WHERE REPLACE(ztMatchReviewUser.active, 'true', '1') = '1'

 

GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupUcV010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupUcV010]
AS
SELECT        dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.zCheckWithinGroup, dbo.ztGMR_Comments.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR_Comments.zID, 
                         CASE WHEN AddedBy = boaUserzCheckWithinGroupSel.UserEmail THEN 1 ELSE 0 END AS Comment
						 , CASE WHEN AddedBy = boaUserzCheckWithinGroupSel.UserEmail THEN 0 ELSE 1 END AS Response
						 , dbo.boaUserzCheckWithinGroupSel.UserEmail AS boaUserEmail
FROM            dbo.ztGMR_Comments INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR_Comments.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupUcV]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupUcV]
AS
SELECT 
ID, zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, zID, 'Comment' AS boaColumn, Comment AS boaControlStatus, boaUserEmail
 FROM webztGMR_Comments_IdentifiedGroupUcV010
UNION 
SELECT 
ID, zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, zID, 'Response' AS boaColumn, Response AS boaControlStatus, boaUserEmail
 FROM webztGMR_Comments_IdentifiedGroupUcV010

GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel02UpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_zHierarchyLevel02UpdSel010]
AS
SELECT ztGMR.zCheckWithinGroup, ztGMR.ZASSOCIATION_GROUP_NUMBER, ztGMR.zSource, ztGMR.Number, ztGMR.zHierarchyLevel02
, CASE WHEN LEN(c.zHierarchyLevel02New) >=200 THEN 'BigCluster' ELSE c.zHierarchyLevel02New END AS zHierarchyLevel02New
FROM WRKMATCHREVIEW.dbo.ztGMR INNER JOIN (
SELECT b.zCheckWithinGroup, b.ZASSOCIATION_GROUP_NUMBER, b.zHierarchyLevel02, STRING_AGG(b.KNB1_LFB1_BUKRS, ',') WITHIN GROUP (ORDER BY b.KNB1_LFB1_BUKRS) AS zHierarchyLevel02New
FROM (
Select DISTINCT a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel02, KNB1_LFB1_BUKRS
FROM ztGMR AS a
INNER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_CompanyCode
		  ON a.zCheckWithinGroup = ztGMR_Appendix_CompanyCode.zCheckWithinGroup
			AND a.zSource = ztGMR_Appendix_CompanyCode.zSource
			AND a.Number = ztGMR_Appendix_CompanyCode.Number
          WHERE (KNB1_LFB1_BUKRS IS NOT NULL AND KNB1_LFB1_BUKRS <> '')
			--AND a.zCheckWithinGroup = 
AND ZASSOCIATION_GROUP_NUMBER > 0
) AS b
GROUP BY zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel02) c
ON  ztGMR.zCheckWithinGroup = c.zCheckWithinGroup
	AND ztGMR.ZASSOCIATION_GROUP_NUMBER = c.ZASSOCIATION_GROUP_NUMBER
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel02UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[webGMR_zHierarchyLevel02UpdSel]
AS
select * from [webGMR_zHierarchyLevel02UpdSel010]
--where len(zHierarchyLevel02New) < 300
--UNION
--SELECT * FROM webGMR_zHierarchyLevel02NoCompanyCodeUpdSel
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordVer]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webztGMR_Comments_ByRecordVer]
AS
SELECT DISTINCT 
'General' AS General
, dbo.ztGMR_Comments.ID
, dbo.ztGMR.zSource
, dbo.ztGMR.Number
, dbo.ztGMR_Comments.Type
, dbo.BOAUsersEmailSel.Name
, BOAUsersEmailSel_1.EMailAddress AS [From]
, dbo.ztGMR_Comments.[To]
, dbo.ztGMR_Comments.CC
, dbo.ztGMR_Comments.BCC
, dbo.ztGMR_Comments.Subject
, dbo.ztGMR_Comments.Comment
, 'Dear #Name#&nbsp;<div><br></div><div>A message has been assigned to you in the Cus / Ven / BP Consolidation Tool from #AddedBy# on the #AddedOn#.</div><div>- Last changed by #ChangedBy# on the #ChangedOn#</div><div><br></div><div><b>Comment/Question:&nbsp;</b></div><div>#Comment#</div><div><br></div><div>Please click once done the Completed Checkbox to True on the Page.</div><div><br></div><div>Best Regards,</div><div>Syniti Cus / Ven / BP Consolidation</div><div><br></div>'
 AS Body
, dbo.ztGMR_Comments.Email_Attachment
, dbo.ztGMR_Comments.[Group]
, dbo.ztGMR.zASSOCIATION_GROUP_NUMBER
, dbo.ztGMR.zCheckWithinGroup
, dbo.ztGMR_Comments.Completed
, dbo.ztGMR_Comments.BoaStatus
, 'SendEMail' AS SendEMail
, dbo.ztGMR_Comments.EMailSentOn
, dbo.ztGMR_Comments.Response
, 'Dear #AddedBy#&nbsp;<div><br></div><div>Your message to #Name# has been responded in the Cus / Ven / BP Consolidation Tool on the #ChangedOn#.</div><div><br></div><div><b>Response:&nbsp;</b></div><div>#Response#</div><div><br></div><div>Please click once done the Completed Checkbox to True on the Page.</div><div><br></div><div>Best Regards,</div><div>Syniti Cus / Ven / BP Consolidation</div><div><br></div>'
 AS ResponseBody
, 'SendResponse' AS SendResponse
, dbo.ztGMR_Comments.ResponseSentOn
, 'Information' AS Information
, dbo.ztGMR_Comments.AddedBy
, dbo.ztGMR_Comments.AddedOn
, dbo.ztGMR_Comments.AddedVia
, dbo.ztGMR_Comments.ChangedBy
, dbo.ztGMR_Comments.ChangedOn
, dbo.ztGMR_Comments.ChangedVia
FROM dbo.ztGMR_Comments 
INNER JOIN
dbo.ztGMR ON dbo.ztGMR_Comments.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup AND dbo.ztGMR_Comments.zSource = dbo.ztGMR.zSource AND 
dbo.ztGMR_Comments.Number = dbo.ztGMR.Number 
LEFT OUTER JOIN
dbo.BOAUsersEmailSel AS BOAUsersEmailSel_1 ON dbo.ztGMR_Comments.AddedBy = BOAUsersEmailSel_1.UserEmail 
LEFT OUTER JOIN
dbo.BOAUsersEmailSel ON dbo.ztGMR_Comments.[To] = dbo.BOAUsersEmailSel.EMailAddress
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordEmailWORKFLOW]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_ByRecordEmailWORKFLOW]
AS
SELECT        ID, Type, Name, [From], [To], CC, BCC, Subject, Comment, Body, Email_Attachment, [Group], zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup, Completed, AddedBy, AddedOn, AddedVia, ChangedBy, 
                         ChangedOn, ChangedVia, BoaStatus, SendEMail, EMailSentOn
FROM            dbo.webztGMR_Comments_ByRecordVer


GO
/****** Object:  View [dbo].[webxtGMR_SelectionHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webxtGMR_SelectionHor]
AS
  SELECT zCheckWithinGroup,
         zMasterSystem,
         zViewOnlySystem,
         zSystem,
         Comment,
         Scenario,
         LoadCycle,
         Deployment,
         DeploymentName,
		 WaveName,
		 zFreeze,
		 zReportRelevant,
         ConsistencyCheck,
         zReviewType,
		 Xref,
         XrefPriority,
         NULL                                                                           AS ProcessParameter,
         NULL                                                                           AS ClusterHierarchyPriority,
         (SELECT Count(*)
          FROM   ztClusterConfig
          WHERE  ztClusterConfig.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup) AS ClusterConfig,
         NULL                                                                           AS SecurityRoleAssignments
  FROM   dbo.xtGMR_Selection 
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*ConfirmedGroups*/

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordResponseWORKFLOW]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_ByRecordResponseWORKFLOW]
AS
SELECT        ID, Type, Name, [To] AS [From], [From] AS [To], CC, BCC, 'Response: '+ Subject AS Subject, ResponseBody AS Body, Email_Attachment, [Group], zASSOCIATION_GROUP_NUMBER, zCheckWithinGroup, Completed, AddedBy, AddedOn, AddedVia, ChangedBy, 
                         ChangedOn, ChangedVia, BoaStatus, SendEMail, EMailSentOn
FROM            dbo.webztGMR_Comments_ByRecordVer

GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*AutoConfirmedGroups*/

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[MatchReviewInput_KNB1_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[MatchReviewInput_KNB1_SAPS4I]
AS
SELECT
 KNB1.KUNNR
,KNB1.BUKRS
,KNB1.ZUAWA
,KNB1.SPERR
,KNB1.LOEVM
,KNB1.AKONT
--,KNB1.BEGRU
,KNB1.ALTKN
,KNB1.ZTERM
FROM TGTSAPS4I.dbo.KNB1 AS KNB1
INNER JOIN TGTSAPS4I.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNB1.KUNNR
WHERE KNB1.SPERR <> 'X' AND KNB1.LOEVM <> 'X'
--AND KNA1.ZACTIVE = 1 AND KNB1.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_LFB1_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[MatchReviewInput_LFB1_SAPS4I]
AS
SELECT
 LFB1.LIFNR
,LFB1.BUKRS
,LFB1.ZUAWA
,LFB1.SPERR
,LFB1.LOEVM
,LFB1.AKONT
--,LFB1.BEGRU
,LFB1.ALTKN
,LFB1.ZTERM
FROM TGTSAPS4I.dbo.LFB1 AS LFB1
INNER JOIN TGTSAPS4I.dbo.LFA1 AS LFA1 ON LFA1.LIFNR = LFB1.LIFNR
WHERE LFB1.SPERR <> 'X' AND LFB1.LOEVM <> 'X'
--AND LFA1.ZACTIVE = 1 AND LFB1.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_CompanyCode_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE     view [dbo].[MatchReviewInput_BP_CompanyCode_SAPS4I]
as



select 'SAPS4I_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'SAPS4I_CUST' AS zSource
,'SAPS4I' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,BUKRS
,ZUAWA
,SPERR
,LOEVM
,AKONT
,NULL AS BEGRU
,ALTKN
,ZTERM
FROM MatchReviewInput_KNB1_SAPS4I

union

select 'SAPS4I_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'SAPS4I_SUPP' AS zSource
, 'SAPS4I' AS zSystem
, 'SUPP' AS zType
,LIFNR AS PARTNER
,BUKRS
,ZUAWA
,SPERR
,LOEVM
,AKONT
,NULL AS BEGRU
,ALTKN
,ZTERM
FROM MatchReviewInput_LFB1_SAPS4I

GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordUcV010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webztGMR_Comments_ByRecordUcV010]
AS
SELECT        dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.zCheckWithinGroup, dbo.ztGMR_Comments.zSource, dbo.ztGMR_Comments.Number, 
                         CASE WHEN AddedBy = boaUserzCheckWithinGroupSel.UserEmail THEN 1 ELSE 0 END AS Comment
						 , CASE WHEN AddedBy = boaUserzCheckWithinGroupSel.UserEmail THEN 0 ELSE 1 END AS Response
						 , dbo.boaUserzCheckWithinGroupSel.UserEmail AS boaUserEmail
FROM            dbo.ztGMR_Comments INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR_Comments.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordUcV]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_ByRecordUcV]
AS
SELECT 
ID, zCheckWithinGroup, zSource, Number, 'Comment' AS boaColumn, Comment AS boaControlStatus, boaUserEmail
 FROM webztGMR_Comments_ByRecordUcV010
UNION 
SELECT 
ID, zCheckWithinGroup, zSource, Number, 'Response' AS boaColumn, Response AS boaControlStatus, boaUserEmail
 FROM webztGMR_Comments_ByRecordUcV010
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




/*AllGroups*/

CREATE VIEW [dbo].[webGMR_Report_CountAllGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[MatchReviewInput_KNA1_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   VIEW [dbo].[MatchReviewInput_KNA1_SAPS4I]
AS
SELECT
LTRIM(RTRIM(REPLACE(REPLACE(KUNNR,'-',''),'_',''))) AS KUNNR,
LTRIM(RTRIM(REPLACE(REPLACE(LIFNR,'-',''),'_',''))) AS LIFNR,
KTOKD,
NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1,
STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX,
SORTL, ERDAT, UPDAT, BBBNR, BBSNR, BUBKZ
FROM TGTSAPS4I.dbo.KNA1
--WHERE ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_LFA1_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   VIEW [dbo].[MatchReviewInput_LFA1_SAPS4I]
AS
SELECT
LTRIM(RTRIM(REPLACE(REPLACE(LIFNR,'-',''),'_',''))) AS LIFNR,
LTRIM(RTRIM(REPLACE(REPLACE(KUNNR,'-',''),'_',''))) AS KUNNR,
KTOKK, NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1,
STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1,
TELFX, SORTL, ERDAT, UPDAT, BBBNR, BBSNR, BUBKZ
FROM TGTSAPS4I.dbo.LFA1
--WHERE ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_Taxes_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE     view [dbo].[MatchReviewInput_BP_Taxes_SAPS4I]

as



select 'SAPS4I_CUST_' + KUNNR AS PrimaryKey, 'SAPS4I_CUST' AS zSource, 'SAPS4I' AS zSystem, 'CUST' AS zType, KUNNR AS PARTNER, LAND1 AS LAND1, ORT01, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5 FROM MatchReviewInput_KNA1_SAPS4I

where ISNULL(STCEG, '') <> ''
OR  ISNULL(STCD1, '') <> ''
OR  ISNULL(STCD2, '') <> ''
OR  ISNULL(STCD3, '') <> ''
OR  ISNULL(STCD4, '') <> ''
OR  ISNULL(STCD5, '') <> ''

union

select 'SAPS4I_SUPP_' + LIFNR AS PrimaryKey, 'SAPS4I_SUPP' AS zSource, 'SAPS4I' AS zSystem, 'SUPP' AS zType, LIFNR AS PARTNER, LAND1 AS LAND1, ORT01, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5 FROM MatchReviewInput_LFA1_SAPS4I

where ISNULL(STCEG, '') <> ''
OR  ISNULL(STCD1, '') <> ''
OR  ISNULL(STCD2, '') <> ''
OR  ISNULL(STCD3, '') <> ''
OR  ISNULL(STCD4, '') <> ''
OR  ISNULL(STCD5, '') <> ''



/*KNAS and LFAS*/
/*
union

select REPLACE(ttKNAS.zSource, '_', '') + '_CUST_' + ttKNAS.KUNNR AS PrimaryKey, REPLACE(ttKNAS.zSource, '_', '') + '_CUST' AS zSource, ttKNAS.zSource AS zSystem, 'CUST' AS zType, ttKNAS.KUNNR AS PARTNER, ttKNAS.LAND1 AS LAND1, MatchReviewInput_KNA1_SAPS4I.ORT01, ttKNAS.STCEG AS TaxNumber FROM TGTSAPS4I.dbo.ttKNAS

inner join ttKNA1_SAPS4I on 'SAPS4I' = ttKNAS.zSource and MatchReviewInput_KNA1_SAPS4I.KUNNR = ttKNAS.KUNNR

where ISNULL(ttKNAS.STCEG, '') <> '' AND LEN(ttKNAS.STCEG) > 3

union

select REPLACE(ttLFAS.zSource, '_', '') + '_SUPP' + ttLFAS.LIFNR AS PrimaryKey, REPLACE(ttLFAS.zSource, '_', '') + '_SUPP' AS zSource, ttLFAS.zSource AS zSystem, 'SUPP' AS zType, ttLFAS.LIFNR AS PARTNER, ttLFAS.LAND1 AS LAND1, MatchReviewInput_LFA1_SAPS4I.ORT01, ttLFAS.STCEG AS TaxNumber FROM TGTSAPS4I.dbo.ttLFAS

inner join ttLFA1_SAPS4I on 'SAPS4I' = ttLFAS.zSource and MatchReviewInput_LFA1_SAPS4I.LIFNR = ttLFAS.LIFNR

where ISNULL(ttLFAS.STCEG, '') <> '' AND LEN(ttLFAS.STCEG) > 3
*/
GO
/****** Object:  View [dbo].[webGMR_Report_CountSplitPoolHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*SplitPool*/

CREATE VIEW [dbo].[webGMR_Report_CountSplitPoolHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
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
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.ZASSOCIATION_GROUP_NUMBER
, ztGMR.zID
, ztGMR.zSubordinate
, COUNT(*) AS [Count]
FROM ztGMR
INNER JOIN xtGMR_Selection 
ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

LEFT OUTER JOIN (
				SELECT ztGMR.zCheckWithinGroup
				, ztGMR.zID
				FROM ztGMR
				WHERE ztGMR.zLeadSubordinate = 1
				AND ztGMR.ZASSOCIATION_GROUP_NUMBER > 0
				) AS zLeadSub

ON ztGMR.zCheckWithinGroup = zLeadSub.zCheckWithinGroup
AND ztGMR.zID = zLeadSub.zID

WHERE xtGMR_Selection.zLeadSubordinate = 1 AND ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
AND ztGMR.ZASSOCIATION_GROUP_NUMBER > 0
AND zLeadSub.zID IS NULL

GROUP BY ztGMR.zID, ztGMR.zCheckWithinGroup, ztGMR.zSubordinate, ztGMR.ZASSOCIATION_GROUP_NUMBER
HAVING COUNT(*) = 1
GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.ZASSOCIATION_GROUP_NUMBER
, ztGMR.zID
, ztGMR.Number
, ztGMR.zLeadSubordinate
, CASE WHEN ztGMR.zID = webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010.zID THEN 1 ELSE zLeadSubordinate END AS zLeadSubordinateNew
FROM ztGMR
INNER JOIN webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010
ON  ztGMR.zCheckWithinGroup = webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010.zCheckWithinGroup
AND ztGMR.ZASSOCIATION_GROUP_NUMBER = webGMR_zLeadSubordinateTo1WhenOneSubordinateUpdSel010.ZASSOCIATION_GROUP_NUMBER
WHERE ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0

GO
/****** Object:  View [dbo].[MatchReviewInput_KNVV_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



 CREATE   VIEW [dbo].[MatchReviewInput_KNVV_SAPS4I]
 AS
 SELECT
 KNVV.KUNNR
,KNVV.VKORG
,KNVV.VTWEG
,KNVV.SPART
,KNVV.ZTERM
,KNVV.INCO1
,KNVV.LIFSD
,KNVV.KDGRP
,KNVV.KTGRD
,KNVV.VWERK
FROM TGTSAPS4I.dbo.KNVV AS KNVV
INNER JOIN TGTSAPS4I.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNVV.KUNNR
--WHERE KNA1.ZACTIVE = 1 AND KNVV.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_LFM1_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


 CREATE     VIEW [dbo].[MatchReviewInput_LFM1_SAPS4I]
 AS
 SELECT
 LFM1.LIFNR
,LFM1.EKORG
,LFM1.WAERS
,LFM1.ZTERM
,LFM1.INCO1
,LFM1.INCO2
,LFM1.EKGRP
 FROM TGTSAPS4I.dbo.LFM1 AS LFM1
INNER JOIN TGTSAPS4I.dbo.LFA1 as LFA1 ON LFA1.LIFNR = LFM1.LIFNR
--WHERE LFA1.ZACTIVE = 1 AND LFM1.ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PurchNSalesOrg_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE     view [dbo].[MatchReviewInput_BP_PurchNSalesOrg_SAPS4I]
as



select 'SAPS4I_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'SAPS4I_CUST' AS zSource
,'SAPS4I' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,VKORG AS VKORG_EKORG
,VTWEG
,SPART
,NULL AS WAERS
,ZTERM
,INCO1
,NULL AS INCO2
,LIFSD
,KDGRP AS KDGRP_EKGRP
,KTGRD
,VWERK
FROM MatchReviewInput_KNVV_SAPS4I
union
select 'SAPS4I_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'SAPS4I_SUPP' AS zSource
, 'SAPS4I' AS zSystem
,'SUPP' AS zType
,LIFNR AS PARTNER
,EKORG AS VKORG_EKORG
,NULL AS SPART
,NULL AS VTWEG
,WAERS
,ZTERM
,INCO1
,INCO2
,NULL AS LIFSD
,EKGRP AS KDGRP_EKGRP
,NULL AS KTGRD
,NULL AS VWERK
FROM MatchReviewInput_LFM1_SAPS4I
GO
/****** Object:  View [dbo].[webGMR_SelectionDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_SelectionDcv]
AS
SELECT xtGMR_Selection.zCheckWithinGroup
,CASE WHEN zRunProcess = 'Initial' AND WfStatus = 11 THEN 0 WHEN zRunProcess = 'Initial' THEN 1 ELSE 2 END AS boaCtlExecuteInitialInsert
,CASE WHEN zRunProcess = 'Delta' AND WfStatus = 11 THEN 0 WHEN zRunProcess = 'Delta' AND ISNULL(zComparezCheckWithinGroup, '') <> '' THEN 1 ELSE 2 END AS boaCtlExecuteDeltaInsert

,CASE WHEN ISNULL(zHierarchyLevel01Table, '') <> '' THEN 1 ELSE 0 END AS boaCtlSecurityRoleAssignments


FROM xtGMR_Selection INNER JOIN webxtGMR_SelectionHor
ON xtGMR_Selection.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_GeneralData_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE     view [dbo].[MatchReviewInput_BP_GeneralData_SAPS4I]

as



select 'SAPS4I_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey, 'SAPS4I_CUST' AS zSource,  

'SAPS4I' zSystem, 'CUST' AS zType, KUNNR AS PARTNER, LIFNR AS FK_PARTNER, KTOKD AS BU_Group,  

NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX, SORTL,ERDAT,UPDAT

   FROM MatchReviewInput_KNA1_SAPS4I

union

select 'SAPS4I_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey, 'SAPS4I_SUPP' AS zSource,  

'SAPS4I' AS zSystem, 'SUPP' AS zType, LIFNR AS PARTNER, KUNNR AS FK_PARTNER, KTOKK AS BU_Group,  

NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX, SORTL,ERDAT,UPDAT

   FROM MatchReviewInput_LFA1_SAPS4I


GO
/****** Object:  View [dbo].[MatchReviewInput_KNA1_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE VIEW [dbo].[MatchReviewInput_KNA1_IDS900]
AS
SELECT
LTRIM(RTRIM(REPLACE(REPLACE(KUNNR,'-',''),'_',''))) AS KUNNR,
LTRIM(RTRIM(REPLACE(REPLACE(LIFNR,'-',''),'_',''))) AS LIFNR,
KTOKD,
NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1,
STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX,
SORTL, ERDAT, UPDAT, BBBNR, BBSNR, BUBKZ
FROM srcSAPECCIDS900.dbo.KNA1
WHERE MANDT = '900'
--WHERE ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_LFA1_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE VIEW [dbo].[MatchReviewInput_LFA1_IDS900]
AS
SELECT
LTRIM(RTRIM(REPLACE(REPLACE(LIFNR,'-',''),'_',''))) AS LIFNR,
LTRIM(RTRIM(REPLACE(REPLACE(KUNNR,'-',''),'_',''))) AS KUNNR,
KTOKK, NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1,
STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1,
TELFX, SORTL, ERDAT, UPDAT, BBBNR, BBSNR, BUBKZ
FROM srcSAPECCIDS900.dbo.LFA1
WHERE MANDT = '900'
--WHERE ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PrimaryKeys]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[MatchReviewInput_BP_PrimaryKeys]
AS

-- Author:		John Furzeman
-- Date:		Feb 2025
-- Description: Collation Primary Keys for each deployment

-- Date:		17 Mar 2026
-- Description: DeploymentID no longer being maintained in Deployment XREF so take from ztDeployment


    SELECT DISTINCT
	       'SAPS4I' + '_CUST_' + d.KUNNR as PrimaryKey,
           'SAPS4I' + '_CUST' as zSource,
	       'SAPS4I' as zSystem,
	       'CUST' as zType,
	       KUNNR as Number,
	       '' AS MatchScenario,
		   '' AS DeploymentID, --z.DeploymentID,
		   '' AS DeploymentName --d.DeploymentName
	FROM MatchReviewInput_KNA1_SAPS4I d
	--LEFT JOIN ztDeployment z on z.DeploymentName = d.DeploymentName 
	--WHERE zRelevant = 1 and Active = 1

	UNION

	SELECT DISTINCT
	       'SAPS4I' + '_SUPP_' + d.LIFNR as PrimaryKey,
           'SAPS4I' + '_SUPP' as zSource,
	       'SAPS4I' as zSystem,
	       'SUPP' as zType,
	       LIFNR as Number,
	       '' AS MatchScenario,
		   '' AS DeploymentID, --z.DeploymentID,
		   '' AS DeploymentName --d.DeploymentName
	FROM MatchReviewInput_LFA1_SAPS4I d
	--LEFT JOIN ztDeployment z on z.DeploymentName = d.DeploymentName 
    --WHERE zRelevant = 1 and Active = 1

	-- JFu 20 Aug 2025: Add primary keys for DUNS input (zViewOnlySystem)

	UNION

	SELECT DISTINCT PrimaryKey,
           tt.zSystem + '_' + zType as zSource,
	       tt.zSystem,
	       zType,
	       [PARTNER] as Number,
	       '' AS MatchScenario,
		   NULL as DeploymentID,
		   NULL as DeploymentName
	FROM MatchReviewInput_BP_GeneralData_SAPS4I tt
	INNER JOIN xtGMR_Selection x ON x.zViewOnlySystem = tt.zSystem
	WHERE zReviewType LIKE 'BP%'

	-- JFu 20 Nov 2025: ...and S/4 production input (zMasterSystem)

    UNION

	SELECT DISTINCT PrimaryKey,
           tt.zSystem + '_' + zType as zSource,
	       tt.zSystem,
	       zType,
	       [PARTNER] as Number,
	       '' AS MatchScenario,
		   'W00' as DeploymentID,
		   'S4HANA' as DeploymentName
	FROM MatchReviewInput_BP_GeneralData_SAPS4I tt
	INNER JOIN xtGMR_Selection x ON x.zMasterSystem = tt.zSystem
	WHERE zReviewType LIKE 'BP%'

	UNION

    SELECT DISTINCT
	       'IDS900' + '_CUST_' + d.KUNNR as PrimaryKey,
           'IDS900' + '_CUST' as zSource,
	       'IDS900' as zSystem,
	       'CUST' as zType,
	       KUNNR as Number,
	       '' AS MatchScenario,
		   '' AS DeploymentID, --z.DeploymentID,
		   '' AS DeploymentName --d.DeploymentName
	FROM MatchReviewInput_KNA1_IDS900 d
	--LEFT JOIN ztDeployment z on z.DeploymentName = d.DeploymentName 
	--WHERE zRelevant = 1 and Active = 1

	UNION

	SELECT DISTINCT
	       'IDS900' + '_SUPP_' + d.LIFNR as PrimaryKey,
           'IDS900' + '_SUPP' as zSource,
	       'IDS900' as zSystem,
	       'SUPP' as zType,
	       LIFNR as Number,
	       '' AS MatchScenario,
		   '' AS DeploymentID, --z.DeploymentID,
		   '' AS DeploymentName --d.DeploymentName
	FROM MatchReviewInput_LFA1_IDS900 d
	--LEFT JOIN ztDeployment z on z.DeploymentName = d.DeploymentName 
    --WHERE zRelevant = 1 and Active = 1

	-- JFu 20 Aug 2025: Add primary keys for DUNS input (zViewOnlySystem)


GO
/****** Object:  View [dbo].[webGMR_ReportOverviewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_ReportOverviewHor]
AS
  SELECT dbo.xtGMR_Reports.ID,
         dbo.xtGMR_Reports.Priority,
         dbo.xtGMR_Reports.ReportName,
         dbo.webxtGMR_SelectionHor.zSystem,
         dbo.webxtGMR_SelectionHor.Comment,
         'Report' AS Report,
         dbo.xtGMR_Reports.PageIDOfReport,
         dbo.webxtGMR_SelectionHor.zCheckWithinGroup
  FROM   dbo.xtGMR_Reports
         CROSS JOIN dbo.webxtGMR_SelectionHor 
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_EarliestDeployment]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[MatchReviewInput_BP_EarliestDeployment]
AS
SELECT zSource, zSystem, zType, Number, DeploymentID, DeploymentName, [Priority]
FROM (
	SELECT P.zSource
	      ,P.zSystem
		  ,P.zType
		  ,P.Number
	      ,D.DeploymentID
	      ,P.DeploymentName
		  -- JFu 8 Apr 2026 - overwrite priority of completed deployments to be last
		  ,CASE WHEN D.DeploymentStatus = 2 THEN 1000 ELSE D.[Priority] END as Priority
		  ,ROW_NUMBER() OVER (PARTITION BY P.PrimaryKey 
		                      ORDER BY CASE WHEN D.DeploymentStatus = 2 THEN 1000 ELSE D.[Priority] END
							 ) as rownum
	  FROM MatchReviewInput_BP_PrimaryKeys P
	  INNER JOIN ztDeployment D on D.DeploymentName = P.DeploymentName
	  -- TEST RECORD
	  -- WHERE zSystem = 'PR3300' AND zType = 'SUPP' AND Number = '5100442818'
) x
WHERE rownum = 1

GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
, ztGMR.zSubordinate
, COUNT(*) AS [Count]
FROM ztGMR
INNER JOIN xtGMR_Selection 
ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
LEFT OUTER JOIN (
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
FROM ztGMR
WHERE ztGMR.zLeadSubordinate = 1
AND ztGMR.zSplit = 1 AND ztGMR.zReadyForReview = 0
) AS zLeadSub
ON ztGMR.zCheckWithinGroup = zLeadSub.zCheckWithinGroup
AND ztGMR.zID = zLeadSub.zID
WHERE xtGMR_Selection.zLeadSubordinate = 1 AND ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
AND ztGMR.zSplit = 1 AND ztGMR.zReadyForReview = 0
AND zLeadSub.zID IS NULL
GROUP BY ztGMR.zID, ztGMR.zCheckWithinGroup, ztGMR.zSubordinate
HAVING COUNT(*) = 1
GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



create VIEW [dbo].[webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
, ztGMR.Number
, ztGMR.zLeadSubordinate
, 1 AS zLeadSubordinateNew
FROM ztGMR
INNER JOIN webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010
ON  ztGMR.zCheckWithinGroup = webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010.zCheckWithinGroup
AND ztGMR.zID = webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010.zID
--AND ztGMR.zType = webGMR_zLeadSubordinateTo1WhenOneSubordinateSplitUpdSel010.zType
WHERE ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*AllOpenGroups*/

CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                          AND ( dbo.ztGMR.zRejected = 1 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
             ELSE 0
           END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[MatchReviewInput_KNVP_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[MatchReviewInput_KNVP_SAPS4I]
AS
SELECT
 KNVP.KUNNR
,KNVP.VKORG
,KNVP.VTWEG
,KNVP.SPART
,KNVP.PARVW
,KNVP.PARZA
FROM TGTSAPS4I.dbo.KNVP AS KNVP
INNER JOIN TGTSAPS4I.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNVP.KUNNR
--WHERE KNA1.ZACTIVE = 1 AND KNVP.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_WYT3_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[MatchReviewInput_WYT3_SAPS4I]
AS
SELECT
 WYT3.LIFNR
,WYT3.EKORG
,WYT3.LTSNR
,WYT3.WERKS
,WYT3.PARVW
,WYT3.PARZA
FROM TGTSAPS4I.dbo.WYT3 AS WYT3
INNER JOIN TGTSAPS4I.dbo.LFA1 AS LFA1 ON LFA1.LIFNR = WYT3.LIFNR
--WHERE LFA1.ZACTIVE = 1 AND WYT3.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PartnerFunctions_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   view [dbo].[MatchReviewInput_BP_PartnerFunctions_SAPS4I]
as



select 'SAPS4I_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'SAPS4I_CUST' AS zSource
,'SAPS4I' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,VKORG AS KNVP_WYT3_VKORG_EKORG
,VTWEG AS KNVP_WYT3_VTWEG
,NULL AS KNVP_WYT3_LTSNR
,SPART AS KNVP_WYT3_SPART
,NULL AS KNVP_WYT3_WERKS
,PARVW AS KNVP_WYT3_PARVW
,PARZA AS KNVP_WYT3_PARZA
FROM MatchReviewInput_KNVP_SAPS4I

union

select 'SAPS4I_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'SAPS4I_SUPP' AS zSource
, 'SAPS4I' AS zSystem
, 'SUPP' AS zType
,LIFNR AS PARTNER
,EKORG AS KNVP_WYT3_VKORG_EKORG
,NULL AS KNVP_WYT3_VTWEG
,LTSNR AS KNVP_WYT3_LTSNR
,NULL AS KNVP_WYT3_SPART
,WERKS AS KNVP_WYT3_WERKS
,PARVW AS KNVP_WYT3_PARVW
,PARZA AS KNVP_WYT3_PARZA
FROM MatchReviewInput_WYT3_SAPS4I

GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedMaster_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountConfirmedMaster_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedMaster_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedMaster_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedSubordinate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountConfirmedSubordinate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedSubordinate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedSubordinate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedDuplicate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountConfirmedDuplicate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedDuplicate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedDuplicate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewMaster_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewMaster_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewSubordinate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewSubordinate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewDuplicate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewDuplicate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedMaster_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountSelectedMaster_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedSubordinate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountSelectedSubordinate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedDuplicate_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountSelectedDuplicate_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroupsRecordsNotIdentified_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroupsRecordsNotIdentified_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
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
             END) AS Count
FROM   dbo.ztGMR
WHERE zMaster = 0 AND zSubordinate = 0 AND zDuplicate = 0
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllGroupsRecordsInGroups_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAllGroupsRecordsInGroups_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSplitPool_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountSplitPool_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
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
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSingleRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountSingleRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( ( ASSOCIATION_GROUP_NUMBER IS NULL
                         OR ASSOCIATION_GROUP_NUMBER = 0 )
                      AND ( zSplit = 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountOverviewAllHor010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountOverviewAllHor010]
AS
SELECT 010 AS OrderBy, 'Total Records' AS Title, NULL AS Description, zType, zSystem, zCheckWithinGroup, COUNT(*) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 020 AS OrderBy, 'Records in Groups' AS Title, NULL AS Description, zType, zSystem, zCheckWithinGroup, SUM(Count) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountAllGroupsRecordsInGroups_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 021 AS OrderBy, 'Records in Groups' AS Title, 'Not Identified' AS Description, zType, zSystem, zCheckWithinGroup, SUM(Count) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountAllOpenGroupsRecordsNotIdentified_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 031 AS OrderBy, 'Records in Groups' AS Title, 'Selected Masters' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountSelectedMaster_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 032 AS OrderBy, 'Records in Groups' AS Title, 'Submitted Masters' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountReadyForReviewMaster_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 033 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Masters (Manually)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountConfirmedMaster_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 034 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Masters (Automatically)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountAutoConfirmedMaster_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 041 AS OrderBy, 'Records in Groups' AS Title, 'Selected Subordinates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountSelectedSubordinate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 042 AS OrderBy, 'Records in Groups' AS Title, 'Submitted Subordinates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountReadyForReviewSubordinate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 043 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Subordinates (Manually)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountConfirmedSubordinate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 044 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Subordinates (Automatically)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountAutoConfirmedSubordinate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 051 AS OrderBy, 'Records in Groups' AS Title, 'Selected Duplicates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountSelectedDuplicate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 052 AS OrderBy, 'Records in Groups' AS Title, 'Submitted Duplicates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountReadyForReviewDuplicate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 053 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Duplicates (Manually)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountConfirmedDuplicate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 054 AS OrderBy, 'Records in Groups' AS Title, 'Confirmed Duplicates (Automatically)' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, NULL AS Count, SUM(Count) AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountAutoConfirmedDuplicate_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 060 AS OrderBy, 'Records' AS Title, 'Split Pool' AS Description, zType, zSystem, zCheckWithinGroup, SUM(Count) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountSplitPool_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
UNION ALL
SELECT 070 AS OrderBy, 'Records' AS Title, 'Single Records (not matched)' AS Description, zType, zSystem, zCheckWithinGroup, SUM(Count) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM [WRKMATCHREVIEW].[dbo].[webGMR_Report_CountSingleRecords_zTypeHor] GROUP BY zType, zSystem, zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_Report_CountAssignedGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*AssignedGroup*/

CREATE VIEW [dbo].[webGMR_Report_CountAssignedGroupsHor]
AS


SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )

			   /*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
                      --AND ( dbo.ztGMR.zReadyForReview = 0 )
					  AND ((dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND zReadyForReview = 0) OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0))

                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

/*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
INNER JOIN dbo.xtGMR_Selection ON dbo.ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Status_zLeadSubordinateNotSetUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Status_zLeadSubordinateNotSetUpdSel010]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
, ztGMR.ZASSOCIATION_GROUP_NUMBER
, ztGMR.zSubordinate
, COUNT(*) AS [Count]
FROM ztGMR
INNER JOIN xtGMR_Selection 
ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

LEFT OUTER JOIN (
				SELECT ztGMR.zCheckWithinGroup
				, ztGMR.zID
				FROM ztGMR
				WHERE ztGMR.zLeadSubordinate = 1
				AND ztGMR.ZASSOCIATION_GROUP_NUMBER > 0
				) AS zLeadSub

ON ztGMR.zCheckWithinGroup = zLeadSub.zCheckWithinGroup
AND ztGMR.zID = zLeadSub.zID

WHERE xtGMR_Selection.zLeadSubordinate = 1 AND ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
AND ztGMR.ZASSOCIATION_GROUP_NUMBER > 0
AND zLeadSub.zID IS NULL

GROUP BY ztGMR.zID, ztGMR.zCheckWithinGroup, ztGMR.zSubordinate, ztGMR.ZASSOCIATION_GROUP_NUMBER
HAVING COUNT(*) > 1
GO
/****** Object:  View [dbo].[webGMR_Status_zLeadSubordinateNotSetUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Status_zLeadSubordinateNotSetUpdSel]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.ZASSOCIATION_GROUP_NUMBER
, ztGMR.zID
, ztGMR.Number 
, ztGMR.Status
, CASE WHEN ztGMR.zID = webGMR_Status_zLeadSubordinateNotSetUpdSel010.zID THEN 'CranSoft.Status.Yellowlight' ELSE Status END AS StatusNew
FROM ztGMR
INNER JOIN webGMR_Status_zLeadSubordinateNotSetUpdSel010
ON  ztGMR.zCheckWithinGroup = webGMR_Status_zLeadSubordinateNotSetUpdSel010.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = webGMR_Status_zLeadSubordinateNotSetUpdSel010.zASSOCIATION_GROUP_NUMBER
WHERE ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
GO
/****** Object:  View [dbo].[MatchReviewInput_KNB1_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[MatchReviewInput_KNB1_IDS900]
AS
SELECT
 KNB1.KUNNR
,KNB1.BUKRS
,KNB1.ZUAWA
,KNB1.SPERR
,KNB1.LOEVM
,KNB1.AKONT
--,KNB1.BEGRU
,KNB1.ALTKN
,KNB1.ZTERM
FROM srcSAPECCIDS900.dbo.KNB1 AS KNB1
INNER JOIN srcSAPECCIDS900.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNB1.KUNNR
WHERE KNB1.SPERR <> 'X' AND KNB1.LOEVM <> 'X'
AND KNB1.MANDT = '900'
--AND KNA1.ZACTIVE = 1 AND KNB1.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_LFB1_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[MatchReviewInput_LFB1_IDS900]
AS
SELECT
 LFB1.LIFNR
,LFB1.BUKRS
,LFB1.ZUAWA
,LFB1.SPERR
,LFB1.LOEVM
,LFB1.AKONT
--,LFB1.BEGRU
,LFB1.ALTKN
,LFB1.ZTERM
FROM srcSAPECCIDS900.dbo.LFB1 AS LFB1
INNER JOIN srcSAPECCIDS900.dbo.LFA1 AS LFA1 ON LFA1.LIFNR = LFB1.LIFNR
WHERE LFB1.SPERR <> 'X' AND LFB1.LOEVM <> 'X'
AND LFB1.MANDT = '900'
--AND LFA1.ZACTIVE = 1 AND LFB1.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_CompanyCode_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE     view [dbo].[MatchReviewInput_BP_CompanyCode_IDS900]
as



select 'IDS900_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'IDS900_CUST' AS zSource
,'IDS900' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,BUKRS
,ZUAWA
,SPERR
,LOEVM
,AKONT
,NULL AS BEGRU
,ALTKN
,ZTERM
FROM MatchReviewInput_KNB1_IDS900

union

select 'IDS900_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'IDS900_SUPP' AS zSource
, 'IDS900' AS zSystem
, 'SUPP' AS zType
,LIFNR AS PARTNER
,BUKRS
,ZUAWA
,SPERR
,LOEVM
,AKONT
,NULL AS BEGRU
,ALTKN
,ZTERM
FROM MatchReviewInput_LFB1_IDS900

GO
/****** Object:  View [dbo].[webGMR_Report_CountOverviewAllHor020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
  CREATE VIEW [dbo].[webGMR_Report_CountOverviewAllHor020]
  AS 
  SELECT * FROM webGMR_Report_CountOverviewAllHor010
  UNION ALL
  SELECT 030 AS OrderBy, 'Records in Groups' AS Title, 'Masters' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, SUM(CountDetail) AS Count, NULL AS CountDetail
  FROM webGMR_Report_CountOverviewAllHor010 WHERE OrderBy >= 31 AND OrderBy <= 34 GROUP BY zType, zSystem, zCheckWithinGroup
  UNION ALL
  SELECT 040 AS OrderBy, 'Records in Groups' AS Title, 'Subordinates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, SUM(CountDetail) AS Count, NULL AS CountDetail
  FROM webGMR_Report_CountOverviewAllHor010 WHERE OrderBy >= 41 AND OrderBy <= 44 GROUP BY zType, zSystem, zCheckWithinGroup
  UNION ALL
  SELECT 050 AS OrderBy, 'Records in Groups' AS Title, 'Duplicates' AS Description, zType, zSystem, zCheckWithinGroup, NULL AS TotalCount, SUM(CountDetail) AS Count, NULL AS CountDetail
  FROM webGMR_Report_CountOverviewAllHor010 WHERE OrderBy >= 51 AND OrderBy <= 54 GROUP BY zType, zSystem, zCheckWithinGroup
  
GO
/****** Object:  View [dbo].[webGMR_Report_CountRejectedGroupsRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountRejectedGroupsRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE  VIEW [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel010]
/*view for updating then the table ztGMR for the cluster columns*/
AS
/*Gives out which zASSOCIATION_GROUP_NUMBER belongs to which defined Cluster to know who is going to be the Reviewer, DoubleChecker, Validator, Validator2, Validator3, Approver, PowerUser of it*/
/*20250924: removed MatchScenario as not a critical column */
SELECT 
ztClusterConfig.zCheckWithinGroup
--, ztClusterConfig.MatchScenario
, ztClusterConfig.Cluster
, ztGMR.ZASSOCIATION_GROUP_NUMBER
--, ztGMR.ClusterReviewerGroup
, CASE WHEN ztClusterConfig.ClusterReviewerGroup = ztGMR.zHierarchyLevel02 THEN ztGMR.zHierarchyLevel02 ELSE 'NoCluster' END AS zHierarchyLevel02
, ztClusterConfig.Reviewer
, ztClusterConfig.DoubleChecker
, ztClusterConfig.Validator
, ztClusterConfig.Validator2
, ztClusterConfig.Validator3
, ztClusterConfig.Approver
, ztClusterConfig.PowerUser 
FROM ztClusterConfig
INNER JOIN ztGMR
ON ztClusterConfig.zCheckWithinGroup = ztGMR.zCheckWithinGroup
AND ztClusterConfig.ClusterReviewerGroup = ztGMR.zHierarchyLevel02
--AND ztClusterConfig.MatchScenario = ztGMR.zAttribute17
--WHERE ztClusterConfig.zCheckWithinGroup IN (410, 420)


GO
/****** Object:  View [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE  VIEW [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel020]
AS
/*Gives out which zASSOCIATION_GROUP_NUMBER belongs to which defined Cluster to know who is going to be the Reviewer, DoubleChecker, Validator, Validator2, Validator3, Approver, PowerUser of it*/
/*20250924: removed MatchScenario as not a critical column */
SELECT 
ztGMR.zCheckWithinGroup
--, ztGMR.Attribute17
, ztGMR.Cluster
, ztGMR.ZASSOCIATION_GROUP_NUMBER
--, ztGMR.ClusterReviewerGroup
, 'NoCluster' AS zHierarchyLevel02
, CAST(NULL AS NVARCHAR(50)) AS Reviewer
, CAST(NULL AS NVARCHAR(50)) AS DoubleChecker
, CAST(NULL AS NVARCHAR(50)) AS Validator
, CAST(NULL AS NVARCHAR(50)) AS Validator2
, CAST(NULL AS NVARCHAR(50)) AS Validator3
, CAST(NULL AS NVARCHAR(50)) AS Approver
, CAST(NULL AS NVARCHAR(50)) AS PowerUser 
FROM ztGMR

LEFT OUTER JOIN ztClusterConfig
ON ztClusterConfig.zCheckWithinGroup = ztGMR.zCheckWithinGroup
AND ztClusterConfig.ClusterReviewerGroup = ztGMR.zHierarchyLevel02
--AND ztClusterConfig.MatchScenario = ztGMR.zAttribute17
WHERE 
--ztGMR.zCheckWithinGroup IN (410, 420)
--AND 
ztClusterConfig.zCheckWithinGroup IS NULL


GO
/****** Object:  View [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE  VIEW [dbo].[webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel]
AS
SELECT zCheckWithinGroup,Cluster, ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel02, Reviewer, DoubleChecker, Validator, Validator2, Validator3, Approver, PowerUser FROM webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel010
UNION
SELECT zCheckWithinGroup,Cluster, ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel02, Reviewer, DoubleChecker, Validator, Validator2, Validator3, Approver, PowerUser FROM webGMR_zASSOCIATION_GROUP_NUMBER_ClusterDefinitionHierarchyLevel02UpdSel020
GO
/****** Object:  View [dbo].[webGMR_Report_CountOverviewAllHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
  CREATE VIEW [dbo].[webGMR_Report_CountOverviewAllHor]
  AS
  SELECT * FROM webGMR_Report_CountOverviewAllHor020
  UNION ALL
  SELECT 022 AS OrderBy, 'Records in Groups' AS Title, 'Identified' AS Description, zType, zSystem, zCheckWithinGroup, SUM(Count) AS TotalCount, NULL AS Count, NULL AS CountDetail
  FROM webGMR_Report_CountOverviewAllHor020 WHERE OrderBy IN (030, 040, 050) GROUP BY zType, zSystem, zCheckWithinGroup
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_Taxes_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE     view [dbo].[MatchReviewInput_BP_Taxes_IDS900]

as



select 'IDS900_CUST_' + KUNNR AS PrimaryKey, 'IDS900_CUST' AS zSource, 'IDS900' AS zSystem, 'CUST' AS zType, KUNNR AS PARTNER, LAND1 AS LAND1, ORT01, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5 FROM MatchReviewInput_KNA1_IDS900

where ISNULL(STCEG, '') <> ''
OR  ISNULL(STCD1, '') <> ''
OR  ISNULL(STCD2, '') <> ''
OR  ISNULL(STCD3, '') <> ''
OR  ISNULL(STCD4, '') <> ''
OR  ISNULL(STCD5, '') <> ''

union

select 'IDS900_SUPP_' + LIFNR AS PrimaryKey, 'IDS900_SUPP' AS zSource, 'IDS900' AS zSystem, 'SUPP' AS zType, LIFNR AS PARTNER, LAND1 AS LAND1, ORT01, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5 FROM MatchReviewInput_LFA1_IDS900

where ISNULL(STCEG, '') <> ''
OR  ISNULL(STCD1, '') <> ''
OR  ISNULL(STCD2, '') <> ''
OR  ISNULL(STCD3, '') <> ''
OR  ISNULL(STCD4, '') <> ''
OR  ISNULL(STCD5, '') <> ''



/*KNAS and LFAS*/
/*
union

select REPLACE(ttKNAS.zSource, '_', '') + '_CUST_' + ttKNAS.KUNNR AS PrimaryKey, REPLACE(ttKNAS.zSource, '_', '') + '_CUST' AS zSource, ttKNAS.zSource AS zSystem, 'CUST' AS zType, ttKNAS.KUNNR AS PARTNER, ttKNAS.LAND1 AS LAND1, MatchReviewInput_KNA1_IDS900.ORT01, ttKNAS.STCEG AS TaxNumber FROM srcSAPECCIDS900.dbo.ttKNAS

inner join ttKNA1_IDS900 on 'IDS900' = ttKNAS.zSource and MatchReviewInput_KNA1_IDS900.KUNNR = ttKNAS.KUNNR

where ISNULL(ttKNAS.STCEG, '') <> '' AND LEN(ttKNAS.STCEG) > 3

union

select REPLACE(ttLFAS.zSource, '_', '') + '_SUPP' + ttLFAS.LIFNR AS PrimaryKey, REPLACE(ttLFAS.zSource, '_', '') + '_SUPP' AS zSource, ttLFAS.zSource AS zSystem, 'SUPP' AS zType, ttLFAS.LIFNR AS PARTNER, ttLFAS.LAND1 AS LAND1, MatchReviewInput_LFA1_IDS900.ORT01, ttLFAS.STCEG AS TaxNumber FROM srcSAPECCIDS900.dbo.ttLFAS

inner join ttLFA1_IDS900 on 'IDS900' = ttLFAS.zSource and MatchReviewInput_LFA1_IDS900.LIFNR = ttLFAS.LIFNR

where ISNULL(ttLFAS.STCEG, '') <> '' AND LEN(ttLFAS.STCEG) > 3
*/
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedGroupsRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedGroupsRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webClusterGroupUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE VIEW [dbo].[webClusterGroupUserIDSel]
  AS
  SELECT DISTINCT zCheckWithinGroup, email, email AS UserID, GroupName FROM ztMatchReviewUserGroup
  WHERE GroupName like '%X030_GMR%'
  
GO
/****** Object:  View [dbo].[webClusterReviewerUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



  
  CREATE VIEW [dbo].[webClusterReviewerUserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.ReviewerRoleID
GO
/****** Object:  View [dbo].[webClusterValidatorUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE VIEW [dbo].[webClusterValidatorUserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.ValidatorRoleID
GO
/****** Object:  View [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
, ztGMR.zSubordinate
, COUNT(*) AS [Count]
FROM ztGMR
INNER JOIN xtGMR_Selection 
ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
LEFT OUTER JOIN (
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
FROM ztGMR
WHERE ztGMR.zLeadSubordinate = 1
AND ztGMR.zSplit = 1 AND ztGMR.zReadyForReview = 0
) AS zLeadSub
ON ztGMR.zCheckWithinGroup = zLeadSub.zCheckWithinGroup
AND ztGMR.zID = zLeadSub.zID
WHERE xtGMR_Selection.zLeadSubordinate = 1 AND ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0
AND ztGMR.zSplit = 1 AND ztGMR.zReadyForReview = 0
AND zLeadSub.zID IS NULL
GROUP BY ztGMR.zID, ztGMR.zCheckWithinGroup, ztGMR.zSubordinate
HAVING COUNT(*) > 1
GO
/****** Object:  View [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Status_zLeadSubordinateNotSetSplitUpdSel]
AS
SELECT ztGMR.zCheckWithinGroup
, ztGMR.zID
, ztGMR.Number
, ztGMR.Status
, 'CranSoft.Status.Yellowlight' AS StatusNew
FROM ztGMR
INNER JOIN webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010
ON  ztGMR.zCheckWithinGroup = webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010.zCheckWithinGroup
AND ztGMR.zID = webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010.zID
--AND ztGMR.zType = webGMR_Status_zLeadSubordinateNotSetSplitUpdSel010.zType
WHERE ztGMR.zSubordinate = 1 AND ztGMR.zLeadSubordinate = 0

GO
/****** Object:  View [dbo].[webClusterWorkflowUserID_InsSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webClusterWorkflowUserID_InsSel]
AS

-- Author:		John Furzeman
-- Date:		19 Jan 2026
-- Description: Expand cluster config to see Users for each role

SELECT c.zCheckWithinGroup, Cluster, 'Reviewer' as Role, u.GroupName as SecurityRole, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.ReviewerRoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'DoubleChecker' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.DoubleCheckerRoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'Validator' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.ValidatorRoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'Validator2' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.Validator2RoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'Validator3' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.Validator3RoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'Approver' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.ApproverRoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'PowerUser' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = c.PowerUserRoleID

UNION

SELECT c.zCheckWithinGroup, Cluster, 'Admin' as Role, u.GroupName, u.UserID
FROM ztClusterConfig c
INNER JOIN webClusterGroupUserIDSel u ON u.GroupName = 'X030_GMR_All'
GO
/****** Object:  View [dbo].[webGMR_BPDD_zTypeBP_SingleRecordsSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_BPDD_zTypeBP_SingleRecordsSel]
AS
SELECT ztGMR_SingleRecords.zSource, ztGMR_SingleRecords.zSystem, ztGMR_SingleRecords.zType, ztGMR_SingleRecords.zCheckWithinGroup, ztGMR_SingleRecords.Number, ztGMR_SingleRecords.zNumber, ztGMR_SingleRecords.zID, xtGMR_Selection.zReviewType, ztGMR_SingleRecords.[Status], ASSOCIATION_GROUP_NUMBER, zASSOCIATION_GROUP_NUMBER
FROM   dbo.ztGMR_SingleRecords 
INNER JOIN dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR_SingleRecords.zCheckWithinGroup
WHERE  xtGMR_Selection.zReviewType = 'BPDD'
AND zType = 'BP'
GO
/****** Object:  View [dbo].[webGMR_BPDD_BPRelatedCustomerSupplier_SingleRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create VIEW [dbo].[webGMR_BPDD_BPRelatedCustomerSupplier_SingleRecordsHor] 
AS 
  SELECT DISTINCT dbo.ztGMR_SingleRecords.Status,
                  dbo.ztGMR_SingleRecords.zCheckWithinGroup,
                  dbo.ztGMR_SingleRecords.zSystem,
                  dbo.ztGMR_SingleRecords.zType,
                  dbo.ztGMR_SingleRecords.zReviewType,
                  dbo.ztGMR_SingleRecords.zSource,
                  dbo.ztGMR_SingleRecords.zNumber,
                  dbo.ztGMR_SingleRecords.Number,
                  dbo.ztGMR_SingleRecords.zID,
                  dbo.ztGMR_SingleRecords.FlagAttribute01,
                  dbo.ztGMR_SingleRecords.zAttribute01,
                  dbo.ztGMR_SingleRecords.FlagAttribute02,
                  dbo.ztGMR_SingleRecords.zAttribute02,
                  dbo.ztGMR_SingleRecords.FlagAttribute03,
                  dbo.ztGMR_SingleRecords.zAttribute03,
                  dbo.ztGMR_SingleRecords.FlagAttribute04,
                  dbo.ztGMR_SingleRecords.zAttribute04,
                  dbo.ztGMR_SingleRecords.FlagAttribute05,
                  dbo.ztGMR_SingleRecords.zAttribute05,
                  dbo.ztGMR_SingleRecords.FlagAttribute06,
                  dbo.ztGMR_SingleRecords.zAttribute06,
                  dbo.ztGMR_SingleRecords.FlagAttribute07,
                  dbo.ztGMR_SingleRecords.zAttribute07,
                  dbo.ztGMR_SingleRecords.FlagAttribute08,
                  dbo.ztGMR_SingleRecords.zAttribute08,
                  dbo.ztGMR_SingleRecords.FlagAttribute09,
                  dbo.ztGMR_SingleRecords.zAttribute09,
                  dbo.ztGMR_SingleRecords.FlagAttribute10,
                  dbo.ztGMR_SingleRecords.zAttribute10,
                  dbo.ztGMR_SingleRecords.FlagAttribute11,
                  dbo.ztGMR_SingleRecords.zAttribute11,
                  dbo.ztGMR_SingleRecords.FlagAttribute12,
                  dbo.ztGMR_SingleRecords.zAttribute12,
                  dbo.ztGMR_SingleRecords.FlagAttribute13,
                  dbo.ztGMR_SingleRecords.zAttribute13,
                  dbo.ztGMR_SingleRecords.FlagAttribute14,
                  dbo.ztGMR_SingleRecords.zAttribute14,
                  dbo.ztGMR_SingleRecords.FlagAttribute15,
                  dbo.ztGMR_SingleRecords.zAttribute15,
                  dbo.ztGMR_SingleRecords.FlagAttribute16,
                  dbo.ztGMR_SingleRecords.zAttribute16,
                  dbo.ztGMR_SingleRecords.FlagAttribute17,
                  dbo.ztGMR_SingleRecords.zAttribute17,
                  dbo.ztGMR_SingleRecords.FlagAttribute18,
                  dbo.ztGMR_SingleRecords.zAttribute18,
                  dbo.ztGMR_SingleRecords.FlagAttribute19,
                  dbo.ztGMR_SingleRecords.zAttribute19,
                  dbo.ztGMR_SingleRecords.FlagAttribute20,
                  dbo.ztGMR_SingleRecords.zAttribute20,
                  dbo.ztGMR_SingleRecords.FlagAttribute21,
                  dbo.ztGMR_SingleRecords.zAttribute21,
                  dbo.ztGMR_SingleRecords.FlagAttribute22,
                  dbo.ztGMR_SingleRecords.zAttribute22,
                  dbo.ztGMR_SingleRecords.FlagAttribute23,
                  dbo.ztGMR_SingleRecords.zAttribute23,
                  dbo.ztGMR_SingleRecords.FlagAttribute24,
                  dbo.ztGMR_SingleRecords.zAttribute24,
                  dbo.ztGMR_SingleRecords.FlagAttribute25,
                  dbo.ztGMR_SingleRecords.zAttribute25,
                  dbo.ztGMR_SingleRecords.FlagAttribute26,
                  dbo.ztGMR_SingleRecords.zAttribute26,
                  dbo.ztGMR_SingleRecords.FlagAttribute27,
                  dbo.ztGMR_SingleRecords.zAttribute27,
                  dbo.ztGMR_SingleRecords.FlagAttribute28,
                  dbo.ztGMR_SingleRecords.zAttribute28,
                  dbo.ztGMR_SingleRecords.FlagAttribute29,
                  dbo.ztGMR_SingleRecords.zAttribute29,
                  dbo.ztGMR_SingleRecords.FlagAttribute30,
                  dbo.ztGMR_SingleRecords.zAttribute30,
                  dbo.ztGMR_SingleRecords.zGroupAttribute01,
                  dbo.ztGMR_SingleRecords.zGroupAttribute02,
                  dbo.ztGMR_SingleRecords.zGroupAttribute03,
                  dbo.ztGMR_SingleRecords.zGroupAttribute04,
                  dbo.ztGMR_SingleRecords.zGroupAttribute05,
                  dbo.ztGMR_SingleRecords.zAssignedTo,
                  dbo.ztGMR_SingleRecords.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR_SingleRecords.BoaStatus,
                  dbo.ztGMR_SingleRecords.zAssignedToOn,
                  dbo.ztGMR_SingleRecords.zReadyForReview,
                  dbo.ztGMR_SingleRecords.zReadyForReviewOn,
                  dbo.ztGMR_SingleRecords.zSplit,
                  dbo.ztGMR_SingleRecords.zConfirmed,
                  dbo.ztGMR_SingleRecords.zConfirmedOn,
                  dbo.ztGMR_SingleRecords.zRejected,
                  dbo.ztGMR_SingleRecords.zRejectedOn,
                  dbo.ztGMR_SingleRecords.zRejectedBy,
                  dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER,
/*Conditional Columns for validations of editable fields*/ 
                  xtGMR_Selection.zAttribute01 AS ValConditionAttribute01,
                  xtGMR_Selection.zAttribute02 AS ValConditionAttribute02,
                  xtGMR_Selection.zAttribute03 AS ValConditionAttribute03,
                  xtGMR_Selection.zAttribute04 AS ValConditionAttribute04,
                  xtGMR_Selection.zAttribute05 AS ValConditionAttribute05,
                  xtGMR_Selection.zAttribute06 AS ValConditionAttribute06,
                  xtGMR_Selection.zAttribute07 AS ValConditionAttribute07,
                  xtGMR_Selection.zAttribute08 AS ValConditionAttribute08,
                  xtGMR_Selection.zAttribute09 AS ValConditionAttribute09,
                  xtGMR_Selection.zAttribute10 AS ValConditionAttribute10,
                  xtGMR_Selection.zAttribute11 AS ValConditionAttribute11,
                  xtGMR_Selection.zAttribute12 AS ValConditionAttribute12,
                  xtGMR_Selection.zAttribute13 AS ValConditionAttribute13,
                  xtGMR_Selection.zAttribute14 AS ValConditionAttribute14,
                  xtGMR_Selection.zAttribute15 AS ValConditionAttribute15,
                  xtGMR_Selection.zAttribute16 AS ValConditionAttribute16,
                  xtGMR_Selection.zAttribute17 AS ValConditionAttribute17,
                  xtGMR_Selection.zAttribute18 AS ValConditionAttribute18,
                  xtGMR_Selection.zAttribute19 AS ValConditionAttribute19,
                  xtGMR_Selection.zAttribute20 AS ValConditionAttribute20,
                  xtGMR_Selection.zAttribute21 AS ValConditionAttribute21,
                  xtGMR_Selection.zAttribute22 AS ValConditionAttribute22,
                  xtGMR_Selection.zAttribute23 AS ValConditionAttribute23,
                  xtGMR_Selection.zAttribute24 AS ValConditionAttribute24,
                  xtGMR_Selection.zAttribute25 AS ValConditionAttribute25,
                  xtGMR_Selection.zAttribute26 AS ValConditionAttribute26,
                  xtGMR_Selection.zAttribute27 AS ValConditionAttribute27,
                  xtGMR_Selection.zAttribute28 AS ValConditionAttribute28,
                  xtGMR_Selection.zAttribute29 AS ValConditionAttribute29,
                  xtGMR_Selection.zAttribute30 AS ValConditionAttribute30
  FROM   dbo.ztGMR_SingleRecords
         INNER JOIN dbo.xtGMR_Selection
         ON xtGMR_Selection.zCheckWithinGroup = ztGMR_SingleRecords.zCheckWithinGroup 
/*CP 20251119 for BPDD conditions*/
         LEFT OUTER JOIN webGMR_BPDD_zTypeBP_SingleRecordsSel
         ON webGMR_BPDD_zTypeBP_SingleRecordsSel.zCheckWithinGroup = ztGMR_SingleRecords.zCheckWithinGroup
            AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zReviewType = ztGMR_SingleRecords.zReviewType
            AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zSystem = ztGMR_SingleRecords.zSystem
            AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zNumber = ztGMR_SingleRecords.zNumber
  WHERE   
/*CP 20251119 for BPDD - only show the BP in the header and the linked Customer or Supplier if existing not. Those will be shown in the child pane. 
  All other logic for other zReviewTypes remain the same*/ ( 
/*BPDD specific conditions from here*/ ( ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER IS NULL
                                                                                                                                                                                                                                                                      OR ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER = 0 )
                                                                                                                                                                                                                                                                    AND ( ztGMR_SingleRecords.zSplit = 0 )
                                                                                                                                                                                                                                                                    AND ztGMR_SingleRecords.zReviewType = 'BPDD'
                                                                                                                                                                                                                                                                    AND ( /*Include only the CUST or SUPP records that have a BP*/ webGMR_BPDD_zTypeBP_SingleRecordsSel.zCheckWithinGroup IS NOT NULL
                                                                                                                                                                                                                                                                                                                                   AND ztGMR_SingleRecords.zType IN ('CUST', 'SUPP') ) )   
/*for testing*/ 
--AND ztGMR_SingleRecords.zCheckWithinGroup = 4100 
--and ZASSOCIATION_GROUP_NUMBER = 2233
GO
/****** Object:  View [dbo].[MatchReviewInput_KNVV_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





 CREATE VIEW [dbo].[MatchReviewInput_KNVV_IDS900]
 AS
 SELECT
 KNVV.KUNNR
,KNVV.VKORG
,KNVV.VTWEG
,KNVV.SPART
,KNVV.ZTERM
,KNVV.INCO1
,KNVV.LIFSD
,KNVV.KDGRP
,KNVV.KTGRD
,KNVV.VWERK
FROM srcSAPECCIDS900.dbo.KNVV AS KNVV
INNER JOIN srcSAPECCIDS900.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNVV.KUNNR
WHERE KNVV.MANDT = '900'
--WHERE KNA1.ZACTIVE = 1 AND KNVV.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_LFM1_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




 CREATE VIEW [dbo].[MatchReviewInput_LFM1_IDS900]
 AS
 SELECT
 LFM1.LIFNR
,LFM1.EKORG
,LFM1.WAERS
,LFM1.ZTERM
,LFM1.INCO1
,LFM1.INCO2
,LFM1.EKGRP
 FROM srcSAPECCIDS900.dbo.LFM1 AS LFM1
INNER JOIN srcSAPECCIDS900.dbo.LFA1 as LFA1 ON LFA1.LIFNR = LFM1.LIFNR
WHERE LFM1.MANDT = '900'
--WHERE LFA1.ZACTIVE = 1 AND LFM1.ZACTIVE = 1

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PurchNSalesOrg_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE     view [dbo].[MatchReviewInput_BP_PurchNSalesOrg_IDS900]
as



select 'IDS900_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'IDS900_CUST' AS zSource
,'IDS900' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,VKORG AS VKORG_EKORG
,VTWEG
,SPART
,NULL AS WAERS
,ZTERM
,INCO1
,NULL AS INCO2
,LIFSD
,KDGRP AS KDGRP_EKGRP
,KTGRD
,VWERK
FROM MatchReviewInput_KNVV_IDS900
union
select 'IDS900_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'IDS900_SUPP' AS zSource
, 'IDS900' AS zSystem
,'SUPP' AS zType
,LIFNR AS PARTNER
,EKORG AS VKORG_EKORG
,NULL AS SPART
,NULL AS VTWEG
,WAERS
,ZTERM
,INCO1
,INCO2
,NULL AS LIFSD
,EKGRP AS KDGRP_EKGRP
,NULL AS KTGRD
,NULL AS VWERK
FROM MatchReviewInput_LFM1_IDS900
GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_DownloadPageInsSel010]
AS
SELECT
       ztGMR.[zSource]
      ,ztGMR.[zSystem]
      ,ztGMR.[zType]
      ,ztGMR.[zCheckWithinGroup]
      ,ztGMR.[Number]
      ,ztGMR.[zNumber]
      ,ztGMR.[zMaster]
      ,ztGMR.[zSubordinate]
	  ,ztGMR.zLeadSubordinate
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.[zID]
      ,ztGMR.[zAttribute01]
      ,ztGMR.[zAttribute02]
      ,ztGMR.[zAttribute03]
      ,ztGMR.[zAttribute04]
      ,ztGMR.[zAttribute05]
      ,ztGMR.[zAttribute06]
      ,ztGMR.[zAttribute07]
      ,ztGMR.[zAttribute08]
      ,ztGMR.[zAttribute09]
      ,ztGMR.[zAttribute10]
      ,ztGMR.[zAttribute11]
      ,ztGMR.[zAttribute12]
      ,ztGMR.[zAttribute13]
      ,ztGMR.[zAttribute14]
      ,ztGMR.[zAttribute15]
      ,ztGMR.[zAttribute16]
	  ,ztGMR.[zAttribute17]
	  ,ztGMR.[zAttribute18]
	  ,ztGMR.[zAttribute19]
	  ,ztGMR.[zAttribute20]
	  ,ztGMR.[zAttribute21]
      ,ztGMR.[zAttribute22]
      ,ztGMR.[zAttribute23]
      ,ztGMR.[zAttribute24]
      ,ztGMR.[zAttribute25]
      ,ztGMR.[zAttribute26]
      ,ztGMR.[zAttribute27]
      ,ztGMR.[zAttribute28]
      ,ztGMR.[zAttribute29]
      ,ztGMR.[zAttribute30]
      ,ztGMR.[zASSOCIATION_GROUP_NUMBER]
      ,ztGMR.[GROUP_NUMBER01]
      ,ztGMR.[GROUP_SCORE01]
      ,ztGMR.[GROUP_NUMBER02]
      ,ztGMR.[GROUP_SCORE02]
	  ,ztGMR.[GROUP_NUMBER03]
      ,ztGMR.[GROUP_SCORE03]
	  ,ztGMR.[GROUP_NUMBER04]
      ,ztGMR.[GROUP_SCORE04]
	  ,ztGMR.[GROUP_NUMBER05]
      ,ztGMR.[GROUP_SCORE05]
	  ,ztGMR.[GROUP_NUMBER06]
      ,ztGMR.[GROUP_SCORE06]
	  ,ztGMR.[GROUP_NUMBER07]
      ,ztGMR.[GROUP_SCORE07]
      ,ztGMR.[GROUP_NUMBER08]
      ,ztGMR.[GROUP_SCORE08]
	  ,ztGMR.[GROUP_NUMBER09]
      ,ztGMR.[GROUP_SCORE09]
	  ,ztGMR.[GROUP_NUMBER10]
      ,ztGMR.[GROUP_SCORE10]
	  ,ztGMR.[GROUP_NUMBER11]
      ,ztGMR.[GROUP_SCORE11]
      ,ztGMR.[GROUP_NUMBER12]
      ,ztGMR.[GROUP_SCORE12]
	  ,ztGMR.[GROUP_NUMBER13]
      ,ztGMR.[GROUP_SCORE13]
	  ,ztGMR.[GROUP_NUMBER14]
      ,ztGMR.[GROUP_SCORE14]
	  ,ztGMR.[GROUP_NUMBER15]
      ,ztGMR.[GROUP_SCORE15]
	  ,ztGMR.[GROUP_NUMBER16]
      ,ztGMR.[GROUP_SCORE16]
	  ,ztGMR.[GROUP_NUMBER17]
      ,ztGMR.[GROUP_SCORE17]
      ,ztGMR.[GROUP_NUMBER18]
      ,ztGMR.[GROUP_SCORE18]
	  ,ztGMR.[GROUP_NUMBER19]
      ,ztGMR.[GROUP_SCORE19]
	  ,ztGMR.[GROUP_NUMBER20]
      ,ztGMR.[GROUP_SCORE20]
      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[Status]
      ,ztGMR.[AddedBy]
      ,ztGMR.[AddedOn]
      ,ztGMR.[AddedVia]
      ,ztGMR.[ChangedBy]
      ,ztGMR.[ChangedOn]
      ,ztGMR.[ChangedVia]
      ,ztGMR.[boaStatus]

	  ,KNB1_LFB1_BUKRS
	  ,KNB1_LFB1_ZUAWA
	  ,KNB1_LFB1_AKONT
	  ,KNB1_LFB1_ALTKN
	  ,KNB1_LFB1_ZTERM
	  ,KNB1_LFB1_BEGRU


FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
LEFT OUTER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_CompanyCode
ON ztGMR.zCheckWithinGroup = ztGMR_Appendix_CompanyCode.zCheckWithinGroup
AND ztGMR.zSource = ztGMR_Appendix_CompanyCode.zSource
AND ztGMR.Number = ztGMR_Appendix_CompanyCode.Number


GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_DownloadPageInsSel020]
AS

WITH webGMR_DownloadPageInsSel010 AS
(
SELECT *
, a = 'KNB1_LFB1_BUKRS' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100))
, b = 'KNB1_LFB1_ZUAWA' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100)) 
, c = 'KNB1_LFB1_AKONT' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100))
, d = 'KNB1_LFB1_ALTKN' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100))
, e = 'KNB1_LFB1_ZTERM' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100))
, f = 'KNB1_LFB1_BEGRU' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNB1_LFB1_BUKRS) AS VARCHAR(100))

FROM WRKMATCHREVIEW.dbo.webGMR_DownloadPageInsSel010
)
SELECT

	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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
	  ,KNB1_LFB1_BUKRS1 = MAX(KNB1_LFB1_BUKRS1)
	  ,KNB1_LFB1_ZUAWA1 = MAX(KNB1_LFB1_ZUAWA1)
	  ,KNB1_LFB1_AKONT1 = MAX(KNB1_LFB1_AKONT1)
	  ,KNB1_LFB1_ALTKN1 = MAX(KNB1_LFB1_ALTKN1)
	  ,KNB1_LFB1_ZTERM1 = MAX(KNB1_LFB1_ZTERM1)
	  ,KNB1_LFB1_BEGRU1 = MAX(KNB1_LFB1_BEGRU1)
	  ,KNB1_LFB1_BUKRS2 = MAX(KNB1_LFB1_BUKRS2)
	  ,KNB1_LFB1_ZUAWA2 = MAX(KNB1_LFB1_ZUAWA2)
	  ,KNB1_LFB1_AKONT2 = MAX(KNB1_LFB1_AKONT2)
	  ,KNB1_LFB1_ALTKN2 = MAX(KNB1_LFB1_ALTKN2)
	  ,KNB1_LFB1_ZTERM2 = MAX(KNB1_LFB1_ZTERM2)
	  ,KNB1_LFB1_BEGRU2 = MAX(KNB1_LFB1_BEGRU2)
	  ,KNB1_LFB1_BUKRS3 = MAX(KNB1_LFB1_BUKRS3)
	  ,KNB1_LFB1_ZUAWA3 = MAX(KNB1_LFB1_ZUAWA3)
	  ,KNB1_LFB1_AKONT3 = MAX(KNB1_LFB1_AKONT3)
	  ,KNB1_LFB1_ALTKN3 = MAX(KNB1_LFB1_ALTKN3)
	  ,KNB1_LFB1_ZTERM3 = MAX(KNB1_LFB1_ZTERM3)
	  ,KNB1_LFB1_BEGRU3 = MAX(KNB1_LFB1_BEGRU3)  	   


  FROM webGMR_DownloadPageInsSel010

  PIVOT(MAX(KNB1_LFB1_BUKRS) FOR a IN (KNB1_LFB1_BUKRS1, KNB1_LFB1_BUKRS2, KNB1_LFB1_BUKRS3)) AS a
  PIVOT(MAX(KNB1_LFB1_ZUAWA) FOR b IN (KNB1_LFB1_ZUAWA1, KNB1_LFB1_ZUAWA2, KNB1_LFB1_ZUAWA3)) AS b
  PIVOT(MAX(KNB1_LFB1_AKONT) FOR c IN (KNB1_LFB1_AKONT1, KNB1_LFB1_AKONT2, KNB1_LFB1_AKONT3)) AS c
  PIVOT(MAX(KNB1_LFB1_ALTKN) FOR d IN (KNB1_LFB1_ALTKN1, KNB1_LFB1_ALTKN2, KNB1_LFB1_ALTKN3)) AS d
  PIVOT(MAX(KNB1_LFB1_ZTERM) FOR e IN (KNB1_LFB1_ZTERM1, KNB1_LFB1_ZTERM2, KNB1_LFB1_ZTERM3)) AS e 
  PIVOT(MAX(KNB1_LFB1_BEGRU) FOR f IN (KNB1_LFB1_BEGRU1, KNB1_LFB1_BEGRU2, KNB1_LFB1_BEGRU3)) AS f


  GROUP BY 
	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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


GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webClusterPowerUserUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


  CREATE   VIEW [dbo].[webClusterPowerUserUserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.PowerUserRoleID
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_GeneralData_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE     view [dbo].[MatchReviewInput_BP_GeneralData_IDS900]

as



select 'IDS900_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey, 'IDS900_CUST' AS zSource,  

'IDS900' zSystem, 'CUST' AS zType, KUNNR AS PARTNER, LIFNR AS FK_PARTNER, KTOKD AS BU_Group,  

NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX, SORTL,ERDAT,UPDAT

   FROM MatchReviewInput_KNA1_IDS900

union

select 'IDS900_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey, 'IDS900_SUPP' AS zSource,  

'IDS900' AS zSystem, 'SUPP' AS zType, LIFNR AS PARTNER, KUNNR AS FK_PARTNER, KTOKK AS BU_Group,  

NAME1, NAME2, NAME3, NAME4, STRAS, PSTLZ, PFACH, ORT01, LAND1, STCEG, STCD1, STCD2, STCD3, STCD4, STCD5, TELF1, TELFX, SORTL,ERDAT,UPDAT

   FROM MatchReviewInput_LFA1_IDS900


GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel030]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_DownloadPageInsSel030]
AS
SELECT
       [webGMR_DownloadPageInsSel020].[zSource]
      ,[webGMR_DownloadPageInsSel020].[zSystem]
      ,[zType]
      ,[webGMR_DownloadPageInsSel020].[zCheckWithinGroup]
      ,[webGMR_DownloadPageInsSel020].[Number]
      ,[webGMR_DownloadPageInsSel020].[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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
      ,webGMR_DownloadPageInsSel020.[AddedBy]
      ,webGMR_DownloadPageInsSel020.[AddedOn]
      ,webGMR_DownloadPageInsSel020.[AddedVia]
      ,webGMR_DownloadPageInsSel020.[ChangedBy]
      ,webGMR_DownloadPageInsSel020.[ChangedOn]
      ,webGMR_DownloadPageInsSel020.[ChangedVia]
      ,webGMR_DownloadPageInsSel020.[boaStatus]

	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1

	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2

	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3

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

FROM [WRKMATCHREVIEW].[dbo].[webGMR_DownloadPageInsSel020]

LEFT OUTER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_PurchNSalesOrg
ON webGMR_DownloadPageInsSel020.zCheckWithinGroup = ztGMR_Appendix_PurchNSalesOrg.zCheckWithinGroup
AND webGMR_DownloadPageInsSel020.zSource = ztGMR_Appendix_PurchNSalesOrg.zSource
AND webGMR_DownloadPageInsSel020.Number = ztGMR_Appendix_PurchNSalesOrg.Number



GO
/****** Object:  View [dbo].[webClusterApproverUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 CREATE   VIEW [dbo].[webClusterApproverUserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2
      ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.ApproverRoleID
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllGroupsRecordsInGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAllGroupsRecordsInGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webClusterValidator2UserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
  CREATE VIEW [dbo].[webClusterValidator2UserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.Validator2RoleID
GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel040]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_DownloadPageInsSel040]
AS

WITH webGMR_DownloadPageInsSel030 AS
(
SELECT *
, g = 'KNVV_LFM1_VKORG_EKORG' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, h = 'KNVV_LFM1_VTWEG'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, i = 'KNVV_LFM1_SPART'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, j = 'KNVV_LFM1_KDGRP_EKGRP' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, k = 'KNVV_LFM1_VWERK'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, l = 'KNVV_LFM1_KTGRD'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, m = 'KNVV_LFM1_WAERS'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, n = 'KNVV_LFM1_ZTERM'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, o = 'KNVV_LFM1_INCO1'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))
, p = 'KNVV_LFM1_INCO2'		  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNVV_LFM1_VKORG_EKORG) AS VARCHAR(100))

FROM WRKMATCHREVIEW.dbo.webGMR_DownloadPageInsSel030
)
SELECT

	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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
	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1
	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2
	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3
	  ,KNVV_LFM1_VKORG_EKORG1 = MAX(KNVV_LFM1_VKORG_EKORG1)
	  ,KNVV_LFM1_VTWEG1		 = MAX(KNVV_LFM1_VTWEG1)
      ,KNVV_LFM1_SPART1		 = MAX(KNVV_LFM1_SPART1)
      ,KNVV_LFM1_KDGRP_EKGRP1 = MAX(KNVV_LFM1_KDGRP_EKGRP1)
      ,KNVV_LFM1_VWERK1		 = MAX(KNVV_LFM1_VWERK1)
      ,KNVV_LFM1_KTGRD1		 = MAX(KNVV_LFM1_KTGRD1)
      ,KNVV_LFM1_WAERS1		 = MAX(KNVV_LFM1_WAERS1)
      ,KNVV_LFM1_ZTERM1		 = MAX(KNVV_LFM1_ZTERM1)
      ,KNVV_LFM1_INCO11		 = MAX(KNVV_LFM1_INCO11)
      ,KNVV_LFM1_INCO21		 = MAX(KNVV_LFM1_INCO21)
	  ,KNVV_LFM1_VKORG_EKORG2 = MAX(KNVV_LFM1_VKORG_EKORG2)
      ,KNVV_LFM1_VTWEG2		 = MAX(KNVV_LFM1_VTWEG2)
      ,KNVV_LFM1_SPART2		 = MAX(KNVV_LFM1_SPART2)
      ,KNVV_LFM1_KDGRP_EKGRP2 = MAX(KNVV_LFM1_KDGRP_EKGRP2)
      ,KNVV_LFM1_VWERK2		 = MAX(KNVV_LFM1_VWERK2)
      ,KNVV_LFM1_KTGRD2		 = MAX(KNVV_LFM1_KTGRD2)
      ,KNVV_LFM1_WAERS2		 = MAX(KNVV_LFM1_WAERS2)
      ,KNVV_LFM1_ZTERM2		 = MAX(KNVV_LFM1_ZTERM2)
      ,KNVV_LFM1_INCO12		 = MAX(KNVV_LFM1_INCO12)
      ,KNVV_LFM1_INCO22		 = MAX(KNVV_LFM1_INCO22)
	  ,KNVV_LFM1_VKORG_EKORG3 = MAX(KNVV_LFM1_VKORG_EKORG3)
      ,KNVV_LFM1_VTWEG3		 = MAX(KNVV_LFM1_VTWEG3)
      ,KNVV_LFM1_SPART3		 = MAX(KNVV_LFM1_SPART3)
      ,KNVV_LFM1_KDGRP_EKGRP3 = MAX(KNVV_LFM1_KDGRP_EKGRP3)
      ,KNVV_LFM1_VWERK3		 = MAX(KNVV_LFM1_VWERK3)
      ,KNVV_LFM1_KTGRD3		 = MAX(KNVV_LFM1_KTGRD3)
      ,KNVV_LFM1_WAERS3		 = MAX(KNVV_LFM1_WAERS3)
      ,KNVV_LFM1_ZTERM3		 = MAX(KNVV_LFM1_ZTERM3)
      ,KNVV_LFM1_INCO13		 = MAX(KNVV_LFM1_INCO13)
      ,KNVV_LFM1_INCO23		 = MAX(KNVV_LFM1_INCO23)	   	   


  FROM webGMR_DownloadPageInsSel030

  PIVOT(MAX(KNVV_LFM1_VKORG_EKORG) FOR g IN (KNVV_LFM1_VKORG_EKORG1, KNVV_LFM1_VKORG_EKORG2, KNVV_LFM1_VKORG_EKORG3)) AS g
  PIVOT(MAX(KNVV_LFM1_VTWEG)	   FOR h IN (KNVV_LFM1_VTWEG1, KNVV_LFM1_VTWEG2, KNVV_LFM1_VTWEG3)) AS h 
  PIVOT(MAX(KNVV_LFM1_SPART)	   FOR i IN (KNVV_LFM1_SPART1, KNVV_LFM1_SPART2, KNVV_LFM1_SPART3)) AS i
  PIVOT(MAX(KNVV_LFM1_KDGRP_EKGRP) FOR j IN (KNVV_LFM1_KDGRP_EKGRP1, KNVV_LFM1_KDGRP_EKGRP2, KNVV_LFM1_KDGRP_EKGRP3)) AS j
  PIVOT(MAX(KNVV_LFM1_VWERK)	   FOR k IN (KNVV_LFM1_VWERK1, KNVV_LFM1_VWERK2, KNVV_LFM1_VWERK3)) AS k
  PIVOT(MAX(KNVV_LFM1_KTGRD)	   FOR l IN (KNVV_LFM1_KTGRD1, KNVV_LFM1_KTGRD2, KNVV_LFM1_KTGRD3)) AS l
  PIVOT(MAX(KNVV_LFM1_WAERS)	   FOR m IN (KNVV_LFM1_WAERS1, KNVV_LFM1_WAERS2, KNVV_LFM1_WAERS3)) AS m
  PIVOT(MAX(KNVV_LFM1_ZTERM)	   FOR n IN (KNVV_LFM1_ZTERM1, KNVV_LFM1_ZTERM2, KNVV_LFM1_ZTERM3)) AS n
  PIVOT(MAX(KNVV_LFM1_INCO1)	   FOR o IN (KNVV_LFM1_INCO11, KNVV_LFM1_INCO12, KNVV_LFM1_INCO13)) AS o
  PIVOT(MAX(KNVV_LFM1_INCO2)	   FOR p IN (KNVV_LFM1_INCO21, KNVV_LFM1_INCO22, KNVV_LFM1_INCO23)) AS p


  GROUP BY 
	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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

	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1
	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2
	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3

GO
/****** Object:  View [dbo].[webClusterValidator3UserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


  CREATE VIEW [dbo].[webClusterValidator3UserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.Validator3RoleID
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zSameInstanceUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UpdatezID_zSameInstanceUpdSel010]
AS
SELECT Number, zSameInstance, zSameInstanceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 1), '_', '')+'_'+ REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 2), '_', '') AS zSourceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 3), '_', '') AS NumberTo,
zASSOCIATION_GROUP_NUMBER, zID, zCheckWithinGroup, zSource
FROM ztGMR
WHERE zSameInstance = 1
AND zASSOCIATION_GROUP_NUMBER > 0
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zSameInstanceUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_UpdatezID_zSameInstanceUpdSel]
AS 
SELECT webGMR_UpdatezID_zSameInstanceUpdSel010.zCheckWithinGroup, 
webGMR_UpdatezID_zSameInstanceUpdSel010.zASSOCIATION_GROUP_NUMBER,
webGMR_UpdatezID_zSameInstanceUpdSel010.zSource,  
webGMR_UpdatezID_zSameInstanceUpdSel010.Number,  
webGMR_UpdatezID_zSameInstanceUpdSel010.zID, 

ztGMR.zID as zIDNew
FROM ztGMR INNER JOIN webGMR_UpdatezID_zSameInstanceUpdSel010
ON ztGMR.zSource = webGMR_UpdatezID_zSameInstanceUpdSel010.zSourceTo
AND ztGMR.Number = webGMR_UpdatezID_zSameInstanceUpdSel010.NumberTo
AND ztGMR.zCheckWithinGroup = webGMR_UpdatezID_zSameInstanceUpdSel010.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = webGMR_UpdatezID_zSameInstanceUpdSel010.zASSOCIATION_GROUP_NUMBER
WHERE 
(zMaster = 1 --AND ISNULL(zConfirmed, 0) = 0
OR 
zSubordinate = 1 --AND  ISNULL(zConfirmed, 0) = 0

)
AND ztGMR.zID <> ISNULL(webGMR_UpdatezID_zSameInstanceUpdSel010.zID, '')
GO
/****** Object:  View [dbo].[webClusterDoubleCheckerUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE   VIEW [dbo].[webClusterDoubleCheckerUserIDSel]
  AS
  SELECT DISTINCT 
       ztClusterConfig.zCheckWithinGroup
      ,ztClusterConfig.Market
      ,ztClusterConfig.MatchScenario
      ,ztClusterConfig.Cluster
      ,ztClusterConfig.ClusterDescription
      ,ztClusterConfig.ClusterReviewerGroup
      ,ztClusterConfig.Reviewer
      ,ztClusterConfig.ReviewerRoleID
      ,ztClusterConfig.Approver
      ,ztClusterConfig.ApproverRoleID
      ,ztClusterConfig.DoubleChecker
      ,ztClusterConfig.DoubleCheckerRoleID
      ,ztClusterConfig.Validator
      ,ztClusterConfig.ValidatorRoleID
	  ,ztClusterConfig.Validator2RoleID
	  ,ztClusterConfig.Validator3
      ,ztClusterConfig.Validator3RoleID
      ,ztClusterConfig.PowerUser
      ,ztClusterConfig.PowerUserRoleID
      ,ztClusterConfig.Comments
	  ,UserID
  FROM webClusterGroupUserIDSel
  INNER JOIN ztClusterConfig
  ON webClusterGroupUserIDSel.GroupName = ztClusterConfig.DoubleCheckerRoleID
GO
/****** Object:  View [dbo].[webGMR_GroupStatusSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_GroupStatusSel010]
AS
SELECT zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, 
case Status when  'CranSoft.Status.Stopped' then 1 when 'CranSoft.Status.Yellowlight' then 2 when 'CranSoft.Status.Running' then 3 end as SortOrder
, Status 
FROM ztGMR
WHERE zASSOCIATION_GROUP_NUMBER > 0
GROUP BY zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, Status

GO
/****** Object:  View [dbo].[webGMR_GroupStatusSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_GroupStatusSel]
AS
SELECT webGMR_GroupStatusSel010.zCheckWithinGroup
, webGMR_GroupStatusSel010.zASSOCIATION_GROUP_NUMBER
, webGMR_GroupStatusSel010.Status AS GroupStatus
FROM webGMR_GroupStatusSel010
INNER JOIN  
(SELECT zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, MIN(SortOrder) AS SortOrder
FROM webGMR_GroupStatusSel010
GROUP BY zCheckWithinGroup,zASSOCIATION_GROUP_NUMBER) b
ON  (webGMR_GroupStatusSel010.zCheckWithinGroup = b.zCheckWithinGroup) 
AND (webGMR_GroupStatusSel010.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER)
AND (webGMR_GroupStatusSel010.SortOrder = b.SortOrder)
GO
/****** Object:  View [dbo].[MatchReviewInput_KNVP_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[MatchReviewInput_KNVP_IDS900]
AS
SELECT
 KNVP.KUNNR
,KNVP.VKORG
,KNVP.VTWEG
,KNVP.SPART
,KNVP.PARVW
,KNVP.PARZA
FROM srcSAPECCIDS900.dbo.KNVP AS KNVP
INNER JOIN srcSAPECCIDS900.dbo.KNA1 AS KNA1 ON KNA1.KUNNR = KNVP.KUNNR
WHERE KNVP.MANDT = '900'
--WHERE KNA1.ZACTIVE = 1 AND KNVP.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_WYT3_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[MatchReviewInput_WYT3_IDS900]
AS
SELECT
 WYT3.LIFNR
,WYT3.EKORG
,WYT3.LTSNR
,WYT3.WERKS
,WYT3.PARVW
,WYT3.PARZA
FROM srcSAPECCIDS900.dbo.WYT3 AS WYT3
INNER JOIN srcSAPECCIDS900.dbo.LFA1 AS LFA1 ON LFA1.LIFNR = WYT3.LIFNR
WHERE WYT3.MANDT = '900'
--WHERE LFA1.ZACTIVE = 1 AND WYT3.ZACTIVE = 1
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PartnerFunctions_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   view [dbo].[MatchReviewInput_BP_PartnerFunctions_IDS900]
as



select 'IDS900_CUST_' + REPLACE(KUNNR, '_', '') AS PrimaryKey
,'IDS900_CUST' AS zSource
,'IDS900' AS zSystem
,'CUST' AS zType
,KUNNR AS PARTNER
,VKORG AS KNVP_WYT3_VKORG_EKORG
,VTWEG AS KNVP_WYT3_VTWEG
,NULL AS KNVP_WYT3_LTSNR
,SPART AS KNVP_WYT3_SPART
,NULL AS KNVP_WYT3_WERKS
,PARVW AS KNVP_WYT3_PARVW
,PARZA AS KNVP_WYT3_PARZA
FROM MatchReviewInput_KNVP_IDS900

union

select 'IDS900_SUPP_' + REPLACE(LIFNR, '_', '') AS PrimaryKey
, 'IDS900_SUPP' AS zSource
, 'IDS900' AS zSystem
, 'SUPP' AS zType
,LIFNR AS PARTNER
,EKORG AS KNVP_WYT3_VKORG_EKORG
,NULL AS KNVP_WYT3_VTWEG
,LTSNR AS KNVP_WYT3_LTSNR
,NULL AS KNVP_WYT3_SPART
,WERKS AS KNVP_WYT3_WERKS
,PARVW AS KNVP_WYT3_PARVW
,PARZA AS KNVP_WYT3_PARZA
FROM MatchReviewInput_WYT3_IDS900

GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel050]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_DownloadPageInsSel050]
AS
SELECT
       [webGMR_DownloadPageInsSel040].[zSource]
      ,[webGMR_DownloadPageInsSel040].[zSystem]
      ,[zType]
      ,[webGMR_DownloadPageInsSel040].[zCheckWithinGroup]
      ,[webGMR_DownloadPageInsSel040].[Number]
      ,[webGMR_DownloadPageInsSel040].[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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
      ,webGMR_DownloadPageInsSel040.[AddedBy]
      ,webGMR_DownloadPageInsSel040.[AddedOn]
      ,webGMR_DownloadPageInsSel040.[AddedVia]
      ,webGMR_DownloadPageInsSel040.[ChangedBy]
      ,webGMR_DownloadPageInsSel040.[ChangedOn]
      ,webGMR_DownloadPageInsSel040.[ChangedVia]
      ,webGMR_DownloadPageInsSel040.[boaStatus]

	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1

	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2

	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3

	  ,KNVV_LFM1_VKORG_EKORG1
      ,KNVV_LFM1_VTWEG1
      ,KNVV_LFM1_SPART1
      ,KNVV_LFM1_KDGRP_EKGRP1
      ,KNVV_LFM1_VWERK1
      ,KNVV_LFM1_KTGRD1
      ,KNVV_LFM1_WAERS1
      ,KNVV_LFM1_ZTERM1
      ,KNVV_LFM1_INCO11
      ,KNVV_LFM1_INCO21

	  ,KNVV_LFM1_VKORG_EKORG2
      ,KNVV_LFM1_VTWEG2
      ,KNVV_LFM1_SPART2
      ,KNVV_LFM1_KDGRP_EKGRP2
      ,KNVV_LFM1_VWERK2
      ,KNVV_LFM1_KTGRD2
      ,KNVV_LFM1_WAERS2
      ,KNVV_LFM1_ZTERM2
      ,KNVV_LFM1_INCO12
      ,KNVV_LFM1_INCO22

	  ,KNVV_LFM1_VKORG_EKORG3
      ,KNVV_LFM1_VTWEG3
      ,KNVV_LFM1_SPART3
      ,KNVV_LFM1_KDGRP_EKGRP3
      ,KNVV_LFM1_VWERK3
      ,KNVV_LFM1_KTGRD3
      ,KNVV_LFM1_WAERS3
      ,KNVV_LFM1_ZTERM3
      ,KNVV_LFM1_INCO13
      ,KNVV_LFM1_INCO23

	  ,KNBK_LFBK_TIBAN_BANKS
      ,KNBK_LFBK_TIBAN_BANKL
      ,KNBK_LFBK_TIBAN_BANKN
      ,KNBK_LFBK_TIBAN_IBAN
      ,KNBK_LFBK_TIBAN_BKONT

FROM [WRKMATCHREVIEW].[dbo].[webGMR_DownloadPageInsSel040]

LEFT OUTER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_BankDetails
ON webGMR_DownloadPageInsSel040.zCheckWithinGroup = ztGMR_Appendix_BankDetails.zCheckWithinGroup
AND webGMR_DownloadPageInsSel040.zSource = ztGMR_Appendix_BankDetails.zSource
AND webGMR_DownloadPageInsSel040.Number = ztGMR_Appendix_BankDetails.Number



GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedSubordinateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*SelectedSubordinate*/

CREATE VIEW [dbo].[webGMR_Report_CountSelectedSubordinateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_GeneralData_Batch100_010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[MatchReviewInput_BP_GeneralData_Batch100_010]
AS
SELECT [PrimaryKey]
      ,[zSource]
      ,[zSystem]
      ,[zType]
      ,[PARTNER]
	  ,[PARTNER] AS zPARTNER
      ,[FK_PARTNER]
      ,[BU_Group]
      ,[NAME1]
      ,[NAME2]
      ,[NAME3]
      ,[NAME4]
      ,[STRAS]
      ,[PSTLZ]
      ,[PFACH]
      ,[ORT01]
      ,[LAND1]
      ,[STCEG]
      ,[STCD1]
      ,[STCD2]
      ,[STCD3]
      ,[STCD4]
      ,[STCD5]
      ,[TELF1]
      ,[TELFX]
      ,[SORTL]
      ,CAST([ERDAT] AS NVARCHAR(20)) [ERDAT]
      ,CAST([UPDAT] AS NVARCHAR(20)) [UPDAT] FROM MatchReviewInput_BP_GeneralData_SAPS4I
UNION
SELECT [PrimaryKey]
      ,[zSource]
      ,[zSystem]
      ,[zType]
      ,[PARTNER]
	  ,NULL AS zPARTNER
      ,[FK_PARTNER]
      ,[BU_Group]
      ,[NAME1]
      ,[NAME2]
      ,[NAME3]
      ,[NAME4]
      ,[STRAS]
      ,[PSTLZ]
      ,[PFACH]
      ,[ORT01]
      ,[LAND1]
      ,[STCEG]
      ,[STCD1]
      ,[STCD2]
      ,[STCD3]
      ,[STCD4]
      ,[STCD5]
      ,[TELF1]
      ,[TELFX]
      ,[SORTL]
      ,[ERDAT]
      ,[UPDAT] FROM MatchReviewInput_BP_GeneralData_IDS900
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_GeneralData_Batch100]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[MatchReviewInput_BP_GeneralData_Batch100]
AS
SELECT Input.[PrimaryKey]
      ,Input.[zSource]
      ,Input.[zSystem]
      ,Input.[zType]
      ,Input.[PARTNER]
	  ,Input.[zPARTNER]
      ,Input.[FK_PARTNER]
      ,Input.[BU_Group]
      ,Input.[NAME1]
      ,Input.[NAME2]
      ,Input.[NAME3]
      ,Input.[NAME4]
      ,Input.[STRAS]
      ,Input.[PSTLZ]
      ,Input.[PFACH]
      ,Input.[ORT01]
      ,Input.[LAND1]
      ,Input.[STCEG]
      ,Input.[STCD1]
      ,Input.[STCD2]
      ,Input.[STCD3]
      ,Input.[STCD4]
      ,Input.[STCD5]
      ,Input.[TELF1]
      ,Input.[TELFX]
      ,Input.[SORTL]
      ,Input.[ERDAT]
      ,Input.[UPDAT]
	  FROM MatchReviewInput_BP_GeneralData_Batch100_010 Input
	  LEFT OUTER JOIN  WRKMATCH.[dbo].[ztBPExclusions]
	  ON Input.zSystem = ztBPExclusions.SourceSystemID
	  AND Input.zType = ztBPExclusions.zType
	  AND Input.PARTNER = ztBPExclusions.PARTNER
	  WHERE ztBPExclusions.PARTNER IS NULL

GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel060]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_DownloadPageInsSel060]
AS

WITH webGMR_DownloadPageInsSel050 AS
(
SELECT *
, q = 'KNBK_LFBK_TIBAN_BANKS' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNBK_LFBK_TIBAN_BANKS) AS VARCHAR(100))
, r = 'KNBK_LFBK_TIBAN_BANKL' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNBK_LFBK_TIBAN_BANKS) AS VARCHAR(100))
, s = 'KNBK_LFBK_TIBAN_BANKN' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNBK_LFBK_TIBAN_BANKS) AS VARCHAR(100))
, t = 'KNBK_LFBK_TIBAN_IBAN'  + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNBK_LFBK_TIBAN_BANKS) AS VARCHAR(100))
, u = 'KNBK_LFBK_TIBAN_BKONT' + CAST(RANK() OVER (PARTITION BY zCheckWithinGroup, zSource, Number ORDER BY KNBK_LFBK_TIBAN_BANKS) AS VARCHAR(100))

FROM WRKMATCHREVIEW.dbo.webGMR_DownloadPageInsSel050
)
SELECT

	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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
	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1
	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2
	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3

	  ,KNVV_LFM1_VKORG_EKORG1
	  ,KNVV_LFM1_VTWEG1		 
      ,KNVV_LFM1_SPART1		 
      ,KNVV_LFM1_KDGRP_EKGRP1
      ,KNVV_LFM1_VWERK1		 
      ,KNVV_LFM1_KTGRD1		 
      ,KNVV_LFM1_WAERS1		 
      ,KNVV_LFM1_ZTERM1		 
      ,KNVV_LFM1_INCO11		 
      ,KNVV_LFM1_INCO21		 
	  ,KNVV_LFM1_VKORG_EKORG2
      ,KNVV_LFM1_VTWEG2		 
      ,KNVV_LFM1_SPART2		 
      ,KNVV_LFM1_KDGRP_EKGRP2
      ,KNVV_LFM1_VWERK2		 
      ,KNVV_LFM1_KTGRD2		 
      ,KNVV_LFM1_WAERS2		 
      ,KNVV_LFM1_ZTERM2		 
      ,KNVV_LFM1_INCO12		 
      ,KNVV_LFM1_INCO22		 
	  ,KNVV_LFM1_VKORG_EKORG3
      ,KNVV_LFM1_VTWEG3		 
      ,KNVV_LFM1_SPART3		 
      ,KNVV_LFM1_KDGRP_EKGRP3
      ,KNVV_LFM1_VWERK3		 
      ,KNVV_LFM1_KTGRD3		 
      ,KNVV_LFM1_WAERS3		 
      ,KNVV_LFM1_ZTERM3		 
      ,KNVV_LFM1_INCO13		 
      ,KNVV_LFM1_INCO23		 

	  ,KNBK_LFBK_TIBAN_BANKS1 = MAX(KNBK_LFBK_TIBAN_BANKS1)
	  ,KNBK_LFBK_TIBAN_BANKL1 = MAX(KNBK_LFBK_TIBAN_BANKL1)
      ,KNBK_LFBK_TIBAN_BANKN1 = MAX(KNBK_LFBK_TIBAN_BANKN1)
      ,KNBK_LFBK_TIBAN_IBAN1  = MAX(KNBK_LFBK_TIBAN_IBAN1)
      ,KNBK_LFBK_TIBAN_BKONT1 = MAX(KNBK_LFBK_TIBAN_BKONT1)

	  ,KNBK_LFBK_TIBAN_BANKS2 = MAX(KNBK_LFBK_TIBAN_BANKS2)
	  ,KNBK_LFBK_TIBAN_BANKL2 = MAX(KNBK_LFBK_TIBAN_BANKL2)
      ,KNBK_LFBK_TIBAN_BANKN2 = MAX(KNBK_LFBK_TIBAN_BANKN2)
      ,KNBK_LFBK_TIBAN_IBAN2  = MAX(KNBK_LFBK_TIBAN_IBAN2)
      ,KNBK_LFBK_TIBAN_BKONT2 = MAX(KNBK_LFBK_TIBAN_BKONT2)

	  ,KNBK_LFBK_TIBAN_BANKS3 = MAX(KNBK_LFBK_TIBAN_BANKS3)
	  ,KNBK_LFBK_TIBAN_BANKL3 = MAX(KNBK_LFBK_TIBAN_BANKL3)
      ,KNBK_LFBK_TIBAN_BANKN3 = MAX(KNBK_LFBK_TIBAN_BANKN3)
      ,KNBK_LFBK_TIBAN_IBAN3  = MAX(KNBK_LFBK_TIBAN_IBAN3)
      ,KNBK_LFBK_TIBAN_BKONT3 = MAX(KNBK_LFBK_TIBAN_BKONT3)

  FROM webGMR_DownloadPageInsSel050

  PIVOT(MAX(KNBK_LFBK_TIBAN_BANKS) FOR q IN (KNBK_LFBK_TIBAN_BANKS1, KNBK_LFBK_TIBAN_BANKS2, KNBK_LFBK_TIBAN_BANKS3)) AS q
  PIVOT(MAX(KNBK_LFBK_TIBAN_BANKL) FOR r IN (KNBK_LFBK_TIBAN_BANKL1, KNBK_LFBK_TIBAN_BANKL2, KNBK_LFBK_TIBAN_BANKL3)) AS r 
  PIVOT(MAX(KNBK_LFBK_TIBAN_BANKN) FOR s IN (KNBK_LFBK_TIBAN_BANKN1, KNBK_LFBK_TIBAN_BANKN2, KNBK_LFBK_TIBAN_BANKN3)) AS s
  PIVOT(MAX(KNBK_LFBK_TIBAN_IBAN)  FOR t IN (KNBK_LFBK_TIBAN_IBAN1, KNBK_LFBK_TIBAN_IBAN2, KNBK_LFBK_TIBAN_IBAN3)) AS t
  PIVOT(MAX(KNBK_LFBK_TIBAN_BKONT) FOR u IN (KNBK_LFBK_TIBAN_BKONT1, KNBK_LFBK_TIBAN_BKONT2, KNBK_LFBK_TIBAN_BKONT3)) AS u


  GROUP BY 
	   [zSource]
      ,[zSystem]
      ,[zType]
      ,[zCheckWithinGroup]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
	  ,zLeadSubordinate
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

	  ,KNB1_LFB1_BUKRS1
	  ,KNB1_LFB1_ZUAWA1
	  ,KNB1_LFB1_AKONT1
	  ,KNB1_LFB1_ALTKN1
	  ,KNB1_LFB1_ZTERM1
	  ,KNB1_LFB1_BEGRU1
	  ,KNB1_LFB1_BUKRS2
	  ,KNB1_LFB1_ZUAWA2
	  ,KNB1_LFB1_AKONT2
	  ,KNB1_LFB1_ALTKN2
	  ,KNB1_LFB1_ZTERM2
	  ,KNB1_LFB1_BEGRU2
	  ,KNB1_LFB1_BUKRS3
	  ,KNB1_LFB1_ZUAWA3
	  ,KNB1_LFB1_AKONT3
	  ,KNB1_LFB1_ALTKN3
	  ,KNB1_LFB1_ZTERM3
	  ,KNB1_LFB1_BEGRU3

	  ,KNVV_LFM1_VKORG_EKORG1
	  ,KNVV_LFM1_VTWEG1		 
      ,KNVV_LFM1_SPART1		 
      ,KNVV_LFM1_KDGRP_EKGRP1
      ,KNVV_LFM1_VWERK1		 
      ,KNVV_LFM1_KTGRD1		 
      ,KNVV_LFM1_WAERS1		 
      ,KNVV_LFM1_ZTERM1		 
      ,KNVV_LFM1_INCO11		 
      ,KNVV_LFM1_INCO21		 
	  ,KNVV_LFM1_VKORG_EKORG2
      ,KNVV_LFM1_VTWEG2		 
      ,KNVV_LFM1_SPART2		 
      ,KNVV_LFM1_KDGRP_EKGRP2
      ,KNVV_LFM1_VWERK2		 
      ,KNVV_LFM1_KTGRD2		 
      ,KNVV_LFM1_WAERS2		 
      ,KNVV_LFM1_ZTERM2		 
      ,KNVV_LFM1_INCO12		 
      ,KNVV_LFM1_INCO22		 
	  ,KNVV_LFM1_VKORG_EKORG3
      ,KNVV_LFM1_VTWEG3		 
      ,KNVV_LFM1_SPART3		 
      ,KNVV_LFM1_KDGRP_EKGRP3
      ,KNVV_LFM1_VWERK3		 
      ,KNVV_LFM1_KTGRD3		 
      ,KNVV_LFM1_WAERS3		 
      ,KNVV_LFM1_ZTERM3		 
      ,KNVV_LFM1_INCO13		 
      ,KNVV_LFM1_INCO23	
 
GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERCountSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERCountSel]
AS
SELECT  zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, [Count], CountSupplier, CountCustomer, 'Supp.: '
                  + CONVERT(nvarchar(10), CountSupplier)
                  + ' / Cust.: '
                  + CONVERT(nvarchar(10), CountCustomer) AS DetailsCount
FROM   dbo.ztGMR_ASSOCIATION_GROUP_NUMBER
GO
/****** Object:  View [dbo].[webGMROverviewDoubleCheckHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewDoubleCheckHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.zReviewType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
				  dbo.ztGMR.zAttribute21,
				  dbo.ztGMR.zAttribute22,
				  dbo.ztGMR.zAttribute23,
				  dbo.ztGMR.zAttribute24,
				  dbo.ztGMR.zAttribute25,
				  dbo.ztGMR.zAttribute26,
				  dbo.ztGMR.zAttribute27,
				  dbo.ztGMR.zAttribute28,
				  dbo.ztGMR.zAttribute29,
				  dbo.ztGMR.zAttribute30,
				  
				  dbo.ztGMR.zHierarchyLevel01,
				  dbo.ztGMR.zHierarchyLevel02,
				  dbo.ztGMR.zHierarchyLevel03,
				  dbo.ztGMR.zHierarchyLevel04,

                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_GroupStatusSel.GroupStatus,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  NULL                                                                               AS SubmitForReview
				  ,CASE WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail ELSE xtGMR_SecurityRolesUser.UserEmail END AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         LEFT OUTER JOIN dbo.webGMR_GroupStatusSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.ZASSOCIATION_GROUP_NUMBER
  
		 /*CP 20220224 New left outer join*/
		 LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
		 ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
		 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
		 AND xtGMR_SecurityRoles.zActive = 1
		 LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
		 ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
		 AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName

		 LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND dbo.ztGMR.zConfirmed = 0
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         AND ( dbo.ztGMR.zDoubleCheck = 1 ) 

		 /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
		   If there is not any zHierarchyLevel02 maintained, then show it.*/
		 AND ((xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
			  AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
			  AND xtGMR_SecurityRoles.zActive = 1)
			  OR
			  (ztGMR.zHierarchyLevel02 IS NULL))
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedDuplicateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*SelectedDuplicate*/

CREATE VIEW [dbo].[webGMR_Report_CountSelectedDuplicateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_DownloadPageInsSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_DownloadPageInsSel]
AS
SELECT
 webGMR_DownloadPageInsSel060.zSource
,webGMR_DownloadPageInsSel060.zSystem
,zType
,webGMR_DownloadPageInsSel060.zCheckWithinGroup
,webGMR_DownloadPageInsSel060.Number
,webGMR_DownloadPageInsSel060.zNumber
,zMaster
,zSubordinate
,zLeadSubordinate
,zDuplicate
,zSubordinateTo
,zDuplicateTo
,zID
,zAttribute01
,zAttribute02
,zAttribute03
,zAttribute04
,zAttribute05
,zAttribute06
,zAttribute07
,zAttribute08
,zAttribute09
,zAttribute10
,zAttribute11
,zAttribute12
,zAttribute13
,zAttribute14
,zAttribute15
,zAttribute16
,zAttribute17
,zAttribute18
,zAttribute19
,zAttribute20
,zAttribute21
,zAttribute22
,zAttribute23
,zAttribute24
,zAttribute25
,zAttribute26
,zAttribute27
,zAttribute28
,zAttribute29
,zAttribute30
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
,Status
,webGMR_DownloadPageInsSel060.AddedBy
,webGMR_DownloadPageInsSel060.AddedOn
,webGMR_DownloadPageInsSel060.AddedVia
,webGMR_DownloadPageInsSel060.ChangedBy
,webGMR_DownloadPageInsSel060.ChangedOn
,webGMR_DownloadPageInsSel060.ChangedVia
,webGMR_DownloadPageInsSel060.boaStatus
,STCEG
,STCD1
,STCD2
,STCD3
,STCD4
,STCD5
,KNB1_LFB1_BUKRS1
,KNB1_LFB1_ZUAWA1
,KNB1_LFB1_AKONT1
,KNB1_LFB1_ALTKN1
,KNB1_LFB1_ZTERM1
,KNB1_LFB1_BEGRU1
,KNB1_LFB1_BUKRS2
,KNB1_LFB1_ZUAWA2
,KNB1_LFB1_AKONT2
,KNB1_LFB1_ALTKN2
,KNB1_LFB1_ZTERM2
,KNB1_LFB1_BEGRU2
,KNB1_LFB1_BUKRS3
,KNB1_LFB1_ZUAWA3
,KNB1_LFB1_AKONT3
,KNB1_LFB1_ALTKN3
,KNB1_LFB1_ZTERM3
,KNB1_LFB1_BEGRU3
,KNVV_LFM1_VKORG_EKORG1
,KNVV_LFM1_VTWEG1
,KNVV_LFM1_SPART1
,KNVV_LFM1_KDGRP_EKGRP1
,KNVV_LFM1_VWERK1
,KNVV_LFM1_KTGRD1
,KNVV_LFM1_WAERS1
,KNVV_LFM1_ZTERM1
,KNVV_LFM1_INCO11
,KNVV_LFM1_INCO21
,KNVV_LFM1_VKORG_EKORG2
,KNVV_LFM1_VTWEG2
,KNVV_LFM1_SPART2
,KNVV_LFM1_KDGRP_EKGRP2
,KNVV_LFM1_VWERK2
,KNVV_LFM1_KTGRD2
,KNVV_LFM1_WAERS2
,KNVV_LFM1_ZTERM2
,KNVV_LFM1_INCO12
,KNVV_LFM1_INCO22
,KNVV_LFM1_VKORG_EKORG3
,KNVV_LFM1_VTWEG3
,KNVV_LFM1_SPART3
,KNVV_LFM1_KDGRP_EKGRP3
,KNVV_LFM1_VWERK3
,KNVV_LFM1_KTGRD3
,KNVV_LFM1_WAERS3
,KNVV_LFM1_ZTERM3
,KNVV_LFM1_INCO13
,KNVV_LFM1_INCO23
,KNBK_LFBK_TIBAN_BANKS1
,KNBK_LFBK_TIBAN_BANKL1
,KNBK_LFBK_TIBAN_BANKN1
,KNBK_LFBK_TIBAN_IBAN1
,KNBK_LFBK_TIBAN_BKONT1
,KNBK_LFBK_TIBAN_BANKS2
,KNBK_LFBK_TIBAN_BANKL2
,KNBK_LFBK_TIBAN_BANKN2
,KNBK_LFBK_TIBAN_IBAN2
,KNBK_LFBK_TIBAN_BKONT2
,KNBK_LFBK_TIBAN_BANKS3
,KNBK_LFBK_TIBAN_BANKL3
,KNBK_LFBK_TIBAN_BANKN3
,KNBK_LFBK_TIBAN_IBAN3
,KNBK_LFBK_TIBAN_BKONT3

FROM webGMR_DownloadPageInsSel060
LEFT OUTER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_TaxNumbers
ON webGMR_DownloadPageInsSel060.zCheckWithinGroup = ztGMR_Appendix_TaxNumbers.zCheckWithinGroup
AND webGMR_DownloadPageInsSel060.zSource = ztGMR_Appendix_TaxNumbers.zSource
AND webGMR_DownloadPageInsSel060.Number = ztGMR_Appendix_TaxNumbers.Number

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_BankDetails_SAPS4I]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   view [dbo].[MatchReviewInput_BP_BankDetails_SAPS4I]


as

select 
 '' AS PrimaryKey 
,'' AS zSource 
,'' AS zSystem 
,'' AS zType 
,'' AS [PARTNER] 
,'' AS BANKS 
,'' AS BANKL 
,'' AS BANKN 
,'' AS BKONT
,'' AS IBAN
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_BankDetails_IDS900]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   view [dbo].[MatchReviewInput_BP_BankDetails_IDS900]


as

select 
 '' AS PrimaryKey 
,'' AS zSource 
,'' AS zSystem 
,'' AS zType 
,'' AS [PARTNER] 
,'' AS BANKS 
,'' AS BANKL 
,'' AS BANKN 
,'' AS BKONT
,'' AS IBAN
GO
/****** Object:  View [dbo].[MatchReviewInput_BP_BankDetails_Batch100]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[MatchReviewInput_BP_BankDetails_Batch100]
AS
SELECT * FROM [dbo].[MatchReviewInput_BP_BankDetails_IDS900]
UNION
SELECT * FROM [dbo].[MatchReviewInput_BP_BankDetails_SAPS4I]
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpdSel010]
AS
SELECT Number, zSameInstance, zSameInstanceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 1), '_', '')+'_'+ REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 2), '_', '') AS zSourceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zSameInstanceTo, 3), '_', '') AS NumberTo,
zASSOCIATION_GROUP_NUMBER, zID, zCheckWithinGroup, zSource
FROM ztGMR
WHERE zSameInstance = 1
AND zSplit = 1
AND zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UpdatezID_zSameInstanceSplitUpdSel]
AS 
SELECT webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zCheckWithinGroup, 
webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zASSOCIATION_GROUP_NUMBER,
webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zSource,  
webGMR_UpdatezID_zSameInstanceSplitUpdSel010.Number,  
webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zID, 
ztGMR.zID as zIDNew
FROM ztGMR 
INNER JOIN webGMR_UpdatezID_zSameInstanceSplitUpdSel010
ON  ztGMR.zSource = webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zSourceTo
AND ztGMR.Number = webGMR_UpdatezID_zSameInstanceSplitUpdSel010.NumberTo
AND ztGMR.zCheckWithinGroup = webGMR_UpdatezID_zSameInstanceSplitUpdSel010.zCheckWithinGroup
WHERE 
zMaster = 1 AND zConfirmed = 0 AND zSplit = 1
OR 
zSubordinate = 1 AND zConfirmed = 0 AND zSplit = 1
GO
/****** Object:  View [dbo].[webGMR_zSubordinateToListDistinctSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE View [dbo].[webGMR_zSubordinateToListDistinctSel010]
as
select distinct ztGMR.zCheckWithinGroup, zSubordinateTo 
from ztGMR
inner join xtGMR_Selection
ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup
where zSubordinateTo IS NOT NULL and zOneSubordinatePerMaster = 1
GO
/****** Object:  View [dbo].[webGMR_zSubordinateToListDistinctSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_zSubordinateToListDistinctSel]
AS
select ztGMR.zCheckWithinGroup, ztGMR.zSource, ztGMR.Number, ztGMR.zSubordinateTo
from ztGMR
inner join webGMR_zSubordinateToListDistinctSel010
on ztGMR.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel010.zCheckWithinGroup
and ztGMR.zSubordinateTo = webGMR_zSubordinateToListDistinctSel010.zSubordinateTo

GO
/****** Object:  View [dbo].[MatchReviewInput_BP_Taxes_Batch100]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[MatchReviewInput_BP_Taxes_Batch100]
AS
SELECT * FROM [dbo].[MatchReviewInput_BP_Taxes_IDS900]
UNION
SELECT * FROM [dbo].[MatchReviewInput_BP_Taxes_SAPS4I]
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroupsRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroupsRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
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
           END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_zSubordinateDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE VIEW [dbo].[webGMR_zSubordinateDcv]
AS
/*
Only this list of records can have the zSubordinate Flag active.
This is almost a copy of the webGMR_zSubordinateToList view, but without filtering on the zSubordinate = 1 to get all the records that do not have yet a zMaster or a zDuplicate flagged.
*/
  SELECT distinct  a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zASSOCIATION_GROUP_NUMBER 
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSubordinateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSubordinateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSubordinateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSubordinateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  
  /*20210623 CP: set in the vert. view of Flags Parameter zOneSubordinatePerMaster = 1 - only one Subordinate per Master can be set*/
  LEFT OUTER JOIN webGMR_zSubordinateToListDistinctSel 
				  ON a.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel.zCheckWithinGroup
				  AND (a.zSource <> webGMR_zSubordinateToListDistinctSel.zSource
				  OR a.Number <> webGMR_zSubordinateToListDistinctSel.Number)
				  AND b.zSource + N'_' + b.Number = webGMR_zSubordinateToListDistinctSel.zSubordinateTo

  WHERE  (a.zMaster = 0 and a.zDuplicate = 0 )
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) <> 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) <> 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND b.zMaster = 1 
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2)

 /*20210623: only relevant when zOneSubordinatePerMaster = 1*/
  AND webGMR_zSubordinateToListDistinctSel.zSubordinateTo IS NULL


GO
/****** Object:  View [dbo].[MatchReviewInput_BP_PurchNSalesOrg_Batch100]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[MatchReviewInput_BP_PurchNSalesOrg_Batch100]
AS
SELECT * FROM [dbo].[MatchReviewInput_BP_PurchNSalesOrg_IDS900]
UNION
SELECT * FROM [dbo].[MatchReviewInput_BP_PurchNSalesOrg_SAPS4I]
GO
/****** Object:  View [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010]
AS
SELECT zCheckWithinGroup, COUNT(*) AS RecordCount, zASSOCIATION_GROUP_NUMBER, zType
FROM dbo.ztGMR
WHERE zASSOCIATION_GROUP_NUMBER > 0 AND ztGMR.zSubordinate = 1 AND ISNULL(ztGMR.zSubordinateTo, '') = ''
AND zReadyForReview = 0 AND zConfirmed = 0
GROUP BY zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, zType
GO
/****** Object:  View [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015]
AS
SELECT ztGMR.zCheckWithinGroup, ztGMR.Number, ztGMR.zASSOCIATION_GROUP_NUMBER, webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010.zType
FROM dbo.ztGMR INNER JOIN webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010
ON ztGMR.zCheckWithinGroup = webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel010.zASSOCIATION_GROUP_NUMBER
WHERE        ztGMR.zASSOCIATION_GROUP_NUMBER > 0 AND ztGMR.zSubordinate = 1 AND ISNULL(ztGMR.zSubordinateTo, '') = ''
AND zReadyForReview = 0 AND zConfirmed = 0

GO
/****** Object:  View [dbo].[webGMRSystemSelectionHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRSystemSelectionHor]
AS
SELECT DISTINCT UserEmail boaUserEmail, xtGMR_Selection.zCheckWithinGroup, Comment, zSystem
FROM dbo.xtGMR_Selection
INNER JOIN boaUserzCheckWithinGroupSel
ON xtGMR_Selection.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zSubordinateToList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE VIEW [dbo].[webGMR_zSubordinateToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zSubordinate,
         b.zSource + N'_' + b.Number                     AS zSubordinateTo, 
         a.zASSOCIATION_GROUP_NUMBER, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSubordinateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSubordinateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSubordinateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSubordinateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  
  /*20210623 CP: set in the vert. view of Flags Parameter zOneSubordinatePerMaster = 1 - only one Subordinate per Master can be set*/
LEFT OUTER JOIN webGMR_zSubordinateToListDistinctSel 
				  ON a.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel.zCheckWithinGroup
				  AND (a.zSource <> webGMR_zSubordinateToListDistinctSel.zSource
				  OR a.Number <> webGMR_zSubordinateToListDistinctSel.Number)
				  AND b.zSource + N'_' + b.Number = webGMR_zSubordinateToListDistinctSel.zSubordinateTo
				  

  WHERE  a.zSubordinate = 1 
  --AND a.zReadyForReview <> 1 
  --AND a.zConfirmed <> 1 
  AND a.zSplit <> 1
  --AND b.zReadyForReview <> 1 
  --AND b.zConfirmed <> 1 
  AND b.zSplit <> 1
  AND xtGMR_Selection.zFreeze = 0
  AND b.zMaster = 1 
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2)

 /*20210623: only relevant when zOneSubordinatePerMaster = 1*/
  AND webGMR_zSubordinateToListDistinctSel.zSubordinateTo IS NULL
  
GO
/****** Object:  View [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020]
AS
SELECT zCheckWithinGroup, COUNT(*) AS RecordCount, zASSOCIATION_GROUP_NUMBER--, zType
FROM dbo.ztGMR
WHERE zASSOCIATION_GROUP_NUMBER > 0 AND zMaster = 1 
AND zReadyForReview = 0 AND zConfirmed = 0
GROUP BY zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER--, zType
HAVING (COUNT(*) = 1)
GO
/****** Object:  View [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025]
AS
SELECT ztGMR.zCheckWithinGroup, ztGMR.Number, ztGMR.zASSOCIATION_GROUP_NUMBER
, zID--, webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020.zType
FROM dbo.ztGMR INNER JOIN webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020
ON ztGMR.zCheckWithinGroup = webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020.zASSOCIATION_GROUP_NUMBER
--AND dbo.ztGMR.zType = webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel020.zType
/*Give out only Master that have no related other record: check if zSubordinateTo = zID -> if yes, then it is not allowed --> WHERE clause IS NULL*/
LEFT OUTER JOIN webGMR_zSubordinateToListDistinctSel 
ON  ztGMR.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel.zCheckWithinGroup
AND ztGMR.zSource = webGMR_zSubordinateToListDistinctSel.zSource
AND ztGMR.Number = webGMR_zSubordinateToListDistinctSel.Number
WHERE ztGMR.zASSOCIATION_GROUP_NUMBER > 0 AND zMaster = 1 
AND zReadyForReview = 0 AND zConfirmed = 0
AND webGMR_zSubordinateToListDistinctSel.Number IS NULL

GO
/****** Object:  View [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel]
AS

SELECT dbo.ztGMR.zSource, dbo.ztGMR.zCheckWithinGroup, dbo.ztGMR.Number, dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, 
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015.Number AS SubNumber, 
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.Number AS MasNumber, dbo.ztGMR.zSubordinateTo, 
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.zID AS zSubordinateToNew, dbo.ztGMR.zID, 
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.zID AS zIDNew
FROM     dbo.ztGMR INNER JOIN
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015 ON 
                  dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015.zCheckWithinGroup AND 
                  dbo.ztGMR.zASSOCIATION_GROUP_NUMBER = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015.zASSOCIATION_GROUP_NUMBER AND 
                  dbo.ztGMR.Number = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel015.Number 
				  INNER JOIN
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025 ON 
                  dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.zCheckWithinGroup AND 
                  dbo.ztGMR.zASSOCIATION_GROUP_NUMBER = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.zASSOCIATION_GROUP_NUMBER 
				  INNER JOIN
                  dbo.webGMR_zSubordinateToList ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_zSubordinateToList.zCheckWithinGroup AND 
				  dbo.ztGMR.Number = dbo.webGMR_zSubordinateToList.Number AND 
                  dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel025.zID = dbo.webGMR_zSubordinateToList.zSubordinateTo AND 
                  dbo.ztGMR.zSource = dbo.webGMR_zSubordinateToList.zSource

GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010]
/*
Author:			Carole Popp
Date:			20210218
Description:	Order by first the zSystem or zType, then maximal filled fields and then the minimum Number number
New 20221026:	zSystem included
*/
AS
SELECT        zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, zType, Number, zSystem,
CAST(
ROW_NUMBER() OVER(PARTITION BY zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER   ORDER BY 
 CASE zType
WHEN 'LFA1' THEN 1
WHEN 'SUPP' THEN 2
WHEN 'KNA1' THEN 3
WHEN 'CUST' THEN 4
ELSE 5
END
,MAX(LEN(ISNULL(zAttribute01, '') + ISNULL(zAttribute02, '') + ISNULL(zAttribute03, '') + ISNULL(zAttribute04, '') + ISNULL(zAttribute05, '') + ISNULL(zAttribute06, '') 
      + ISNULL(zAttribute07, '') + ISNULL(zAttribute08, '') + ISNULL(zAttribute09, '') + ISNULL(zAttribute10, '') + ISNULL(zAttribute11, '')))
, MIN(Number)
                                        
                                        ) 
                                   AS INT) 
                                         AS [BEST_RECORD_RANKING]
  
FROM  dbo.ztGMR
GROUP BY zCheckWithinGroup, zASSOCIATION_GROUP_NUMBER, zType, Number, zSystem
HAVING (ZASSOCIATION_GROUP_NUMBER > 0)


GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel]
AS
SELECT        
  ztGMR.zCheckWithinGroup
, ztGMR.ASSOCIATION_GROUP_NUMBER
, ztGMR.ZASSOCIATION_GROUP_NUMBER
, ztGMR.zType
, ztGMR.Number
, ztGMR.ASSOCIATION_GROUP_RANK
,CASE WHEN BEST_RECORD_RANKING = 1 THEN 'M' ELSE 'S' END AS ASSOCIATION_GROUP_RANKNew
FROM dbo.ztGMR 
INNER JOIN webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010
ON  ztGMR.zType = webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010.zType
AND ztGMR.zCheckWithinGroup = webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010.zCheckWithinGroup
AND ztGMR.Number = webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010.Number
AND ztGMR.zSystem = webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel010.zSystem

GO
/****** Object:  View [dbo].[webGMR_Report_CountAssignedGroupsRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountAssignedGroupsRecordsHor]
AS


SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zConfirmed = 0 )

			   /*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
                      --AND ( dbo.ztGMR.zReadyForReview = 0 )
					  AND ((dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND zReadyForReview = 0) OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0))

                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

/*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
INNER JOIN dbo.xtGMR_Selection ON dbo.ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_BPDD_zTypeBPSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_BPDD_zTypeBPSel]
AS
SELECT ztGMR.zSource, ztGMR.zSystem, ztGMR.zType, ztGMR.zCheckWithinGroup, ztGMR.Number, ztGMR.zNumber, ztGMR.zMaster, ztGMR.zSubordinate, ztGMR.zSubordinateTo, ztGMR.zDuplicate, ztGMR.zDuplicateTo, ztGMR.zLeadSubordinate, ztGMR.zID, xtGMR_Selection.zReviewType, ztGMR.[Status], ASSOCIATION_GROUP_NUMBER, zASSOCIATION_GROUP_NUMBER
FROM   dbo.ztGMR 
INNER JOIN dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup
WHERE  xtGMR_Selection.zReviewType = 'BPDD'
AND zType = 'BP'
GO
/****** Object:  View [dbo].[webztGMR_Comments_LastCommentBySubjectSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webztGMR_Comments_LastCommentBySubjectSel010]
AS
SELECT        MAX(ID) AS ID, zSource, Number, zCheckWithinGroup
FROM            dbo.ztGMR_Comments
GROUP BY zSource, Number, zCheckWithinGroup
GO
/****** Object:  View [dbo].[webztGMR_Comments_LastCommentBySubjectSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webztGMR_Comments_LastCommentBySubjectSel]
AS
SELECT        dbo.ztGMR_Comments.ID, dbo.ztGMR_Comments.zSource, dbo.ztGMR_Comments.Number, dbo.ztGMR_Comments.zCheckWithinGroup, dbo.ztGMR_Comments.Subject
FROM            dbo.ztGMR_Comments INNER JOIN
                         dbo.webztGMR_Comments_LastCommentBySubjectSel010 ON dbo.ztGMR_Comments.zSource = dbo.webztGMR_Comments_LastCommentBySubjectSel010.zSource AND 
                         dbo.ztGMR_Comments.Number = dbo.webztGMR_Comments_LastCommentBySubjectSel010.Number AND 
                         dbo.ztGMR_Comments.ID = dbo.webztGMR_Comments_LastCommentBySubjectSel010.ID AND 
                         dbo.ztGMR_Comments.zCheckWithinGroup = dbo.webztGMR_Comments_LastCommentBySubjectSel010.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMRHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







/*CP 20251118 Validator2 and 3 added
  CP 20251119 BPDD conditions added
  
  */


CREATE   VIEW [dbo].[webGMRHor]
AS
  SELECT          DISTINCT dbo.ztGMR.Status,
                  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
				  dbo.ztGMR.zReviewType,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zNumber,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zMaster,
                  dbo.ztGMR.zSubordinate,
                  dbo.ztGMR.zLeadSubordinate,
                  dbo.ztGMR.zDuplicate,
				  dbo.ztGMR.zSameInstance,
                  dbo.ztGMR.zSubordinateTo,
                  dbo.ztGMR.zDuplicateTo,
				  dbo.ztGMR.zSameInstanceTo,
                  dbo.ztGMR.zID,
				  dbo.ztGMR.FlagAttribute01,
                  dbo.ztGMR.zAttribute01,
				  dbo.ztGMR.FlagAttribute02,
				  dbo.ztGMR.zAttribute02,
				  dbo.ztGMR.FlagAttribute03,
				  dbo.ztGMR.zAttribute03,
				  dbo.ztGMR.FlagAttribute04,
				  dbo.ztGMR.zAttribute04,
				  dbo.ztGMR.FlagAttribute05,
				  dbo.ztGMR.zAttribute05,
				  dbo.ztGMR.FlagAttribute06,
				  dbo.ztGMR.zAttribute06,
				  dbo.ztGMR.FlagAttribute07,
				  dbo.ztGMR.zAttribute07,
				  dbo.ztGMR.FlagAttribute08,
				  dbo.ztGMR.zAttribute08,
				  dbo.ztGMR.FlagAttribute09,
				  dbo.ztGMR.zAttribute09,
				  dbo.ztGMR.FlagAttribute10,
				  dbo.ztGMR.zAttribute10,
				  dbo.ztGMR.FlagAttribute11,
				  dbo.ztGMR.zAttribute11,
				  dbo.ztGMR.FlagAttribute12,
				  dbo.ztGMR.zAttribute12,
				  dbo.ztGMR.FlagAttribute13,
				  dbo.ztGMR.zAttribute13,
				  dbo.ztGMR.FlagAttribute14,
				  dbo.ztGMR.zAttribute14,
				  dbo.ztGMR.FlagAttribute15,
				  dbo.ztGMR.zAttribute15,
				  dbo.ztGMR.FlagAttribute16,
				  dbo.ztGMR.zAttribute16,
				  dbo.ztGMR.FlagAttribute17,
				  dbo.ztGMR.zAttribute17,
				  dbo.ztGMR.FlagAttribute18,
				  dbo.ztGMR.zAttribute18,
				  dbo.ztGMR.FlagAttribute19,
				  dbo.ztGMR.zAttribute19,
				  dbo.ztGMR.FlagAttribute20,
				  dbo.ztGMR.zAttribute20,
				  dbo.ztGMR.FlagAttribute21,
				  dbo.ztGMR.zAttribute21,
				  dbo.ztGMR.FlagAttribute22,
				  dbo.ztGMR.zAttribute22,
				  dbo.ztGMR.FlagAttribute23,
				  dbo.ztGMR.zAttribute23,
				  dbo.ztGMR.FlagAttribute24,
				  dbo.ztGMR.zAttribute24,
				  dbo.ztGMR.FlagAttribute25,
				  dbo.ztGMR.zAttribute25,
				  dbo.ztGMR.FlagAttribute26,
				  dbo.ztGMR.zAttribute26,
				  dbo.ztGMR.FlagAttribute27,
				  dbo.ztGMR.zAttribute27,
				  dbo.ztGMR.FlagAttribute28,
				  dbo.ztGMR.zAttribute28,
				  dbo.ztGMR.FlagAttribute29,
				  dbo.ztGMR.zAttribute29,
				  dbo.ztGMR.FlagAttribute30,
				  dbo.ztGMR.zAttribute30,

				  dbo.ztGMR.zGroupAttribute01,
				  dbo.ztGMR.zGroupAttribute02,
				  dbo.ztGMR.zGroupAttribute03,
				  dbo.ztGMR.zGroupAttribute04,
				  dbo.ztGMR.zGroupAttribute05,

                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  'Assign To Me'                                                 AS AssignToMe,
                  'Undo Assignment'                                              AS UndoAssignment,
                  'MatchingReason'                                               AS MatchingReason,

				  /*START: Cust / Ven / BP Dedup / Consolidation*/
				  'BPRelatedCustomerOrSupplier'									 AS BPRelatedCustomerOrSupplier,
                  'CompanyCodeDetails'											 AS CompanyCodeDetails,
				  'TaxNumbers'													 AS TaxNumbers,
                  'PurchasingSalesOrganizationDetails'							 AS PurchasingSalesOrganizationDetails,
				  'PartnerFunctions'											 AS PartnerFunctions,
                  'BankDetails'													 AS BankDetails,
                  'ContactPersons'												 AS ContactPersons,
                  /*END: Cust / Ven / BP Dedup / Consolidation*/

				  /*START: Material Deduplication*/
				  'MaterialScoring'												 AS MaterialScoring,
				  'GeneralDetails'												 AS GeneralDetails,
				  'DescriptionsDetails'											 AS DescriptionsDetails,
				  'UnitOfMeasureDetails'										 AS UnitOfMeasureDetails,
				  'EANDetails'													 AS EANDetails,
				  'DMCClassificationDataDetails'							     AS DMCClassificationDataDetails,
                  'GlobalAttributeDetails'										 AS GlobalAttributeDetails,	
				  'ClassificationDataDetails'									 AS ClassificationDataDetails,
				  'PlantDetails'												 AS PlantDetails,
				  'StorageLocationDetails'										 AS StorageLocationDetails,
				  'ValuationDetails'											 AS ValuationDetails,
				  'POTextDetails'												 AS POTextDetails,
				  'PIRDetails'													 AS PIRDetails,
				  'PurchasingSourceListDetails'									 AS PurchasingSourceListDetails,
				  'SourceListDetails'											 AS SourceListDetails,
				  'BOMComponentDetails'											 AS BOMComponentDetails,
				  'RecipeBOMAllocationDetails'									 AS RecipeBOMAllocationDetails,
				  'PurchaseOrderDetails'										 AS PurchaseOrderDetails,
				  'ContractDetails'												 AS ContractDetails,
				  'SalesOrderDetails'											 AS SalesOrderDetails,
				  'MaterialToBOMLinkDetails'									 AS MaterialToBOMLinkDetails,
				  'QIRDetails'													 AS QIRDetails,	
				  'InspectionPlanDetails'										 AS InspectionPlanDetails,
				  'InspectionLotDetails'										 AS InspectionLotDetails,
				  'QMNotificationDetails'										 AS QMNotificationDetails,
				  /*END: Material Deduplication*/	

				  'CommentsByRecord'                                             AS CommentsByRecord,
                  'CommentsByIdentifiedGroups'                                   AS CommentsByIdentifiedGroups,
				  'ChangedAttributes'											 AS ChangedAttributes,
                  'DownloadGroup'                                                AS DownloadGroup,
				  'SetAllAsMaster'												 AS SetAllAsMaster,
                  'ToBeDoubleChecked'                                            AS ToBeDoubleChecked,
                  'UndoDoubleCheck'                                              AS UndoDoubleCheck,
				  'SendForValidation'											 AS SendForValidation,
				  'SendForValidation2'											 AS SendForValidation2,
				  'SendForValidation3'											 AS SendForValidation3,
                  'Submit For Review'                                            AS SubmitForReview,
                  'Confirm'                                                      AS [Confirm],
                  'Reject'                                                       AS Reject,
                  'Split'                                                        AS Split,
                  dbo.ztGMR.zMoveRecordToGroup,
                  'Move'                                                         AS [Move],
                  dbo.ztGMR.BoaStatus,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zSplit,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  dbo.ztGMR.zRejected,
                  dbo.ztGMR.zRejectedOn,
                  dbo.ztGMR.zRejectedBy,
                  dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS Last_Subject_Comment_By_Record,
                  dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
				  NULL AS Info,

				  /*Conditional Columns for validations of editable fields*/

				  xtGMR_Selection.zAttribute01 AS ValConditionAttribute01,
				  xtGMR_Selection.zAttribute02 AS ValConditionAttribute02,
				  xtGMR_Selection.zAttribute03 AS ValConditionAttribute03,
				  xtGMR_Selection.zAttribute04 AS ValConditionAttribute04,
				  xtGMR_Selection.zAttribute05 AS ValConditionAttribute05,
				  xtGMR_Selection.zAttribute06 AS ValConditionAttribute06,
				  xtGMR_Selection.zAttribute07 AS ValConditionAttribute07,
				  xtGMR_Selection.zAttribute08 AS ValConditionAttribute08,
				  xtGMR_Selection.zAttribute09 AS ValConditionAttribute09,
				  xtGMR_Selection.zAttribute10 AS ValConditionAttribute10,
				  xtGMR_Selection.zAttribute11 AS ValConditionAttribute11,
				  xtGMR_Selection.zAttribute12 AS ValConditionAttribute12,
				  xtGMR_Selection.zAttribute13 AS ValConditionAttribute13,
				  xtGMR_Selection.zAttribute14 AS ValConditionAttribute14,
				  xtGMR_Selection.zAttribute15 AS ValConditionAttribute15,
				  xtGMR_Selection.zAttribute16 AS ValConditionAttribute16,
				  xtGMR_Selection.zAttribute17 AS ValConditionAttribute17,
				  xtGMR_Selection.zAttribute18 AS ValConditionAttribute18,
				  xtGMR_Selection.zAttribute19 AS ValConditionAttribute19,
				  xtGMR_Selection.zAttribute20 AS ValConditionAttribute20,
				  xtGMR_Selection.zAttribute21 AS ValConditionAttribute21,
				  xtGMR_Selection.zAttribute22 AS ValConditionAttribute22,
				  xtGMR_Selection.zAttribute23 AS ValConditionAttribute23,
				  xtGMR_Selection.zAttribute24 AS ValConditionAttribute24,
				  xtGMR_Selection.zAttribute25 AS ValConditionAttribute25,
				  xtGMR_Selection.zAttribute26 AS ValConditionAttribute26,
				  xtGMR_Selection.zAttribute27 AS ValConditionAttribute27,
				  xtGMR_Selection.zAttribute28 AS ValConditionAttribute28,
				  xtGMR_Selection.zAttribute29 AS ValConditionAttribute29,
				  xtGMR_Selection.zAttribute30 AS ValConditionAttribute30


  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webztGMR_Comments_LastCommentBySubjectSel
                      ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR.zSource
                         AND dbo.webztGMR_Comments_LastCommentBySubjectSel.Number = dbo.ztGMR.Number
                         AND dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup
		 INNER JOIN dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup

		 /*CP 20251119 for BPDD conditions*/
		 LEFT OUTER JOIN webGMR_BPDD_zTypeBPSel
		 ON webGMR_BPDD_zTypeBPSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
		 AND webGMR_BPDD_zTypeBPSel.zReviewType = ztGMR.zReviewType
		 AND webGMR_BPDD_zTypeBPSel.zSystem = ztGMR.zSystem
		 AND webGMR_BPDD_zTypeBPSel.zNumber = ztGMR.zNumber

  WHERE  
  /*CP 20251119 for BPDD - only show the BP in the header and the linked Customer or Supplier if existing not. Those will be shown in the child pane. 
  All other logic for other zReviewTypes remain the same*/

  (/*include all records from all different zReviewType other than BPDD */
  (dbo.ztGMR.ASSOCIATION_GROUP_NUMBER > 0 AND ztGMR.zReviewType <> 'BPDD')

  OR
  /*BPDD specific conditions from here*/
  (dbo.ztGMR.ASSOCIATION_GROUP_NUMBER > 0 AND ztGMR.zReviewType = 'BPDD'

  AND 
  (
  ( /*Only include CUST or SUPP records if they do not have a related BP - and BP record with NO CUST or SUPP records*/
  (webGMR_BPDD_zTypeBPSel.zCheckWithinGroup IS NULL
  AND ztGMR.zType IN ('CUST', 'SUPP', 'BP')))

  OR
  (/*Include only the BP record when CUST or SUPP records exists of them*/
  webGMR_BPDD_zTypeBPSel.zCheckWithinGroup IS NOT NULL 
  AND ztGMR.zType NOT IN ('CUST', 'SUPP'))
		 ))
  )


  /*for testing*/
 --AND ztGMR.zCheckWithinGroup = 4100 
 --and ZASSOCIATION_GROUP_NUMBER = 2233


GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_Count_Sel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_Count_Sel]
AS
SELECT webGMRHor.zCheckWithinGroup 
                  ,webGMRHor.ZASSOCIATION_GROUP_NUMBER 
                  ,COUNT(*) AS Count 
                  ,SUM(CASE WHEN zType = 'BP' AND webGMRHor.zSystem <> isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountBP
                  ,SUM(CASE WHEN zType = 'SUPP' AND webGMRHor.zSystem <> isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountSupplier 
                  ,SUM(CASE WHEN zType = 'CUST' AND webGMRHor.zSystem <> isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountCustomer
                  ,SUM(CASE WHEN zType = 'BP' AND webGMRHor.zSystem = isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountBP_ViewOnly
                  --,SUM(CASE WHEN zType = 'SUPP' AND webGMRHor.zSystem = isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountSupplier_ViewOnly
                  --,SUM(CASE WHEN zType = 'CUST' AND webGMRHor.zSystem = isnull(xtGMR_Selection.zViewOnlySystem,'') THEN 1 ELSE 0 END) AS CountCustomer_ViewOnly

FROM dbo.webGMRHor
INNER JOIN xtGMR_Selection
                ON webGMRHor.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE ZASSOCIATION_GROUP_NUMBER > 0
GROUP BY ZASSOCIATION_GROUP_NUMBER, webGMRHor.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_InsSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_InsSel]
AS
SELECT sel.zCheckWithinGroup, sel.ZASSOCIATION_GROUP_NUMBER, sel.Count, sel.CountBP, sel.CountSupplier, sel.CountCustomer, sel.CountBP_ViewOnly
FROM webGMR_ASSOCIATION_GROUP_NUMBER_Count_Sel sel
LEFT JOIN ztGMR_ASSOCIATION_GROUP_NUMBER A  
	ON A.zCheckWithinGroup = sel.zCheckWithinGroup AND A.ZASSOCIATION_GROUP_NUMBER = sel.ZASSOCIATION_GROUP_NUMBER
WHERE A.zCheckWithinGroup is null
GO
/****** Object:  View [dbo].[webGMR_zSubordinateToNotUniqueVal010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE View [dbo].[webGMR_zSubordinateToNotUniqueVal010]
as
  select --ztGMR.zSource,
         ztGMR.zCheckWithinGroup,
         ztGMR.zID,
         ztGMR.zSubordinate,
         Count(*) as [Count]
  from   ztGMR
  inner join xtGMR_Selection
ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup
  where  zID is not null
         and ztGMR.zSubordinate = 1
		 and xtGMR_Selection.zOneSubordinatePerMaster = 1
		 and xtGMR_Selection.zLeadSubordinate = 0
  group  by --ztGMR.zSource,
            ztGMR.zCheckWithinGroup,
            ztGMR.zID,
            ztGMR.zSubordinate
  having Count(*) > 1  
GO
/****** Object:  View [dbo].[webGMR_zSubordinateToNotUniqueVal]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



 
CREATE View [dbo].[webGMR_zSubordinateToNotUniqueVal]
as
  select ztGMR.zSource,
         ztGMR.zCheckWithinGroup,
         ztGMR.Number,
		 ztGMR.zID
  from   ztGMR
  inner join webGMR_zSubordinateToNotUniqueVal010
  on ztGMR.zCheckWithinGroup = webGMR_zSubordinateToNotUniqueVal010.zCheckWithinGroup
  AND ztGMR.zID = webGMR_zSubordinateToNotUniqueVal010.zID
  AND ztGMR.zSubordinate = 1
GO
/****** Object:  View [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Selection_AutoIdentificationAndConfirmationFlagsUpdSel]
AS
/*Author: Carole Popp
Date: 20210812
Description: This is an example of an Auto Identification or Auto Confirmation condition.
1. the groups that have 2 records in it should go through the process
2. and it should contain a Customer and a Supplier in it
3. out of those groups, only the ones that did match on certain match groups with a specific percentage should go through the process (ltrim and rtrim have to be inserted for GROUP_SCORE fields)
4. out of those groups, only the one record that was most filled or has been decided by zType in the rank will be the master

Note: The subordinate should not be in the output of this view

*/
SELECT ztGMR.zCheckWithinGroup, ztGMR.zSource, ztGMR.Number, ztGMR.zType, ztGMR.ZASSOCIATION_GROUP_NUMBER, C.CountInGroup, ztGMR.GROUP_NUMBER01, ztgmr.GROUP_SCORE01, GROUP_SCORE02 FROM
ztGMR INNER JOIN
/*those groups with 2 records in it*/
 (SELECT count(*) AS CountInGroup, zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER
 FROM WRKMATCHREVIEW.dbo.ztGMR
 GROUP BY zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER
 HAVING count(*) = 2) AS C
 ON ztGMR.zCheckWithinGroup = C.zCheckWithinGroup
 AND ztGMR.ZASSOCIATION_GROUP_NUMBER = C.ZASSOCIATION_GROUP_NUMBER

 INNER JOIN
 /*two different types in group*/
 (SELECT DISTINCT A.zCheckWithinGroup, A.ZASSOCIATION_GROUP_NUMBER FROM WRKMATCHREVIEW.dbo.ztGMR AS A 
 INNER JOIN (SELECT DISTINCT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER FROM WRKMATCHREVIEW.dbo.ztGMR WHERE zType <> 'CUST') AS B
 ON A.zCheckWithinGroup = B.zCheckWithinGroup AND A.ZASSOCIATION_GROUP_NUMBER = B.ZASSOCIATION_GROUP_NUMBER
 WHERE A.zType <> 'SUPP') AS T
 ON ztGMR.zCheckWithinGroup = T.zCheckWithinGroup
 AND ztGMR.ZASSOCIATION_GROUP_NUMBER = T.ZASSOCIATION_GROUP_NUMBER

 /*if not Customer and Supplier, but others, then just take those in it without any */

/*those records that are shown in the group list already where the rank is M should be then zMaster = 1*/
INNER JOIN webGMR_ASSOCIATION_GROUP_RANK_RedefineUpdSel AS RankNumber
ON ztGMR.zCheckWithinGroup = RankNumber.zCheckWithinGroup
AND ztGMR.Number = RankNumber.Number
AND ztGMR.zType = RankNumber.zType
WHERE RankNumber.ASSOCIATION_GROUP_RANKNew = 'M'

/*those groups that have had equal or more than 95 percent in the matching of xy group or have an exact match in the second group*/
AND 
(ztGMR.zType IN ('CUST', 'SUPP') AND (ltrim(rtrim(GROUP_SCORE01)) >= '95' OR ltrim(rtrim(GROUP_SCORE02)) = '100')
OR
ztGMR.zType IN ('MATN') /*AND etc.*/)

GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_ASSOCIATION_GROUP_NUMBER_UpdSel]
AS
SELECT A.zCheckWithinGroup
      ,A.ZASSOCIATION_GROUP_NUMBER
                  ,A.Count
                  ,new.Count as CountNew
                  ,A.CountBP
                  ,new.CountBP as CountBPNew
                  ,A.CountSupplier
                  ,new.CountSupplier as CountSupplierNew
                  ,A.CountCustomer
                  ,new.CountCustomer as CountCustomerNew
                  ,A.CountBP_ViewOnly
                  ,new.CountBP_ViewOnly as CountBP_ViewOnlyNew
FROM webGMR_ASSOCIATION_GROUP_NUMBER_Count_Sel new
INNER JOIN ztGMR_ASSOCIATION_GROUP_NUMBER A  
                ON A.zCheckWithinGroup = new.zCheckWithinGroup AND A.ZASSOCIATION_GROUP_NUMBER = new.ZASSOCIATION_GROUP_NUMBER
-- Only update if there is a difference
WHERE A.Count <> new.Count
OR isnull(A.CountBP,9999) <> new.CountBP
OR isnull(A.CountSupplier,9999) <> new.CountSupplier 
OR isnull(A.CountCustomer,9999) <> new.CountCustomer
OR isnull(A.CountBP_ViewOnly,9999) <> new.CountBP_ViewOnly
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[boaUserGMRSecurityDefinitionValueSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[boaUserGMRSecurityDefinitionValueSel] AS 

SELECT	DISTINCT xtGMR_SecurityRoles.zCheckWithinGroup,
		xtGMR_SecurityRolesUser.UserID,
		xtGMR_SecurityRolesUser.UserEmail,
		xtGMR_SecurityRoles.SecurityDefinitionValue,
		xtGMR_SecurityRolesUser.IsReviewer,		
		xtGMR_SecurityRolesUser.IsApprover
FROM	WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
		INNER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
		ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
		AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName

GO
/****** Object:  View [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   VIEW [dbo].[webGMR_ASSOCIATION_GROUP_NUMBERSel]
AS
SELECT  ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, [Count], CountBP, CountSupplier, CountCustomer, 
                                                                  CASE 
                                                                  WHEN zReviewType = 'BPCO' THEN 
                                                                  'Supp.: '
                  + CONVERT(nvarchar(10), CountSupplier)
                  + ' / Cust.: '
                  + CONVERT(nvarchar(10), CountCustomer)
                                                                  WHEN zReviewType = 'BPDD' THEN 
                                                                  'BP: '
                                                                  + CONVERT(nvarchar(10), CountBP)
                                                                  -- + CONVERT(nvarchar(10), CountBP + CountBP_ViewOnly)
                                                                  + ' / Supp: ' + CONVERT(nvarchar(10), CountSupplier)
                  + ' / Cust: ' + CONVERT(nvarchar(10), CountCustomer)
                                                                  + CASE WHEN isnull(zViewOnlySystem,'') <> '' AND CountBP_ViewOnly > 0 THEN ' / ' + zViewOnlySystem + ': ' + CONVERT(nvarchar(10), CountBP_ViewOnly) ELSE '' END
                                                                  END AS DetailsCount
                                                                  ,Cluster
                                                                  ,ClusterReviewerUserID
                                                                  ,ClusterDoubleCheckerUserID
                                                                  ,ClusterValidatorUserID
                                                                  ,ClusterValidator2UserID
                                                                  ,ClusterValidator3UserID
                                                                  ,ClusterApproverUserID
                                                                  ,ClusterPowerUserUserID
                                                                  ,ClusterAdminUserID
                                                                  ,GroupPriority
FROM   dbo.ztGMR_ASSOCIATION_GROUP_NUMBER
INNER JOIN xtGMR_Selection
ON ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
--where ztGMR_ASSOCIATION_GROUP_NUMBER.zCheckWithinGroup  = 410 and zAssociation_Group_number = 539
GO
/****** Object:  View [dbo].[webGMRGroupsAllGroupsDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRGroupsAllGroupsDcv]
AS
  SELECT  dbo.ztGMR.zSource,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSplit,
                  CASE
                    WHEN (dbo.ztGMR.zReadyForReview = 1
                          OR dbo.ztGMR.zConfirmed = 1) AND dbo.ztGMR.zAssignedTo IS NOT NULL THEN 0
                    ELSE 1
                  END                                                                   AS boaEdit,

 
				  /*New for Level03 - it checks if the user is in Level02 for a single value, when it's the same in Level03 then the user is allowed to edit the record*/
				  ztGMR.zHierarchyLevel01,
				  ztGMR.zHierarchyLevel02,
				  ztGMR.zHierarchyLevel03,
				  ztGMR.zHierarchyLevel04,
 
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zReadyForReview,
                  dbo.boaUserzCheckWithinGroupSel.UserEmail as boaUserEmail
  FROM   dbo.ztGMR

 
         INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
         LEFT OUTER JOIN webGMR_ASSOCIATION_GROUP_NUMBERSel
					  ON ztGMR.zCheckWithinGroup = webGMR_ASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
					  AND ztGMR.ZASSOCIATION_GROUP_NUMBER = webGMR_ASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
		 /* removed for SKP, solution to be found
		 LEFT OUTER JOIN dbo.boaUserGMRDisplayOnlySel ON boaUserzCheckWithinGroupSel.UserID = boaUserGMRDisplayOnlySel.UserID
		 */
 
		 INNER JOIN dbo.xtGMR_Selection
                 ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup
 
		 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level02Check
				 ON ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue
				 AND boaUserzCheckWithinGroupSel.UserID = Level02Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level02Check.zCheckWithinGroup
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level03Check
				 ON ztGMR.zHierarchyLevel03 = Level03Check.SecurityDefinitionValue /*Level03 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserID = Level03Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level03Check.zCheckWithinGroup
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level04Check
				 ON ztGMR.zHierarchyLevel04 = Level04Check.SecurityDefinitionValue /*Level04 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserID = Level04Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level04Check.zCheckWithinGroup
  WHERE  ztGMR.ASSOCIATION_GROUP_RANK = 'M'
         AND ztGMR.zSplit = 0
 
 
GO
/****** Object:  View [dbo].[webGMRDownloadPageAllOpenGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMRDownloadPageAllOpenGroupsHor]
AS
SELECT
       ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR_DownloadPage.[zCheckWithinGroup]
      ,ztGMR_DownloadPage.[zSource]
      ,ztGMR_DownloadPage.[zSystem]
      ,ztGMR_DownloadPage.[zType]
      ,ztGMR_DownloadPage.Number
      ,ztGMR.[zMaster]
      ,ztGMR.[zSubordinate]
	  ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.zAttribute01
      ,ztGMR.zAttribute02
      ,ztGMR.zAttribute03
      ,ztGMR.zAttribute04
      ,ztGMR.zAttribute05
      ,ztGMR.zAttribute06
      ,ztGMR.zAttribute07
      ,ztGMR.zAttribute08
      ,ztGMR.zAttribute09
      ,ztGMR.zAttribute10
      ,ztGMR.zAttribute11
      ,ztGMR.zAttribute12
      ,ztGMR.zAttribute13
      ,ztGMR.zAttribute14
      ,ztGMR.zAttribute15
      ,ztGMR.zAttribute16

      /*Company Codes*/
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA1
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT1
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM1
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU1
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA2
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT2
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM2
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU2
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA3
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT3
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM3
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU3

 

      /*Purchase/Sales Org.*/
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG1
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG1         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP1
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD1         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS1         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM1         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO11         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO21         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG2
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG2         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP2
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD2         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS2         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM2         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO12         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO22         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG3
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG3         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP3
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD3         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS3         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM3         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO13         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO23         

 

      /*Bank Details*/
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN1 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN2 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN3 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT3

 


      ,ztGMR_DownloadPage.[GROUP_NUMBER01]
      ,ztGMR_DownloadPage.[GROUP_SCORE01]
      ,ztGMR_DownloadPage.[GROUP_NUMBER02]
      ,ztGMR_DownloadPage.[GROUP_SCORE02]
      ,ztGMR_DownloadPage.[GROUP_NUMBER03]
      ,ztGMR_DownloadPage.[GROUP_SCORE03]
      ,ztGMR_DownloadPage.[GROUP_NUMBER04]
      ,ztGMR_DownloadPage.[GROUP_SCORE04]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER05]
	  ,ztGMR_DownloadPage.[GROUP_SCORE05]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER06]
	  ,ztGMR_DownloadPage.[GROUP_SCORE06]

 


      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[Status]
      ,ztGMR.[AddedBy]
      ,ztGMR.[AddedOn]
      ,ztGMR.[AddedVia]
      ,ztGMR.[ChangedBy]
      ,ztGMR.[ChangedOn]
      ,ztGMR.[ChangedVia]
      ,ztGMR.[boaStatus]

      ,dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS Last_Subject_Comment_By_Record


 FROM ztGMR_DownloadPage
 INNER JOIN ztGMR
 ON  ztGMR.zCheckWithinGroup = ztGMR_DownloadPage.zCheckWithinGroup
 AND ztGMR.zSource = ztGMR_DownloadPage.zSource
 AND ztGMR.Number = ztGMR_DownloadPage.Number
LEFT OUTER JOIN 
dbo.webztGMR_Comments_LastCommentBySubjectSel
ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR_DownloadPage.zCheckWithinGroup
AND  dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR_DownloadPage.zSource
AND dbo.webztGMR_Comments_LastCommentBySubjectSel.Number = dbo.ztGMR_DownloadPage.Number

WHERE ztGMR.zConfirmed = 0

 


GO
/****** Object:  View [dbo].[webGMR_Selection_BPDD_MasterSystem_SubordinateDuplicateIdentification_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE VIEW [dbo].[webGMR_Selection_BPDD_MasterSystem_SubordinateDuplicateIdentification_UpdSel]
AS

-- Author:		John Furzeman
-- Date:		21 Nov 2025
-- Description:	Update subordinates of S/4 BP. This includes both the S/4 CUST/SUPP and the loaded legacy records 
-- Update:		20260512 - CP - the linked CUST and SUPP follow the BP record. Should be registered in the OnValidate event

SELECT ztGMR.zCheckWithinGroup
      ,CONCAT (ztGMR.zSource, '_', ztGMR.Number) as RecordID 
	  ,ztGMR.zMaster
	  ,0 as zMasterNew
	  ,ztGMR.zSubordinate
	  ,CASE WHEN BP.zMaster = 1 OR BP.zMaster = 0 AND BP.zSubordinate = 0 AND BP.zDuplicate = 0 THEN 1 ELSE BP.zSubordinate END zSubordinateNew
	  ,ztGMR.zSubordinateTo
	  ,CASE WHEN BP.zMaster = 1 OR BP.zMaster = 0 AND BP.zSubordinate = 0 AND BP.zDuplicate = 0 THEN BP.zID ELSE BP.zSubordinateTo END as zSubordinateToNew
	  ,ztGMR.zDuplicate
	  ,BP.zDuplicate zDuplicateNew
	  ,ztGMR.zDuplicateTo
	  ,BP.zDuplicateTo zDuplicateToNew
	  ,ztGMR.ASSOCIATION_GROUP_NUMBER
	  ,BP.ASSOCIATION_GROUP_NUMBER as ASSOCIATION_GROUP_NUMBERNew
	  ,ztGMR.zASSOCIATION_GROUP_NUMBER
	  ,BP.zASSOCIATION_GROUP_NUMBER as zASSOCIATION_GROUP_NUMBERNew
	  ,ztGMR.zID
	  ,BP.zID as zIDNew
	  ,ztGMR.[Status]
      ,'CranSoft.Status.Running' as StatusNew
	   
FROM ztGMR
INNER JOIN webGMR_BPDD_zTypeBPSel as BP ON BP.zCheckWithinGroup = ztGMR.zCheckWithinGroup and BP.zNumber = ztGMR.zNumber

WHERE isnull(ztGMR.zNumber,'') <> ''	-- S/4 CUST/SUPP or loaded legacy records
AND ztGMR.zSource <> BP.zSource			-- ignore the master BPs
AND (isnull(ztGMR.zID,'') <> BP.zID --when not the same zID
OR (BP.zMaster = 1 AND isnull(ztGMR.zID,'') <> BP.zID) --when Master, but the linked CUST or SUPP has not the same ID et
OR (BP.zMaster = 0 AND (BP.zSubordinate <> ztGMR.zSubordinate AND BP.zDuplicate <> ztGMR.zDuplicate)) --when the BP record is a Sub or Dup
)

GO
/****** Object:  View [dbo].[webGMR_Selection_BPDD_MasterSystem_MasterIdentification_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_Selection_BPDD_MasterSystem_MasterIdentification_UpdSel]
AS
SELECT ztGMR.zCheckWithinGroup
      ,CONCAT (ztGMR.zSource, '_', ztGMR.Number) as RecordID 
	  ,ztGMR.zMaster
      ,1 as zMasterNew
	  ,ztGMR.zID
	  ,CONCAT(ztGMR.zSource,'_',ztGMR.Number) as zIDNew
	  ,ztGMR.[Status]
      ,'CranSoft.Status.Running' as StatusNew
FROM ztGMR 
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
INNER JOIN webGMR_BPDD_zTypeBPSel BP ON BP.zCheckWithinGroup = ztGMR.zCheckWithinGroup AND BP.zSource = ztGMR.zSource AND BP.Number = ztGMR.Number
WHERE ztGMR.zMaster <> 1 
OR isnull(ztGMR.[Status],'') <> 'CranSoft.Status.Running' 
OR isnull(ztGMR.zID,'') <> CONCAT(ztGMR.zSource,'_',ztGMR.zNumber)

GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedDuplicateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*ConfirmedDuplicate*/

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedDuplicateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Selection_BPDD_MasterSystem_SubordinateIdentification_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE   VIEW [dbo].[webGMR_Selection_BPDD_MasterSystem_SubordinateIdentification_UpdSel]
AS

-- Author:		John Furzeman
-- Date:		21 Nov 2025
-- Description:	Update subordinates of S/4 BP. This includes both the S/4 CUST/SUPP and the loaded legacy records 

SELECT ztGMR.zCheckWithinGroup
      ,CONCAT (ztGMR.zSource, '_', ztGMR.Number) as RecordID 
	  ,ztGMR.zMaster
	  ,0 as zMasterNew
	  ,ztGMR.zSubordinate
	  ,1 as zSubordinateNew
	  ,ztGMR.zSubordinateTo
	  ,BP.zID as zSubordinateToNew
	  ,ztGMR.zDuplicate
	  ,0 as zDuplicateNew
	  ,ztGMR.zDuplicateTo
	  ,NULL as zDuplicateToNew
	  ,ztGMR.ASSOCIATION_GROUP_NUMBER
	  ,BP.ASSOCIATION_GROUP_NUMBER as ASSOCIATION_GROUP_NUMBERNew
	  ,ztGMR.zASSOCIATION_GROUP_NUMBER
	  ,BP.zASSOCIATION_GROUP_NUMBER as zASSOCIATION_GROUP_NUMBERNew
	  ,ztGMR.zID
	  ,BP.zID as zIDNew
	  ,ztGMR.[Status]
      ,'CranSoft.Status.Running' as StatusNew
	   
FROM ztGMR
INNER JOIN webGMR_BPDD_zTypeBPSel as BP ON BP.zCheckWithinGroup = ztGMR.zCheckWithinGroup and BP.zNumber = ztGMR.zNumber

WHERE isnull(ztGMR.zNumber,'') <> ''	-- S/4 CUST/SUPP or loaded legacy records
AND ztGMR.zSource <> BP.zSource			-- ignore the master BPs
AND isnull(ztGMR.zID,'') <> BP.zID

GO
/****** Object:  View [dbo].[webGMRDownloadPageAutoConfirmedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMRDownloadPageAutoConfirmedHor]
AS
SELECT
        ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR_DownloadPage.[zCheckWithinGroup]
      ,ztGMR_DownloadPage.[zSource]
      ,ztGMR_DownloadPage.[zSystem]
      ,ztGMR_DownloadPage.[zType]
      ,ztGMR_DownloadPage.Number
      ,ztGMR.[zMaster]
      ,ztGMR.[zSubordinate]
	  ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.zAttribute01
      ,ztGMR.zAttribute02
      ,ztGMR.zAttribute03
      ,ztGMR.zAttribute04
      ,ztGMR.zAttribute05
      ,ztGMR.zAttribute06
      ,ztGMR.zAttribute07
      ,ztGMR.zAttribute08
      ,ztGMR.zAttribute09
      ,ztGMR.zAttribute10
      ,ztGMR.zAttribute11
      ,ztGMR.zAttribute12
      ,ztGMR.zAttribute13
      ,ztGMR.zAttribute14
      ,ztGMR.zAttribute15
      ,ztGMR.zAttribute16

 

      /*Company Codes*/
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA1
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT1
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM1
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU1
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA2
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT2
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM2
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU2
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA3
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT3
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM3
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU3

 

      /*Purchase/Sales Org.*/
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG1
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG1         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP1
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD1         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS1         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM1         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO11         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO21         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG2
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG2         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP2
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD2         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS2         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM2         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO12         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO22         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG3
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG3         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP3
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD3         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS3         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM3         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO13         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO23         

 

      /*Bank Details*/
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN1 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN2 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN3 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT3

 


      ,ztGMR_DownloadPage.[GROUP_NUMBER01]
      ,ztGMR_DownloadPage.[GROUP_SCORE01]
      ,ztGMR_DownloadPage.[GROUP_NUMBER02]
      ,ztGMR_DownloadPage.[GROUP_SCORE02]
      ,ztGMR_DownloadPage.[GROUP_NUMBER03]
      ,ztGMR_DownloadPage.[GROUP_SCORE03]
      ,ztGMR_DownloadPage.[GROUP_NUMBER04]
      ,ztGMR_DownloadPage.[GROUP_SCORE04]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER05]
	  ,ztGMR_DownloadPage.[GROUP_SCORE05]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER06]
	  ,ztGMR_DownloadPage.[GROUP_SCORE06]
 


      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[Status]
      ,ztGMR.[AddedBy]
      ,ztGMR.[AddedOn]
      ,ztGMR.[AddedVia]
      ,ztGMR.[ChangedBy]
      ,ztGMR.[ChangedOn]
      ,ztGMR.[ChangedVia]
      ,ztGMR.[boaStatus]

 

      ,dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS Last_Subject_Comment_By_Record

 

 FROM ztGMR_DownloadPage
 INNER JOIN ztGMR
 ON  ztGMR.zCheckWithinGroup = ztGMR_DownloadPage.zCheckWithinGroup
 AND ztGMR.zSource = ztGMR_DownloadPage.zSource
 AND ztGMR.Number = ztGMR_DownloadPage.Number

 

LEFT OUTER JOIN 
dbo.webztGMR_Comments_LastCommentBySubjectSel
ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR_DownloadPage.zCheckWithinGroup
AND  dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR_DownloadPage.zSource
AND dbo.webztGMR_Comments_LastCommentBySubjectSel.Number = dbo.ztGMR_DownloadPage.Number

 

WHERE ztGMR.zReadyForReview = 1 AND ztGMR.zConfirmed = 1 AND ztGMR.zConfirmedBy = 'AutoConfirmation'

 


GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zDuplicateUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_UpdatezID_zDuplicateUpdSel010]
AS
SELECT Number, zDuplicate, zDuplicateTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 1), '_', '')+'_'+ REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 2), '_', '') AS zSourceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 3), '_', '') AS NumberTo,
zASSOCIATION_GROUP_NUMBER, zID, zCheckWithinGroup, zSource
FROM ztGMR
WHERE zDuplicate = 1
AND zASSOCIATION_GROUP_NUMBER > 0
--AND ISNULL(zConfirmed, 0) = 0
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zDuplicateUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UpdatezID_zDuplicateUpdSel]
AS 
SELECT webGMR_UpdatezID_zDuplicateUpdSel010.zCheckWithinGroup, 
webGMR_UpdatezID_zDuplicateUpdSel010.zASSOCIATION_GROUP_NUMBER,
webGMR_UpdatezID_zDuplicateUpdSel010.zSource,  
webGMR_UpdatezID_zDuplicateUpdSel010.Number,  
webGMR_UpdatezID_zDuplicateUpdSel010.zID, 

ztGMR.zID as zIDNew
FROM ztGMR INNER JOIN webGMR_UpdatezID_zDuplicateUpdSel010
ON ztGMR.zSource = webGMR_UpdatezID_zDuplicateUpdSel010.zSourceTo
AND ztGMR.Number = webGMR_UpdatezID_zDuplicateUpdSel010.NumberTo
AND ztGMR.zCheckWithinGroup = webGMR_UpdatezID_zDuplicateUpdSel010.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = webGMR_UpdatezID_zDuplicateUpdSel010.zASSOCIATION_GROUP_NUMBER
WHERE 
(zMaster = 1 --AND ISNULL(zConfirmed, 0) = 0
OR 
zSubordinate = 1 --AND  ISNULL(zConfirmed, 0) = 0

)
AND ztGMR.zID <> ISNULL(webGMR_UpdatezID_zDuplicateUpdSel010.zID, '')
GO
/****** Object:  View [dbo].[webGMR_Audit_LastzDoubleCheckSetTo1Sel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Audit_LastzDoubleCheckSetTo1Sel]
AS
SELECT * FROM (

	SELECT [boaAuditDateCreated]
		  ,[boaAuditUserID]
		  ,[zSource]
		  ,[zCheckWithinGroup]
		  ,[Number]
	      ,ROW_NUMBER() OVER (PARTITION BY [zCheckWithinGroup],[zSource],[Number] ORDER BY [boaAuditDateCreated] DESC) as rownum
	FROM [WRKMATCHREVIEW].[dbo].[ztGMR#Audit]
	INNER JOIN [WRKMATCHREVIEW].[dbo].[ztGMR#AuditProcedure] ON [ztGMR#Audit].boaAuditID = [ztGMR#AuditProcedure].boaAuditID
	where boaAuditProcedureName = 'webGMR_zDoubleCheckSetTo1Upd'

) A
WHERE rownum = 1
GO
/****** Object:  View [dbo].[webGMR_Audit_LastSentForValidationSetTo1Sel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Audit_LastSentForValidationSetTo1Sel]
AS
SELECT * FROM (

	SELECT [boaAuditDateCreated]
		  ,[boaAuditUserID]
		  ,[zSource]
		  ,[zCheckWithinGroup]
		  ,[Number]
	      ,ROW_NUMBER() OVER (PARTITION BY [zCheckWithinGroup],[zSource],[Number] ORDER BY [boaAuditDateCreated] DESC) as rownum
	FROM [WRKMATCHREVIEW].[dbo].[ztGMR#Audit]
	INNER JOIN [WRKMATCHREVIEW].[dbo].[ztGMR#AuditProcedure] ON [ztGMR#Audit].boaAuditID = [ztGMR#AuditProcedure].boaAuditID
	where boaAuditProcedureName = 'webGMR_zSentForValidationSetTo1Upd'

) A
WHERE rownum = 1
GO
/****** Object:  View [dbo].[webGMR_Audit_LastSentForValidation2SetTo1Sel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Audit_LastSentForValidation2SetTo1Sel]
AS
SELECT * FROM (

	SELECT [boaAuditDateCreated]
		  ,[boaAuditUserID]
		  ,[zSource]
		  ,[zCheckWithinGroup]
		  ,[Number]
	      ,ROW_NUMBER() OVER (PARTITION BY [zCheckWithinGroup],[zSource],[Number] ORDER BY [boaAuditDateCreated] DESC) as rownum
	FROM [WRKMATCHREVIEW].[dbo].[ztGMR#Audit]
	INNER JOIN [WRKMATCHREVIEW].[dbo].[ztGMR#AuditProcedure] ON [ztGMR#Audit].boaAuditID = [ztGMR#AuditProcedure].boaAuditID
	where boaAuditProcedureName = 'webGMR_zSentForValidation2SetTo1Upd'

) A
WHERE rownum = 1
GO
/****** Object:  View [dbo].[webGMR_Audit_LastSentForValidation3SetTo1Sel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Audit_LastSentForValidation3SetTo1Sel]
AS
SELECT * FROM (

	SELECT [boaAuditDateCreated]
		  ,[boaAuditUserID]
		  ,[zSource]
		  ,[zCheckWithinGroup]
		  ,[Number]
	      ,ROW_NUMBER() OVER (PARTITION BY [zCheckWithinGroup],[zSource],[Number] ORDER BY [boaAuditDateCreated] DESC) as rownum
	FROM [WRKMATCHREVIEW].[dbo].[ztGMR#Audit]
	INNER JOIN [WRKMATCHREVIEW].[dbo].[ztGMR#AuditProcedure] ON [ztGMR#Audit].boaAuditID = [ztGMR#AuditProcedure].boaAuditID
	where boaAuditProcedureName = 'webGMR_zSentForValidation3SetTo1Upd'

) A
WHERE rownum = 1
GO
/****** Object:  View [dbo].[webGMR_zDuplicateDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[webGMR_zDuplicateDcv]
AS
/*
Only this list of records can have the zDuplicate Flag active.
This is almost a copy of the webGMR_zDuplicateToList view, but without filtering on the zDuplicate = 1 flag to get all the records that do not have yet a zMaster or a zSubordinate flagged.
*/
  SELECT DISTINCT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zASSOCIATION_GROUP_NUMBER
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zDuplicateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zDuplicateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zDuplicateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zDuplicateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE (a.zMaster = 0 and a.zSubordinate = 0 ) 
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) <> 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) <> 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1) 

GO
/****** Object:  View [dbo].[webGMR_zSameInstanceDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zSameInstanceDcv]
AS
/*
Only this list of records can have the zSameInstance Flag active.
This is almost a copy of the webGMR_zSameInstanceToList view, but without filtering on the zSameInstance = 1 flag to get all the records that do not have yet a zMaster or a zSubordinate flagged.
*/
  SELECT DISTINCT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zASSOCIATION_GROUP_NUMBER
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSameInstanceToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSameInstanceToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSameInstanceToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSameInstanceToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE (a.zMaster = 0 and a.zSubordinate = 0 ) 
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) <> 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) <> 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1) 

GO
/****** Object:  View [dbo].[webGMRMasterWithLinkedSubordinateOrDuplicateSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRMasterWithLinkedSubordinateOrDuplicateSel]
AS
/*A Master that has a Duplicate assigned to it.*/

  SELECT distinct  a.zCheckWithinGroup,
		 a.zSource, 
		 a.zType,
         a.zSystem, 
		 a.Number,
		 a.zID
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
  AND a.zID = b.zID 
  
  WHERE  (a.zMaster = 1)
  AND (b.zSubordinate = 1 OR b.zDuplicate = 1)
  AND a.zConfirmed = 0
  AND b.zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMRSubordinateWithLinkedDuplicateSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRSubordinateWithLinkedDuplicateSel]
AS
/*A Subordinate that has a Duplicate assigned to it.*/

  SELECT distinct  a.zCheckWithinGroup,
		 a.zSource, 
		 a.zType,
         a.zSystem, 
		 a.Number,
		 a.zID
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
  AND a.zSource + '_' + a.Number = b.zDuplicateTo 
  
  WHERE  (a.zSubordinate = 1)
  AND b.zDuplicate = 1
  AND a.zConfirmed = 0
  AND b.zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zLeadSubordinateDcv]
AS
SELECT 
  a. zCheckWithinGroup
, a.zSource
, a.zType
, a.zID
, a.Number
FROM ztGMR as a 
INNER JOIN ztGMR as b
ON a.zCheckWithinGroup = b.zCheckWithinGroup 
AND a.zID = b.zID
AND a.Number <> b.Number
WHERE b.zLeadSubordinate = 1
AND a.zSubordinate = 1 
AND a.zLeadSubordinate = 0
AND a.zReadyForReview = 0
GO
/****** Object:  View [dbo].[webGMRDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMRDcv]
AS

SELECT --DISTINCT 
dbo.ztGMR.zSource, dbo.ztGMR.Number, dbo.ztGMR.zCheckWithinGroup,
dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
							CASE WHEN ztGMR.zConfirmed = 1 OR ztGMR.zAssignedTo IS NULL THEN 2 ELSE 1 END AS boaEdit,
							 
							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zDuplicate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL))
								  )
								  THEN 1 ELSE 0 END AS zMaster,

							

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zDuplicate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMRSubordinateWithLinkedDuplicateSel.zCheckWithinGroup IS NULL) AND (webGMR_zSubordinateDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zSubordinate,

							
								 
							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) OR
								      (webGMR_zLeadSubordinateDcv.zCheckWithinGroup = ztGMR.zCheckWithinGroup AND
								       webGMR_zLeadSubordinateDcv.zID = ztGMR.zID AND
									   webGMR_zLeadSubordinateDcv.Number = ztGMR.Number) OR ztGMR.zReadyForReview = 1 /*zReadyForReview added on 20251124*/ THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (dbo.ztGMR.zSubordinate = 1)
								  THEN 1 ELSE 0 END AS zLeadSubordinate,


							

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMR_zDuplicateDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zDuplicate,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1)
								      AND (webGMR_zSameInstanceDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zSameInstance,

							

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSubordinate = 1)
								  THEN 1 ELSE 0 END AS zSubordinateTo,


						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
							     WHEN isnull(zNumber,'') <> '' THEN 0 -- JF 20251205 user should not reidentify loaded records
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zDuplicate = 1)
								  THEN 1 ELSE 0 END AS zDuplicateTo,


						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSameInstance = 1)
								  THEN 1 ELSE 0 END AS zSameInstanceTo


							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute01 = 0 AND ztGMR.zID = SelectFlagAttribute01.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute01
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute02 = 0 AND ztGMR.zID = SelectFlagAttribute02.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute02
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute03 = 0 AND ztGMR.zID = SelectFlagAttribute03.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute03
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute04 = 0 AND ztGMR.zID = SelectFlagAttribute04.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute04
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute05 = 0 AND ztGMR.zID = SelectFlagAttribute05.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute05
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute06 = 0 AND ztGMR.zID = SelectFlagAttribute06.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute06
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute07 = 0 AND ztGMR.zID = SelectFlagAttribute07.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute07
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute08 = 0 AND ztGMR.zID = SelectFlagAttribute08.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute08
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute09 = 0 AND ztGMR.zID = SelectFlagAttribute09.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute09
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute10 = 0 AND ztGMR.zID = SelectFlagAttribute10.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute10
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute11 = 0 AND ztGMR.zID = SelectFlagAttribute11.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute11
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute12 = 0 AND ztGMR.zID = SelectFlagAttribute12.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute12
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute13 = 0 AND ztGMR.zID = SelectFlagAttribute13.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute13
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute14 = 0 AND ztGMR.zID = SelectFlagAttribute14.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute14
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute15 = 0 AND ztGMR.zID = SelectFlagAttribute15.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute15
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute16 = 0 AND ztGMR.zID = SelectFlagAttribute16.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute16
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute17 = 0 AND ztGMR.zID = SelectFlagAttribute17.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute17
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute18 = 0 AND ztGMR.zID = SelectFlagAttribute18.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute18
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute19 = 0 AND ztGMR.zID = SelectFlagAttribute19.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute19
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute20 = 0 AND ztGMR.zID = SelectFlagAttribute20.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute20
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute21 = 0 AND ztGMR.zID = SelectFlagAttribute21.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute21
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute22 = 0 AND ztGMR.zID = SelectFlagAttribute22.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute22
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute23 = 0 AND ztGMR.zID = SelectFlagAttribute23.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute23
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute24 = 0 AND ztGMR.zID = SelectFlagAttribute24.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute24
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute25 = 0 AND ztGMR.zID = SelectFlagAttribute25.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute25
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute26 = 0 AND ztGMR.zID = SelectFlagAttribute26.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute26
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute27 = 0 AND ztGMR.zID = SelectFlagAttribute27.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute27
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute28 = 0 AND ztGMR.zID = SelectFlagAttribute28.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute28
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute29 = 0 AND ztGMR.zID = SelectFlagAttribute29.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute29
							,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute30 = 0 AND ztGMR.zID = SelectFlagAttribute30.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute30



							

							,CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute01 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute01 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute01 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute01,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute02 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute02 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute02 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute02,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute03 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute03 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute03 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute03,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute04 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute04 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute04 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute04,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute05 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute05 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute05 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute05,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute06 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute06 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute06 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute06,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute07 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute07 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute07 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute07,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute08 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute08 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute08 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute08,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute09 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute09 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute09 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute09,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute10 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute10 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute10 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute10,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute11 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute11 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute11 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute11,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute12 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute12 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute12 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute12,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute13 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute13 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute13 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute13,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute14 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute14 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute14 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute14,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute15 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute15 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute15 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute15,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute16 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute16 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute16 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute16,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute17 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute17 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute17 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute17,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute18 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute18 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute18 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute18,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute19 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute19 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute19 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute19,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute20 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute20 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute20 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute20,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute21 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute21 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute21 = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute21,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute22 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute22 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute22 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute22,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute23 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute23 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute23 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute23,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute24 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute24 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute24 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute24,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute25 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute25 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute25 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute25,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute26 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute26 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute26 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute26,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute27 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute27 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute27 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute27,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute28 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute28 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute28 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute28,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute29 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute29 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute29 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute29,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR (dbo.ztGMR.zSystem = zViewOnlySystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute30 = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute30 > 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.xtGMR_Selection.EditableLengthAttribute30 > 0 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute30,

							

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute01,

							
											  
							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute02,

							

						   CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute03,

						  

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute04,

							

						   CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute05,

							 
						   CASE 
								WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 2 -- Workflow not started
								WHEN dbo.ztGMR.zReadyForReview = 1 THEN 2 -- Already with Approver (or Confirmed)
								WHEN ztGMR.Cluster IS NULL OR ztGMR.ClusterValidator IS NULL THEN 2 -- validator not configured
								WHEN SendForValidationButton = 0 THEN 2 -- button not configured
								WHEN ztGMR.zSentForValidation = 1 THEN 2 -- stage already completed
								-- Previous Workflow Steps are incomplete
								WHEN ztGMR.ClusterDoubleChecker is NOT NULL AND ztGMR.zDoubleCheck = 0 THEN 2
								-- Disable whilst there are unidentified rows
								WHEN webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped' THEN 0
								-- User can send for validation
						        WHEN ClusterDoubleChecker is NULL and zAssignedTo = boaUserzCheckWithinGroupSel.UserEmail THEN 1
								WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterDoubleCheckerUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
								ELSE 0
						   END AS SendForValidation,

						   CASE 
								WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 2
								WHEN dbo.ztGMR.zReadyForReview = 1 THEN 2
								WHEN ztGMR.Cluster IS NULL OR ztGMR.ClusterValidator2 IS NULL THEN 2
								WHEN SendForValidation2Button = 0 THEN 2
								WHEN ztGMR.zSentForValidation2 = 1 THEN 2
								-- Previous Workflow Steps are incomplete
								WHEN ztGMR.ClusterDoubleChecker is NOT NULL AND ztGMR.zDoubleCheck = 0 THEN 2
								WHEN ztGMR.ClusterValidator is NOT NULL AND ztGMR.zSentForValidation = 0 THEN 2
								-- User can send for validation
								WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidatorUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
								ELSE 0
						   END AS SendForValidation2,

						   CASE 
								WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 2
								WHEN dbo.ztGMR.zReadyForReview = 1 THEN 2
								WHEN ztGMR.Cluster IS NULL OR ztGMR.ClusterValidator3 IS NULL THEN 2
								WHEN SendForValidation3Button = 0 THEN 2
								WHEN ztGMR.zSentForValidation3 = 1 THEN 2
								-- Previous Workflow Steps are incomplete
								WHEN ztGMR.ClusterDoubleChecker is NOT NULL AND ztGMR.zDoubleCheck = 0 THEN 2
								WHEN ztGMR.ClusterValidator is NOT NULL AND ztGMR.zSentForValidation = 0 THEN 2
								WHEN ztGMR.ClusterValidator2 is NOT NULL AND ztGMR.zSentForValidation2 = 0 THEN 2
								-- User can send for validation
								WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator2UserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
						        WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
								ELSE 0
						   END AS SendForValidation3,

							
							CASE 
							-- Hide when SubmitForReview button is not configured
							WHEN xtGMR_Selection.SubmitForReviewButton = 0 THEN 2
							-- Hide when ClusterReviewer is not specified
							WHEN ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID IS NULL THEN 2
							-- Hide when Previous Workflow Steps are incomplete
							WHEN ztGMR.ClusterDoubleChecker is NOT NULL AND ztGMR.zDoubleCheck = 0 THEN 2
							WHEN ztGMR.ClusterValidator is NOT NULL AND ztGMR.zSentForValidation = 0 THEN 2
							WHEN ztGMR.ClusterValidator2 is NOT NULL AND ztGMR.zSentForValidation2 = 0 THEN 2
							WHEN ztGMR.ClusterValidator3 is NOT NULL AND ztGMR.zSentForValidation3 = 0 THEN 2
							-- Hide if already submitted
							WHEN ztGMR.zReadyForReview = 1 THEN 2
						    -- Disable if there are unidentified rows
							WHEN webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped' THEN 0
						    -- Enable when no Cluster Configuration and assigned to user
							WHEN ztGMR.Cluster IS NULL AND ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail THEN 1
							-- Enable for reviewer when no double checker or validator is required - user must be assigned reviewer, power user or admin
							WHEN ztGMR.ClusterReviewer IS NOT NULL AND ztGMR.ClusterDoubleChecker IS NULL AND ztGMR.ClusterValidator IS NULL THEN
								CASE WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' AND ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 ELSE 0
						        END
							-- Enable for double checker when no validator is required.  Power Users and Admin can be both reviewer and double checker
							WHEN ztGMR.ClusterDoubleChecker IS NOT NULL AND ztGMR.zDoubleCheck = 1 AND ztGMR.ClusterValidator IS NULL THEN
								CASE WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_Audit_LastzDoubleCheckSetTo1Sel.boaAuditUserID = boaUserzCheckWithinGroupSel.UserEmail THEN 0 -- reviewer cannot be double checker too 
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterDoubleCheckerUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 ELSE 0
						        END
							-- Enable for validator. Power users and Admin have same control 
							WHEN ztGMR.ClusterValidator IS NOT NULL AND ztGMR.zSentForValidation = 1 AND ztGMR.ClusterValidator2 IS NULL THEN
								CASE WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_Audit_LastSentForValidationSetTo1Sel.boaAuditUserID = boaUserzCheckWithinGroupSel.UserEmail THEN 0 -- reviewer cannot be validator too
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidatorUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 ELSE 0
						        END
							-- Enable for validator2. Power users and Admin have same control 
							WHEN ztGMR.ClusterValidator2 IS NOT NULL AND ztGMR.zSentForValidation2 = 1 AND ztGMR.ClusterValidator3 IS NULL THEN
								CASE WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_Audit_LastSentForValidation2SetTo1Sel.boaAuditUserID = boaUserzCheckWithinGroupSel.UserEmail THEN 0 -- reviewer cannot be validator2 too
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator2UserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 ELSE 0
						        END
							-- Enable for validator3. Power users and Admin have same control 
							WHEN ztGMR.ClusterValidator3 IS NOT NULL AND ztGMR.zSentForValidation3 = 1 THEN
								CASE WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 WHEN webGMR_Audit_LastSentForValidation3SetTo1Sel.boaAuditUserID = boaUserzCheckWithinGroupSel.UserEmail THEN 0 -- reviewer cannot be validator3 too
									 WHEN webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator3UserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
									 ELSE 0
						        END

							/* irrelevant because outcome is same as default
						    WHEN (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
							OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') <> '' AND Level03Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level03 needs to contain the same value as the Security Role where the user is*/
							OR Level03Check.IsReviewer = 0  --user defined role 
							OR (SendForValidationButton = 1 AND zSentForValidation = 0)
							THEN 0 */ 
							ELSE 0 
						END AS SubmitForReview,

				 							

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND ((dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zDuplicate = 0)
									   OR (dbo.ztGMR.zMaster = 1 AND webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL) )  
								 THEN 1 ELSE 0 END AS Split,

							

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND ((dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zDuplicate = 0)
									   OR (dbo.ztGMR.zMaster = 1 AND webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL) )  
								 THEN 1 ELSE 0 END AS zMoveRecordToGroup,

							

							 CASE WHEN (dbo.ztGMR.zMoveRecordToGroup IS NULL) THEN 0
								  WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND ((dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zDuplicate = 0)
									   OR (dbo.ztGMR.zMaster = 1 AND webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL) )  
								 THEN 1 ELSE 0 END AS [Move],

							

							CASE WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 1 ELSE 0 END AS AssignToMe,
											  
/*Only the PowerUser or PowerUserConfirm / PowerUserReject can see and click on Confirm or Reject. See Pcv view.*/
							 /*(ISNULL
                             ((SELECT        0 AS Expr1
                                 WHERE        
								 (
								  ztGMR.Cluster IS NOT NULL 
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' 
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%')
								  OR (
								  (ztGMR.Cluster IS NULL 
								  AND dbo.xtGMR_Selection.SubmitForReviewButton = 1) OR
								 (ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID IS NOT NULL 
								  AND dbo.xtGMR_Selection.SubmitForReviewButton = 1) AND 
											  ((dbo.ztGMR.zReadyForReview = 0) OR
                                              (dbo.ztGMR.zConfirmed = 1)) 
											  OR
											  ((dbo.xtGMR_Selection.SubmitForReviewButton = 0) AND ( dbo.ztGMR.zReadyForReview = 1 ))
											  OR ( dbo.webGMR_GroupStatusSel.GroupStatus <> 'CranSoft.Object.LightGreen' )
											  OR ( ISNULL(dbo.ztGMR.zConfirmed, 0) = 1 )
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel04, '') <> '' AND Level04Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level04 needs to contain the same value as the Security Role where the user is*/
											  OR Level04Check.IsApprover = 0  --user defined role
											  )), 1))  AS [Confirm], */

							CASE
							/* JFu 20260320 - conditions brought to top */
							WHEN dbo.ztGMR.zConfirmed = 1 THEN 0
							WHEN webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped' THEN 0

							WHEN 
							(dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND dbo.ztGMR.zReadyForReview = 1 AND dbo.ztGMR.zConfirmed = 0)
							AND
							(  ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
							OR ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' 
							OR ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
							OR ztGMR.Cluster IS NULL
							)
							/*for direct confirm/reject user in Cluster Param*/
							OR (webGMR_GroupStatusSel.GroupStatus <> 'CranSoft.Status.Stopped' AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
							AND ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID IS NULL							
							THEN 1

							WHEN 
							/* Jfu 20260320 Conditions moved to top
							webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped'
							OR dbo.ztGMR.zConfirmed = 1
							OR */
							(ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
							OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel04, '') <> '' AND Level04Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level04 needs to contain the same value as the Security Role where the user is*/
							OR Level04Check.IsApprover = 0  --user defined role
							THEN 0
							ELSE 0
							END AS Confirm,

							 /*(ISNULL
                             ((SELECT        0 AS Expr1
                                 WHERE        
								 (
								  ztGMR.Cluster IS NOT NULL 
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' 
								  AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%')
								  OR (
								 (dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND dbo.ztGMR.zReadyForReview = 0) OR
                                              (dbo.ztGMR.zRejected = 1)
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel04, '') <> '' AND Level04Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level04 needs to contain the same value as the Security Role where the user is*/
											  OR Level04Check.IsApprover = 0  --user defined role
											  )), 1))  AS Reject, */

							CASE
							/* No need to reject if already in error */
							/* JFu 20260320 Yes, there is - it is a must if the group is in error and somehow not with reviewer.  Commenting out following line */
							--WHEN webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped' THEN 0
							WHEN dbo.xtGMR_Selection.SubmitForReviewButton = 0 THEN 0
							WHEN dbo.ztGMR.zSentForValidation = 0 AND dbo.ztGMR.zSentForValidation2 = 0 AND dbo.ztGMR.zSentForValidation3 = 0 AND dbo.ztGMR.zReadyForReview = 0 THEN 0
							/* no clusters */
							WHEN ztGMR.Cluster IS NULL AND dbo.ztGMR.zReadyForReview = 1 THEN 1 
							/* for direct confirm/reject user in Cluster Param */
							WHEN ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID IS NULL THEN 1
							/* Approver */
							WHEN ztGMR.Cluster IS NOT NULL AND dbo.ztGMR.zReadyForReview = 1 AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							/* Validator */
							WHEN ztGMR.Cluster IS NOT NULL AND dbo.ztGMR.zSentForValidation = 1 AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidatorUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							/* Validator2 */
							WHEN ztGMR.Cluster IS NOT NULL AND dbo.ztGMR.zSentForValidation2 = 1 AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator2UserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							/* Validator3 */
							WHEN ztGMR.Cluster IS NOT NULL AND dbo.ztGMR.zSentForValidation3 = 1 AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator3UserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							/* Super Users */
							WHEN ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							WHEN ztGMR.Cluster IS NOT NULL AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%' THEN 1
							ELSE 0
							END AS Reject,

							 /*A user can still undo the assignemnt of another one. If it shouldn't be the case, then include the following line in the case.
							 AND (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail)*/
							CASE 
							WHEN /*boaUserGMRDisplayOnlySel.UserID IS NULL AND */(dbo.ztGMR.zAssignedTo IS NOT NULL AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
							THEN 1 
							ELSE 0 END AS UndoAssignment,
											  
											  dbo.ztGMR.zAssignedTo, 
											  dbo.ztGMR.zReadyForReview, 
                         
						   ISNULL ((SELECT 0 AS Expr1 
                           WHERE   ( dbo.ztGMR.zMaster = 0 ) AND ( dbo.ztGMR.zSubordinate = 0 ) AND ( dbo.ztGMR.zDuplicate = 0 )), 1) AS CommentsByIdentifiedGroups
						   
						   ,CASE 
						   WHEN ztGMR.zAssignedTo IS NULL THEN 2 /* hide when group is not assigned */
						   WHEN ztGMR.ClusterDoubleChecker IS NULL THEN 2 /*only visible when a ClusterDoubleChecker is maintained*/
						   WHEN ztGMR.zDoubleCheck = 1 THEN 2 /* already send to be double checked */
						   WHEN ztGMR.zConfirmed = 1 THEN 2 /* group confirmed */
						   -- JFu 20251117 - Disable if there are unidentified rows
						   WHEN webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Stopped' THEN 0
						   -- Disable if not with reviewer
						   WHEN (dbo.ztGMR.zAssignedTo <> dbo.boaUserzCheckWithinGroupSel.UserEmail)
						   AND ( ztGMR.Cluster IS NOT NULL AND ztGMR.ClusterDoubleChecker IS NOT NULL
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%')
						   THEN 0 
						   ELSE 1 
						   END AS ToBeDoubleChecked
							
						  ,CASE WHEN (dbo.ztGMR.zAssignedTo <> dbo.boaUserzCheckWithinGroupSel.UserEmail) 
						   AND (ztGMR.Cluster IS NOT NULL 
						   --AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%')
						  THEN 0 
						  WHEN ztGMR.ClusterDoubleChecker IS NULL /*only visible when a ClusterDoubleChecker is maintained*/ OR
							   (dbo.ztGMR.zDoubleCheck = 0) OR
							   (dbo.ztGMR.zAssignedTo IS NULL) OR
						       zSentForValidation = 1 OR
							   zReadyForReview = 1 -- JFu 20260320 next stsep could be validation OR APPROVER
						  THEN 2
						  ELSE 1 END AS UndoDoubleCheck

						  ,CASE WHEN (dbo.ztGMR.zAssignedTo <> dbo.boaUserzCheckWithinGroupSel.UserEmail) 
						   OR (ztGMR.Cluster IS NOT NULL 
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
						   AND webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID NOT LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%')
						  THEN 0 ELSE (ISNULL
                             ((SELECT        0 AS Expr1
                                 WHERE        (dbo.ztGMR.zReadyForReview = 1) OR
                                              (dbo.webGMR_GroupStatusSel.GroupStatus <> 'CranSoft.Status.Stopped') OR
                                              (dbo.ztGMR.zAssignedTo IS NULL)
											  ), 1)) END AS SetAllAsMaster
						   
						   ,dbo.boaUserzCheckWithinGroupSel.UserEmail as boaUserEmail

						   /*Newly added for Clusters per Match Group*/
				  ,ztGMR.Cluster
				  ,ztGMR.ClusterReviewer
				  ,ztGMR.ClusterDoubleChecker
				  ,ztGMR.ClusterApprover
				  ,ztGMR.ClusterPowerUser

				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterDoubleCheckerUserID
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidatorUserID
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator2UserID
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterValidator3UserID
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID 
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID 
				  ,webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID

				 


/*
ztGMR.Cluster IS NULL 
OR

webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterReviewerUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
OR
webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterApproverUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
OR
webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterDoubleCheckerUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
OR
webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterPowerUserUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
OR
webGMR_ASSOCIATION_GROUP_NUMBERSel.ClusterAdminUserID LIKE '%' + boaUserzCheckWithinGroupSel.UserEmail + '%'
)
*/

FROM            dbo.ztGMR 
				INNER JOIN xtGMR_Selection
				ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
				LEFT OUTER JOIN webGMR_ASSOCIATION_GROUP_NUMBERSel
					  ON ztGMR.zCheckWithinGroup = webGMR_ASSOCIATION_GROUP_NUMBERSel.zCheckWithinGroup
					  AND ztGMR.ZASSOCIATION_GROUP_NUMBER = webGMR_ASSOCIATION_GROUP_NUMBERSel.zASSOCIATION_GROUP_NUMBER
				LEFT OUTER JOIN
                 dbo.webGMR_GroupStatusSel ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup AND 
                 dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.ZASSOCIATION_GROUP_NUMBER 
				LEFT OUTER JOIN dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel ON 
						ztGMR.zID = dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel.zID AND
						ztGMR.zCheckWithinGroup = dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup AND
						ztGMR.zSource = webGMRMasterWithLinkedSubordinateOrDuplicateSel.zSource AND
						ztGMR.Number = webGMRMasterWithLinkedSubordinateOrDuplicateSel.Number
				LEFT OUTER JOIN dbo.webGMRSubordinateWithLinkedDuplicateSel ON 
						ztGMR.zID = dbo.webGMRSubordinateWithLinkedDuplicateSel.zID AND
						ztGMR.zCheckWithinGroup = dbo.webGMRSubordinateWithLinkedDuplicateSel.zCheckWithinGroup AND
						ztGMR.zSource = webGMRSubordinateWithLinkedDuplicateSel.zSource AND
						ztGMR.Number = webGMRSubordinateWithLinkedDuplicateSel.Number
				LEFT OUTER JOIN webGMR_zSubordinateDcv ON 
						dbo.ztGMR.zCheckWithinGroup = webGMR_zSubordinateDcv.zCheckWithinGroup AND
						dbo.ztGMR.zSource = webGMR_zSubordinateDcv.zSource AND
					    dbo.ztGMR.Number = webGMR_zSubordinateDcv.Number 
				LEFT OUTER JOIN webGMR_zDuplicateDcv ON 
						dbo.ztGMR.zCheckWithinGroup = webGMR_zDuplicateDcv.zCheckWithinGroup AND
						dbo.ztGMR.zSource = webGMR_zDuplicateDcv.zSource AND
					    dbo.ztGMR.Number = webGMR_zDuplicateDcv.Number 
				LEFT OUTER JOIN webGMR_zSameInstanceDcv ON 
						dbo.ztGMR.zCheckWithinGroup = webGMR_zSameInstanceDcv.zCheckWithinGroup AND
						dbo.ztGMR.zSource = webGMR_zSameInstanceDcv.zSource AND
					    dbo.ztGMR.Number = webGMR_zSameInstanceDcv.Number 
				LEFT OUTER JOIN webGMR_zLeadSubordinateDcv
				ON  webGMR_zLeadSubordinateDcv.zCheckWithinGroup = ztGMR.zCheckWithinGroup AND
				    webGMR_zLeadSubordinateDcv.zID = ztGMR.zID AND
				    webGMR_zLeadSubordinateDcv.Number = ztGMR.Number

				INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup

				/*LEFT OUTER JOIN dbo.boaUserGMRDisplayOnlySel ON boaUserzCheckWithinGroupSel.UserEmail = boaUserGMRDisplayOnlySel.UserID*/

				

				/*Hierarchies*/
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level02Check
				 ON ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level02Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level03Check
				 ON ztGMR.zHierarchyLevel03 = Level03Check.SecurityDefinitionValue /*Level03 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level03Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level03Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level04Check
				 ON ztGMR.zHierarchyLevel04 = Level04Check.SecurityDefinitionValue /*Level04 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level04Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level04Check.zCheckWithinGroup

				 /*Flags*/
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute01 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute01
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute01.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute01.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute02 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute02
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute02.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute02.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute03 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute03
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute03.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute03.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute04 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute04
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute04.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute04.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute05 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute05
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute05.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute05.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute06 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute06
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute06.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute06.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute07 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute07
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute07.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute07.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute08 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute08
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute08.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute08.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute09 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute09
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute09.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute09.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute10 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute10
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute10.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute10.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute11 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute11
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute11.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute11.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute12 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute12
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute12.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute12.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute13 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute13
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute13.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute13.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute14 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute14
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute14.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute14.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute15 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute15
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute15.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute15.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute16 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute16
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute16.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute16.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute17 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute17
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute17.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute17.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute18 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute18
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute18.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute18.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute19 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute19
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute19.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute19.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute20 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute20
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute20.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute20.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute21 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute21
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute21.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute21.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute22 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute22
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute22.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute22.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute23 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute23
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute23.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute23.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute24 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute24
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute24.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute24.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute25 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute25
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute25.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute25.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute26 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute26
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute26.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute26.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute27 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute27
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute27.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute27.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute28 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute28
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute28.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute28.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute29 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute29
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute29.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute29.zID
				 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute30 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute30
				 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute30.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute30.zID

				 /*Audit of procedures*/
				 LEFT OUTER JOIN webGMR_Audit_LastzDoubleCheckSetTo1Sel
				 ON  ztGMR.zCheckWithinGroup = webGMR_Audit_LastzDoubleCheckSetTo1Sel.zCheckWithinGroup
				 AND ztGMR.zSource = webGMR_Audit_LastzDoubleCheckSetTo1Sel.zSource
				 AND ztGMR.Number = webGMR_Audit_LastzDoubleCheckSetTo1Sel.Number
				 LEFT OUTER JOIN webGMR_Audit_LastSentForValidationSetTo1Sel
				 ON  ztGMR.zCheckWithinGroup = webGMR_Audit_LastSentForValidationSetTo1Sel.zCheckWithinGroup
				 AND ztGMR.zSource = webGMR_Audit_LastSentForValidationSetTo1Sel.zSource
				 AND ztGMR.Number = webGMR_Audit_LastSentForValidationSetTo1Sel.Number
				 LEFT OUTER JOIN webGMR_Audit_LastSentForValidation2SetTo1Sel
				 ON  ztGMR.zCheckWithinGroup = webGMR_Audit_LastSentForValidation2SetTo1Sel.zCheckWithinGroup
				 AND ztGMR.zSource = webGMR_Audit_LastSentForValidation2SetTo1Sel.zSource
				 AND ztGMR.Number = webGMR_Audit_LastSentForValidation2SetTo1Sel.Number
				 LEFT OUTER JOIN webGMR_Audit_LastSentForValidation3SetTo1Sel
				 ON  ztGMR.zCheckWithinGroup = webGMR_Audit_LastSentForValidation3SetTo1Sel.zCheckWithinGroup
				 AND ztGMR.zSource = webGMR_Audit_LastSentForValidation3SetTo1Sel.zSource
				 AND ztGMR.Number = webGMR_Audit_LastSentForValidation3SetTo1Sel.Number

WHERE  ztGMR.zASSOCIATION_GROUP_NUMBER > 0



GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedDuplicateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*AutoConfirmedDuplicate*/

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedDuplicateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMRDownloadPageReadyForReviewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMRDownloadPageReadyForReviewHor]
AS
SELECT
      ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR_DownloadPage.[zCheckWithinGroup]
      ,ztGMR_DownloadPage.[zSource]
      ,ztGMR_DownloadPage.[zSystem]
      ,ztGMR_DownloadPage.[zType]
      ,ztGMR_DownloadPage.Number
      ,ztGMR.[zMaster]
      ,ztGMR.[zSubordinate]
	  ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.zAttribute01
      ,ztGMR.zAttribute02
      ,ztGMR.zAttribute03
      ,ztGMR.zAttribute04
      ,ztGMR.zAttribute05
      ,ztGMR.zAttribute06
      ,ztGMR.zAttribute07
      ,ztGMR.zAttribute08
      ,ztGMR.zAttribute09
      ,ztGMR.zAttribute10
      ,ztGMR.zAttribute11
      ,ztGMR.zAttribute12
      ,ztGMR.zAttribute13
      ,ztGMR.zAttribute14
      ,ztGMR.zAttribute15
      ,ztGMR.zAttribute16
 

      /*Company Codes*/
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA1
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT1
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN1
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM1
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU1
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA2
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT2
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN2
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM2
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU2
      ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA3
      ,ztGMR_DownloadPage.KNB1_LFB1_AKONT3
      ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN3
      ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM3
      ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU3

 

      /*Purchase/Sales Org.*/
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG1
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG1         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP1
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK1         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD1         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS1         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM1         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO11         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO21         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG2
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG2         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP2
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK2         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD2         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS2         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM2         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO12         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO22         
      ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG3
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG3         
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP3
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK3         
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD3         
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS3         
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM3         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO13         
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO23         

 

      /*Bank Details*/
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN1 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN2 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN3 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT3

 


      ,ztGMR_DownloadPage.[GROUP_NUMBER01]
      ,ztGMR_DownloadPage.[GROUP_SCORE01]
      ,ztGMR_DownloadPage.[GROUP_NUMBER02]
      ,ztGMR_DownloadPage.[GROUP_SCORE02]
      ,ztGMR_DownloadPage.[GROUP_NUMBER03]
      ,ztGMR_DownloadPage.[GROUP_SCORE03]
      ,ztGMR_DownloadPage.[GROUP_NUMBER04]
      ,ztGMR_DownloadPage.[GROUP_SCORE04]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER05]
	  ,ztGMR_DownloadPage.[GROUP_SCORE05]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER06]
	  ,ztGMR_DownloadPage.[GROUP_SCORE06]

 


      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[Status]
      ,ztGMR.[AddedBy]
      ,ztGMR.[AddedOn]
      ,ztGMR.[AddedVia]
      ,ztGMR.[ChangedBy]
      ,ztGMR.[ChangedOn]
      ,ztGMR.[ChangedVia]
      ,ztGMR.[boaStatus]

 

      ,dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS Last_Subject_Comment_By_Record

 

 FROM ztGMR_DownloadPage
 INNER JOIN ztGMR
 ON  ztGMR.zCheckWithinGroup = ztGMR_DownloadPage.zCheckWithinGroup
 AND ztGMR.zSource = ztGMR_DownloadPage.zSource
 AND ztGMR.Number = ztGMR_DownloadPage.Number

 

LEFT OUTER JOIN 
dbo.webztGMR_Comments_LastCommentBySubjectSel
ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR_DownloadPage.zCheckWithinGroup
AND  dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR_DownloadPage.zSource
AND dbo.webztGMR_Comments_LastCommentBySubjectSel.Number = dbo.ztGMR_DownloadPage.Number

 

WHERE ztGMR.zReadyForReview = 1 AND ztGMR.zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*ReadyForReview*/

CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewMasterHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






/*ReadyForReviewMaster*/

CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewMasterHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountRejectedGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*RejectedGroups*/

CREATE VIEW [dbo].[webGMR_Report_CountRejectedGroupsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMRDownloadPageHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE VIEW [dbo].[webGMRDownloadPageHor]
AS
SELECT
   ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR_DownloadPage.[zCheckWithinGroup]
      ,ztGMR_DownloadPage.[zSource]
      ,ztGMR_DownloadPage.[zSystem]
      ,ztGMR_DownloadPage.[zType]
      ,ztGMR_DownloadPage.Number
      ,ztGMR.[zMaster]
      ,ztGMR.[zSubordinate]
	  ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.zAttribute01
      ,ztGMR.zAttribute02
      ,ztGMR.zAttribute03
      ,ztGMR.zAttribute04
      ,ztGMR.zAttribute05
      ,ztGMR.zAttribute06
      ,ztGMR.zAttribute07
      ,ztGMR.zAttribute08
      ,ztGMR.zAttribute09
      ,ztGMR.zAttribute10
      ,ztGMR.zAttribute11
      ,ztGMR.zAttribute12
      ,ztGMR.zAttribute13
      ,ztGMR.zAttribute14
      ,ztGMR.zAttribute15
      ,ztGMR.zAttribute16

	  /*Company Codes*/
	  ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS1
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA1
	  ,ztGMR_DownloadPage.KNB1_LFB1_AKONT1
	  ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN1
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM1
	  ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU1
	  ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS2
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA2
	  ,ztGMR_DownloadPage.KNB1_LFB1_AKONT2
	  ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN2
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM2
	  ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU2
	  ,ztGMR_DownloadPage.KNB1_LFB1_BUKRS3
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZUAWA3
	  ,ztGMR_DownloadPage.KNB1_LFB1_AKONT3
	  ,ztGMR_DownloadPage.KNB1_LFB1_ALTKN3
	  ,ztGMR_DownloadPage.KNB1_LFB1_ZTERM3
	  ,ztGMR_DownloadPage.KNB1_LFB1_BEGRU3

	  /*Purchase/Sales Org.*/
	  ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG1
	  ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP1
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM1		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO11		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO21		 
	  ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG2
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP2
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM2		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO12		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO22		 
	  ,ztGMR_DownloadPage.KNVV_LFM1_VKORG_EKORG3
      ,ztGMR_DownloadPage.KNVV_LFM1_VTWEG3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_SPART3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KDGRP_EKGRP3
      ,ztGMR_DownloadPage.KNVV_LFM1_VWERK3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_KTGRD3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_WAERS3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_ZTERM3		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO13		 
      ,ztGMR_DownloadPage.KNVV_LFM1_INCO23		 

	  /*Bank Details*/
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS1
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN1
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN1 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT1
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS2
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN2
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN2 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT2
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKS3
	  ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKL3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BANKN3
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_IBAN3 
      ,ztGMR_DownloadPage.KNBK_LFBK_TIBAN_BKONT3


      ,ztGMR_DownloadPage.[GROUP_NUMBER01]
      ,ztGMR_DownloadPage.[GROUP_SCORE01]
      ,ztGMR_DownloadPage.[GROUP_NUMBER02]
      ,ztGMR_DownloadPage.[GROUP_SCORE02]
      ,ztGMR_DownloadPage.[GROUP_NUMBER03]
      ,ztGMR_DownloadPage.[GROUP_SCORE03]
      ,ztGMR_DownloadPage.[GROUP_NUMBER04]
      ,ztGMR_DownloadPage.[GROUP_SCORE04]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER05]
	  ,ztGMR_DownloadPage.[GROUP_SCORE05]
	  ,ztGMR_DownloadPage.[GROUP_NUMBER06]
	  ,ztGMR_DownloadPage.[GROUP_SCORE06]


      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      --,ztGMR.[zReviewComment]
      ,ztGMR.[zSplit]
      ,ztGMR.[Status]
      ,ztGMR.[AddedBy]
      ,ztGMR.[AddedOn]
      ,ztGMR.[AddedVia]
      ,ztGMR.[ChangedBy]
      ,ztGMR.[ChangedOn]
      ,ztGMR.[ChangedVia]
      ,ztGMR.[boaStatus]

      ,dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS Last_Subject_Comment_By_Record
	  ,DownloadParts
 FROM ztGMR_DownloadPage
 INNER JOIN ztGMR
 ON  ztGMR.zCheckWithinGroup = ztGMR_DownloadPage.zCheckWithinGroup
 AND ztGMR.zSource = ztGMR_DownloadPage.zSource
 AND ztGMR.Number = ztGMR_DownloadPage.Number

LEFT OUTER JOIN 
dbo.webztGMR_Comments_LastCommentBySubjectSel
ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR_DownloadPage.zCheckWithinGroup
AND  dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR_DownloadPage.zSource
AND dbo.webztGMR_Comments_LastCommentBySubjectSel.Number = dbo.ztGMR_DownloadPage.Number


GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewSubordinateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




/*ReadyForReviewSubordinate*/

CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewSubordinateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewDuplicateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*ReadyForReviewDuplicate*/

CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewDuplicateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedMasterHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




/*SelectedMaster*/

CREATE VIEW [dbo].[webGMR_Report_CountSelectedMasterHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_zSubordinate_zSubordinateToCannotBeNullVal]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_zSubordinate_zSubordinateToCannotBeNullVal]
AS
SELECT  dbo.ztGMR.zCheckWithinGroup, 
		dbo.ztGMR.zSource, 
		dbo.ztGMR.Number, 
		dbo.ztGMR.zSubordinate, 
		dbo.ztGMR.zSubordinateTo, 
		dbo.ztGMR.zASSOCIATION_GROUP_NUMBER
FROM     dbo.ztGMR 
LEFT OUTER JOIN dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel 
ON  dbo.ztGMR.zSource = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel.zSource 
AND dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel.zCheckWithinGroup 
AND dbo.ztGMR.Number = dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel.Number
WHERE  (dbo.ztGMR.zSubordinate = 1) AND (dbo.ztGMR.zSubordinateTo IS NULL) 
AND (dbo.webGMR_AutomaticFillForzSubordinateToAndzIDOnlyOneMasterUpdSel.zSource IS NULL)
GO
/****** Object:  View [dbo].[webGMROverviewAssignedToHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewAssignedToHor]
AS
  SELECT /*DISTINCT*/  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_GroupStatusSel.GroupStatus,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  NULL                                                                               AS UndoAssignment,
                  NULL                                                                               AS SubmitForReview,
				  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         LEFT OUTER JOIN dbo.webGMR_GroupStatusSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND ( dbo.ztGMR.zConfirmed = 0 )
         AND ( dbo.ztGMR.zReadyForReview = 0 )
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         AND ( dbo.ztGMR.zAssignedTo IS NOT NULL )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMR_Report_CountSingleRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*SingleRecords*/

CREATE VIEW [dbo].[webGMR_Report_CountSingleRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( ASSOCIATION_GROUP_NUMBER IS NULL
                         OR ASSOCIATION_GROUP_NUMBER = 0 )
                      AND ( zSplit = 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMROverviewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR.zSource,
                  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_GroupStatusSel.GroupStatus,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
				  dbo.ztGMR.zDoubleCheck,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  dbo.ztGMR.zConfirmedBy,
                  dbo.ztGMR.zRejected,
                  dbo.ztGMR.zRejectedOn,
                  dbo.ztGMR.zRejectedBy,
                  NULL                                                                               AS DownloadAllGroups,
				  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   dbo.ztGMR
         INNER JOIN dbo.webGMR_GroupStatusSel
                 ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup
                    AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.ZASSOCIATION_GROUP_NUMBER
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMR_BPDD_BPRelatedCustomerSupplierHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[webGMR_BPDD_BPRelatedCustomerSupplierHor]
AS
  SELECT          DISTINCT dbo.ztGMR.Status,
                  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
				  dbo.ztGMR.zReviewType,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zNumber,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
				  dbo.ztGMR.FlagAttribute01,
                  dbo.ztGMR.zAttribute01,
				  dbo.ztGMR.FlagAttribute02,
				  dbo.ztGMR.zAttribute02,
				  dbo.ztGMR.FlagAttribute03,
				  dbo.ztGMR.zAttribute03,
				  dbo.ztGMR.FlagAttribute04,
				  dbo.ztGMR.zAttribute04,
				  dbo.ztGMR.FlagAttribute05,
				  dbo.ztGMR.zAttribute05,
				  dbo.ztGMR.FlagAttribute06,
				  dbo.ztGMR.zAttribute06,
				  dbo.ztGMR.FlagAttribute07,
				  dbo.ztGMR.zAttribute07,
				  dbo.ztGMR.FlagAttribute08,
				  dbo.ztGMR.zAttribute08,
				  dbo.ztGMR.FlagAttribute09,
				  dbo.ztGMR.zAttribute09,
				  dbo.ztGMR.FlagAttribute10,
				  dbo.ztGMR.zAttribute10,
				  dbo.ztGMR.FlagAttribute11,
				  dbo.ztGMR.zAttribute11,
				  dbo.ztGMR.FlagAttribute12,
				  dbo.ztGMR.zAttribute12,
				  dbo.ztGMR.FlagAttribute13,
				  dbo.ztGMR.zAttribute13,
				  dbo.ztGMR.FlagAttribute14,
				  dbo.ztGMR.zAttribute14,
				  dbo.ztGMR.FlagAttribute15,
				  dbo.ztGMR.zAttribute15,
				  dbo.ztGMR.FlagAttribute16,
				  dbo.ztGMR.zAttribute16,
				  dbo.ztGMR.FlagAttribute17,
				  dbo.ztGMR.zAttribute17,
				  dbo.ztGMR.FlagAttribute18,
				  dbo.ztGMR.zAttribute18,
				  dbo.ztGMR.FlagAttribute19,
				  dbo.ztGMR.zAttribute19,
				  dbo.ztGMR.FlagAttribute20,
				  dbo.ztGMR.zAttribute20,
				  dbo.ztGMR.FlagAttribute21,
				  dbo.ztGMR.zAttribute21,
				  dbo.ztGMR.FlagAttribute22,
				  dbo.ztGMR.zAttribute22,
				  dbo.ztGMR.FlagAttribute23,
				  dbo.ztGMR.zAttribute23,
				  dbo.ztGMR.FlagAttribute24,
				  dbo.ztGMR.zAttribute24,
				  dbo.ztGMR.FlagAttribute25,
				  dbo.ztGMR.zAttribute25,
				  dbo.ztGMR.FlagAttribute26,
				  dbo.ztGMR.zAttribute26,
				  dbo.ztGMR.FlagAttribute27,
				  dbo.ztGMR.zAttribute27,
				  dbo.ztGMR.FlagAttribute28,
				  dbo.ztGMR.zAttribute28,
				  dbo.ztGMR.FlagAttribute29,
				  dbo.ztGMR.zAttribute29,
				  dbo.ztGMR.FlagAttribute30,
				  dbo.ztGMR.zAttribute30,

				  dbo.ztGMR.zGroupAttribute01,
				  dbo.ztGMR.zGroupAttribute02,
				  dbo.ztGMR.zGroupAttribute03,
				  dbo.ztGMR.zGroupAttribute04,
				  dbo.ztGMR.zGroupAttribute05,

                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.BoaStatus,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zSplit,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  dbo.ztGMR.zRejected,
                  dbo.ztGMR.zRejectedOn,
                  dbo.ztGMR.zRejectedBy,
                  dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,

				  /*Conditional Columns for validations of editable fields*/

				  xtGMR_Selection.zAttribute01 AS ValConditionAttribute01,
				  xtGMR_Selection.zAttribute02 AS ValConditionAttribute02,
				  xtGMR_Selection.zAttribute03 AS ValConditionAttribute03,
				  xtGMR_Selection.zAttribute04 AS ValConditionAttribute04,
				  xtGMR_Selection.zAttribute05 AS ValConditionAttribute05,
				  xtGMR_Selection.zAttribute06 AS ValConditionAttribute06,
				  xtGMR_Selection.zAttribute07 AS ValConditionAttribute07,
				  xtGMR_Selection.zAttribute08 AS ValConditionAttribute08,
				  xtGMR_Selection.zAttribute09 AS ValConditionAttribute09,
				  xtGMR_Selection.zAttribute10 AS ValConditionAttribute10,
				  xtGMR_Selection.zAttribute11 AS ValConditionAttribute11,
				  xtGMR_Selection.zAttribute12 AS ValConditionAttribute12,
				  xtGMR_Selection.zAttribute13 AS ValConditionAttribute13,
				  xtGMR_Selection.zAttribute14 AS ValConditionAttribute14,
				  xtGMR_Selection.zAttribute15 AS ValConditionAttribute15,
				  xtGMR_Selection.zAttribute16 AS ValConditionAttribute16,
				  xtGMR_Selection.zAttribute17 AS ValConditionAttribute17,
				  xtGMR_Selection.zAttribute18 AS ValConditionAttribute18,
				  xtGMR_Selection.zAttribute19 AS ValConditionAttribute19,
				  xtGMR_Selection.zAttribute20 AS ValConditionAttribute20,
				  xtGMR_Selection.zAttribute21 AS ValConditionAttribute21,
				  xtGMR_Selection.zAttribute22 AS ValConditionAttribute22,
				  xtGMR_Selection.zAttribute23 AS ValConditionAttribute23,
				  xtGMR_Selection.zAttribute24 AS ValConditionAttribute24,
				  xtGMR_Selection.zAttribute25 AS ValConditionAttribute25,
				  xtGMR_Selection.zAttribute26 AS ValConditionAttribute26,
				  xtGMR_Selection.zAttribute27 AS ValConditionAttribute27,
				  xtGMR_Selection.zAttribute28 AS ValConditionAttribute28,
				  xtGMR_Selection.zAttribute29 AS ValConditionAttribute29,
				  xtGMR_Selection.zAttribute30 AS ValConditionAttribute30


  FROM   dbo.ztGMR
		 INNER JOIN dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup

		 /*CP 20251119 for BPDD conditions*/
		 LEFT OUTER JOIN webGMR_BPDD_zTypeBPSel
		 ON webGMR_BPDD_zTypeBPSel.zCheckWithinGroup = ztGMR.zCheckWithinGroup
		 AND webGMR_BPDD_zTypeBPSel.zReviewType = ztGMR.zReviewType
		 AND webGMR_BPDD_zTypeBPSel.zSystem = ztGMR.zSystem
		 AND webGMR_BPDD_zTypeBPSel.zNumber = ztGMR.zNumber

  WHERE  
  /*CP 20251119 for BPDD - only show the BP in the header and the linked Customer or Supplier if existing not. Those will be shown in the child pane. 
  All other logic for other zReviewTypes remain the same*/

  (
  /*BPDD specific conditions from here*/
  dbo.ztGMR.ASSOCIATION_GROUP_NUMBER > 0 AND ztGMR.zReviewType = 'BPDD'

  AND
  (/*Include only the CUST or SUPP records that have a BP*/
  webGMR_BPDD_zTypeBPSel.zCheckWithinGroup IS NOT NULL 
  AND ztGMR.zType IN ('CUST', 'SUPP'))	 
  )


  /*for testing*/
 --AND ztGMR.zCheckWithinGroup = 4100 
 --and ZASSOCIATION_GROUP_NUMBER = 2233


GO
/****** Object:  View [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*IdentifiedGroupsAndRecords*/

CREATE VIEW [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecordsHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zReadyForReview = 1 )
                      AND ( dbo.ztGMR.zConfirmed = 1 ) 
					  AND zMaster = 1) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMROverviewAutoConfirmedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMROverviewAutoConfirmedHor]
AS
  select /*DISTINCT*/ [zSource],
                  [zSystem],
                  ztGMR.[zCheckWithinGroup],
                  dbo.ztGMR.zType,
                  [Number],
                  [zID],
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.[zAssignedTo],
                  [zAssignedToOn],
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  ztGMR.[ASSOCIATION_GROUP_NUMBER],
                  ztGMR.[zASSOCIATION_GROUP_NUMBER],
                  [ASSOCIATION_GROUP_RANK],
                  [zReadyForReview],
                  [zReadyForReviewOn],
                  [zConfirmed],
                  [zConfirmedOn],
                  [zConfirmedBy],
                  [zSplit],
                  NULL                                                                               AS DownloadAllGroups,
				  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.zASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  where  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND dbo.ztGMR.zConfirmed = 1
         AND dbo.ztGMR.zReadyForReview = 1
         AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
         AND ztGMR.zConfirmedBy = 'AutoConfirmation'
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedMasterHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




/*ConfirmedMaster*/

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedMasterHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zSubordinateDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE VIEW [dbo].[webGMROverviewSplitPool_zSubordinateDcv]
AS
/*
Only this list of records can have the zSubordinate Flag active.
This is almost a copy of the webGMR_zSubordinateToList view, but without filtering on the zSubordinate = 1 to get all the records that do not have yet a zMaster or a zDuplicate flagged.
*/
  SELECT distinct  a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSubordinateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSubordinateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSubordinateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSubordinateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  
 /*20210623 CP: set in the vert. view of Flags Parameter zOneSubordinatePerMaster = 1 - only one Subordinate per Master can be set*/
 LEFT OUTER JOIN webGMR_zSubordinateToListDistinctSel 
 ON a.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel.zCheckWithinGroup
 AND (a.zSource <> webGMR_zSubordinateToListDistinctSel.zSource
 OR a.Number <> webGMR_zSubordinateToListDistinctSel.Number)
 AND b.zSource + N'_' + b.Number = webGMR_zSubordinateToListDistinctSel.zSubordinateTo

  WHERE  (a.zMaster = 0 and a.zDuplicate = 0 )
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) = 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) = 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND b.zMaster = 1 
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2)

  /*20210623: only relevant when zOneSubordinatePerMaster = 1*/
  AND webGMR_zSubordinateToListDistinctSel.zSubordinateTo IS NULL
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedMasterHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*AutoConfirmedMaster*/

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedMasterHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMR_zGMRIDCountSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zGMRIDCountSel]
AS
SELECT zCheckWithinGroup, zID, COUNT(*) AS Count, SUM(CASE WHEN zType = 'SUPP' THEN 1 ELSE 0 END) AS CountSupplier, SUM(CASE WHEN zType = 'CUST' THEN 1 ELSE 0 END) AS CountCustomer,
'Supp.: ' + CONVERT(nvarchar(10), SUM(CASE WHEN zType = 'SUPP' THEN 1 ELSE 0 END))
+ ' / Cust.: ' + CONVERT(nvarchar(10), SUM(CASE WHEN zType = 'CUST' THEN 1 ELSE 0 END)) AS DetailsCount
FROM  dbo.ztGMR
GROUP BY zID, zCheckWithinGroup
HAVING (zID IS NOT NULL)
GO
/****** Object:  View [dbo].[webGMROverviewNewIdentifiedRecordHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewNewIdentifiedRecordHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_zGMRIDCountSel.Count                                  AS Details,
                  dbo.webGMR_zGMRIDCountSel.DetailsCount,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zConfirmedOn,
                  dbo.ztGMR.zConfirmedBy,
				  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                              AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_zGMRIDCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_zGMRIDCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.zID = dbo.webGMR_zGMRIDCountSel.zID
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.zMaster = 1 )
         AND ( dbo.ztGMR.zConfirmed = 1 )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMR_Selection_BPDD_EarliestDeploymentUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[webGMR_Selection_BPDD_EarliestDeploymentUpdSel]
AS

-- Author:		John Furzeman
-- Date:		25 Nov 2025
-- Description: Determine deployment information for each record

SELECT ztGMR.zCheckWithinGroup
	  ,ztGMR.ZASSOCIATION_GROUP_NUMBER
	  ,ztGMR.zSource
	  ,ztGMR.Number
	  ,EarliestDeployment
	  ,d.DeploymentID as EarliestDeploymentNew
	  ,IsFutureDeployment
	  ,CASE 
			WHEN ztGMR.zSource = 'DUNS_BP' THEN 0
			WHEN isnull(d.[Priority],999) > zd.[Priority] THEN 1 
			ELSE 0 
	   END as IsFutureDeploymentNew

FROM ztGMR
INNER JOIN xtGMR_Selection x 
	ON x.zCheckWithinGroup = ztGMR.zCheckWithinGroup
INNER JOIN ztDeployment zd 
    ON zd.DeploymentID = x.Deployment
LEFT JOIN MatchReviewInput_BP_EarliestDeployment d
	ON d.zSource = ztGMR.zSource 
	AND d.Number = ztGMR.Number

WHERE ztGMR.ZASSOCIATION_GROUP_NUMBER is NOT NULL
AND x.zReviewType IN ('BPCO', 'BPDD') 

GO
/****** Object:  View [dbo].[webGMR_GroupStatusSplitSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_GroupStatusSplitSel010]
AS
SELECT zCheckWithinGroup, zID, 
case Status when  'CranSoft.Status.Stopped' then 1 when 'CranSoft.Status.Yellowlight' then 2 when 'CranSoft.Status.Running' then 3 end as SortOrder
, Status 
FROM ztGMR
WHERE zSplit = 1 AND zReadyForReview = 0
GROUP BY zCheckWithinGroup, zID, Status

GO
/****** Object:  View [dbo].[webGMR_GroupStatusSplitSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_GroupStatusSplitSel]
AS
SELECT webGMR_GroupStatusSplitSel010.zCheckWithinGroup
, webGMR_GroupStatusSplitSel010.zID
, webGMR_GroupStatusSplitSel010.Status AS GroupStatus
FROM webGMR_GroupStatusSplitSel010

INNER JOIN  
(SELECT zCheckWithinGroup, zID, MIN(SortOrder) AS SortOrder
FROM webGMR_GroupStatusSplitSel010
GROUP BY zCheckWithinGroup,zID) b

ON  (webGMR_GroupStatusSplitSel010.zCheckWithinGroup = b.zCheckWithinGroup)
AND (webGMR_GroupStatusSplitSel010.SortOrder = b.SortOrder)
AND (webGMR_GroupStatusSplitSel010.zID = b.zID)

GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedSubordinateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


/*ConfirmedSubordinate*/

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedSubordinateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zSameInstanceDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_zSameInstanceDcv]
AS
/*
Only this list of records can have the zSameInstance Flag active.
This is almost a copy of the webGMR_zSameInstanceToList view, but without filtering on the zSameInstance = 1 flag to get all the records that do not have yet a zMaster or a zSubordinate flagged.
*/
  SELECT DISTINCT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSameInstanceToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSameInstanceToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSameInstanceToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSameInstanceToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE (a.zMaster = 0 and a.zSubordinate = 0 ) 
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) = 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) = 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1 OR b.zDuplicate = 1) 

GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zDuplicateDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMROverviewSplitPool_zDuplicateDcv]
AS
/*
Only this list of records can have the zDuplicate Flag active.
This is almost a copy of the webGMR_zDuplicateToList view, but without filtering on the zDuplicate = 1 flag to get all the records that do not have yet a zMaster or a zSubordinate flagged.
*/
  SELECT DISTINCT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zDuplicateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zDuplicateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zDuplicateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zDuplicateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE (a.zMaster = 0 and a.zSubordinate = 0 ) 
  AND ISNULL(a.zReadyForReview, 0) <> 1 
  AND ISNULL(a.zConfirmed, 0) <> 1 
  AND ISNULL(a.zSplit, 0) = 1
  AND ISNULL(b.zReadyForReview, 0) <> 1 
  AND ISNULL(b.zConfirmed, 0) <> 1 
  AND ISNULL(b.zSplit, 0) = 1
  AND ISNULL(xtGMR_Selection.zFreeze, 0) = 0
  AND ISNULL(b.boaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1) 

GO
/****** Object:  View [dbo].[webGMROverviewSplitPoolDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPoolDcv]
AS
  SELECT dbo.ztGMR.zSource,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zCheckWithinGroup,
                  CASE WHEN ztGMR.zConfirmed = 1 OR ztGMR.zAssignedTo IS NULL THEN 2 ELSE 1 END AS boaEdit,
                  
				  CASE WHEN  (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zDuplicate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL))
								  )
								  THEN 1 ELSE 0 END AS zMaster,

							

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zDuplicate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMRSubordinateWithLinkedDuplicateSel.zCheckWithinGroup IS NULL) AND (webGMROverviewSplitPool_zSubordinateDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zSubordinate,

							
								 
							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) OR
								      (webGMR_zLeadSubordinateDcv.zCheckWithinGroup = ztGMR.zCheckWithinGroup AND
								       webGMR_zLeadSubordinateDcv.zID = ztGMR.zID AND
									   webGMR_zLeadSubordinateDcv.Number = ztGMR.Number) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (dbo.ztGMR.zSubordinate = 1)
								  THEN 1 ELSE 0 END AS zLeadSubordinate,


							

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      /*The next 4 lines are only for when a User accidentally clicked on more than just one checkbox during Edit Mode*/
								  dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zDuplicate = 1 
								  OR dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR dbo.ztGMR.zSubordinate = 1 AND dbo.ztGMR.zDuplicate = 1
								  OR (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zMaster = 0 AND dbo.ztGMR.zSubordinate = 0 AND dbo.ztGMR.zLeadSubordinate = 0
								      AND (webGMROverviewSplitPool_zDuplicateDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zDuplicate,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      (dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1)
								      AND (webGMROverviewSplitPool_zSameInstanceDcv.zCheckWithinGroup IS NOT NULL))
								  )
								  THEN 1 ELSE 0 END AS zSameInstance,

							

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSubordinate = 1)
								  THEN 1 ELSE 0 END AS zSubordinateTo,


							

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zDuplicate = 1)
								  THEN 1 ELSE 0 END AS zDuplicateTo,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
									   dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND dbo.ztGMR.zSameInstance = 1)
								  THEN 1 ELSE 0 END AS zSameInstanceTo


				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute01 = 0 AND ztGMR.zID = SelectFlagAttribute01.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute01
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute02 = 0 AND ztGMR.zID = SelectFlagAttribute02.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute02
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute03 = 0 AND ztGMR.zID = SelectFlagAttribute03.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute03
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute04 = 0 AND ztGMR.zID = SelectFlagAttribute04.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute04
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute05 = 0 AND ztGMR.zID = SelectFlagAttribute05.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute05
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute06 = 0 AND ztGMR.zID = SelectFlagAttribute06.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute06
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute07 = 0 AND ztGMR.zID = SelectFlagAttribute07.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute07
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute08 = 0 AND ztGMR.zID = SelectFlagAttribute08.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute08
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute09 = 0 AND ztGMR.zID = SelectFlagAttribute09.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute09
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute10 = 0 AND ztGMR.zID = SelectFlagAttribute10.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute10
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute11 = 0 AND ztGMR.zID = SelectFlagAttribute11.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute11
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute12 = 0 AND ztGMR.zID = SelectFlagAttribute12.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute12
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute13 = 0 AND ztGMR.zID = SelectFlagAttribute13.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute13
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute14 = 0 AND ztGMR.zID = SelectFlagAttribute14.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute14
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute15 = 0 AND ztGMR.zID = SelectFlagAttribute15.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute15
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute16 = 0 AND ztGMR.zID = SelectFlagAttribute16.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute16
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute17 = 0 AND ztGMR.zID = SelectFlagAttribute17.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute17
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute18 = 0 AND ztGMR.zID = SelectFlagAttribute18.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute18
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute19 = 0 AND ztGMR.zID = SelectFlagAttribute19.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute19
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute20 = 0 AND ztGMR.zID = SelectFlagAttribute20.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute20
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute21 = 0 AND ztGMR.zID = SelectFlagAttribute21.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute21
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute22 = 0 AND ztGMR.zID = SelectFlagAttribute22.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute22
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute23 = 0 AND ztGMR.zID = SelectFlagAttribute23.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute23
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute24 = 0 AND ztGMR.zID = SelectFlagAttribute24.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute24
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute25 = 0 AND ztGMR.zID = SelectFlagAttribute25.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute25
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute26 = 0 AND ztGMR.zID = SelectFlagAttribute26.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute26
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute27 = 0 AND ztGMR.zID = SelectFlagAttribute27.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute27
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute28 = 0 AND ztGMR.zID = SelectFlagAttribute28.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute28
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute29 = 0 AND ztGMR.zID = SelectFlagAttribute29.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute29
				,CASE WHEN (ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) OR ztGMR.FlagAttribute30 = 0 AND ztGMR.zID = SelectFlagAttribute30.zID THEN 0 ELSE 1 END AS boaCtlFlagAttribute30


                ,CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute01 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute01,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute02 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute02,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute03 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute03,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute04 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute04,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute05 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute05,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute06 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute06,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute07 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute07,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute08 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute08,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute09 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute09,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute10 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute10,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute11 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute11,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute12 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute12,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute13 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute13,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute14 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute14,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute15 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute15,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute16 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute16,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute17 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute17,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute18 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute18,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute19 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute19,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute20 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute20,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute21 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute21,


							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute22 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute22,

							CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute23 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute23,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute24 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute24,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute25 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute25,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute26 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute26,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute27 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute27,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute28 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute28,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute29 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute29,

						   CASE WHEN (dbo.ztGMR.zSystem = zMasterSystem) THEN 0
								 WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) 
									   AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 AND (
									   (dbo.xtGMR_Selection.BBRFlags = 1 AND dbo.ztGMR.FlagAttribute30 = 1 AND (dbo.ztGMR.zMaster = 1 OR dbo.ztGMR.zSubordinate = 1 OR dbo.ztGMR.zDuplicate = 1))
									   OR (dbo.xtGMR_Selection.BBRFlags = 0 AND dbo.xtGMR_Selection.FieldsEditable = 1 AND dbo.ztGMR.zMaster = 1)   
								  ) THEN 1 ELSE 0 END AS zAttribute30,

							

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute01,

							
											  
							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute02,

							

						   CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute03,

						  

							CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute04,

							

						   CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail) AND (
							      dbo.ztGMR.zMaster = 1 AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0)
								  THEN 1 ELSE 0 END AS zGroupAttribute05,

				  CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail
							 AND ztGMR.zReadyForReview = 0 
							 AND webGMR_GroupStatusSplitSel.GroupStatus = 'CranSoft.Status.Running'
							 AND ztGMR.zDoubleCheck = 0) THEN 1 ELSE 0 END AS SubmitForReview,

                  CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail
							 AND ((ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) 
							   OR (ztGMR.zMaster = 1 AND  webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL))
							 ) THEN 1 ELSE 0 END AS UndoSplit, 
                  
				  CASE WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 1 ELSE 0 END AS AssignToMe,

				  CASE WHEN ( dbo.xtGMR_Selection.SubmitForReviewButton = 1  AND dbo.ztGMR.zReadyForReview = 1 AND dbo.ztGMR.zConfirmed = 0 )
                             OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0 AND dbo.ztGMR.zReadyForReview = 0 
							     AND dbo.webGMR_GroupStatusSplitSel.GroupStatus = 'CranSoft.Status.Running' AND dbo.ztGMR.zConfirmed = 0)
							 THEN 1 ELSE 0 END AS [Confirm],

				  CASE WHEN (ztGMR.zReadyForReview = 1 AND ztGMR.zConfirmed = 0 AND ztGMR.zRejected = 0) THEN 1 ELSE 0 END AS Reject,

                  /*A user can still undo the assignemnt of another one. If it shouldn't be the case, then include the following line in the case.
							 AND (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail)*/
							CASE WHEN dbo.ztGMR.zAssignedTo IS NOT NULL AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 THEN 1 ELSE 0 END AS UndoAssignment,

                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zReadyForReview,
                  
				  CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail
							 AND ((ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) 
							   OR (ztGMR.zMaster = 1 AND  webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL))
							 ) THEN 1 ELSE 0 END AS MoveRecordToGroup, 

                  CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail AND ztGMR.zMoveRecordToGroup IS NOT NULL
							 AND ((ztGMR.zMaster = 0 AND ztGMR.zSubordinate = 0 AND ztGMR.zDuplicate = 0) 
							   OR (ztGMR.zMaster = 1 AND  webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup IS NULL))
							 ) THEN 1 ELSE 0 END AS [Move],

				  CASE WHEN (ztGMR.zMaster = 1 OR ztGMR.zSubordinate = 1 OR ztGMR.zDuplicate = 1) THEN 1 ELSE 0 END AS CommentsByIdentifiedGroups,
				  
				  CASE
                    WHEN ( dbo.ztGMR.zAssignedTo <> dbo.boaUserzCheckWithinGroupSel.UserEmail ) THEN 0
                    ELSE ( ISNULL ((SELECT 2 AS Expr1
                                    WHERE  ( dbo.ztGMR.zDoubleCheck = 1 )
                                            OR ( dbo.ztGMR.zAssignedTo IS NULL )), 1) )
                  END                                                                              AS ToBeDoubleChecked,
                  CASE
                    WHEN ( dbo.ztGMR.zAssignedTo <> dbo.boaUserzCheckWithinGroupSel.UserEmail ) THEN 0
                    ELSE ( ISNULL ((SELECT 2 AS Expr1
                                    WHERE  ( dbo.ztGMR.zDoubleCheck = 0 )
                                            OR ( dbo.ztGMR.zAssignedTo IS NULL )), 1) )
                  END                                                                              AS UndoDoubleCheck,
                  UserEmail                                                                        as boaUserEmail
  FROM   dbo.ztGMR
         INNER JOIN xtGMR_Selection
                 ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
         LEFT OUTER JOIN dbo.webGMR_GroupStatusSplitSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSplitSel.zCheckWithinGroup
                         AND dbo.ztGMR.zID = dbo.webGMR_GroupStatusSplitSel.zID
         LEFT OUTER JOIN dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel
                      ON ztGMR.zID = dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel.zID
                         AND ztGMR.zCheckWithinGroup = dbo.webGMRMasterWithLinkedSubordinateOrDuplicateSel.zCheckWithinGroup
                         AND ztGMR.zSource = webGMRMasterWithLinkedSubordinateOrDuplicateSel.zSource
                         AND ztGMR.Number = webGMRMasterWithLinkedSubordinateOrDuplicateSel.Number
         LEFT OUTER JOIN dbo.webGMRSubordinateWithLinkedDuplicateSel
                      ON ztGMR.zID = dbo.webGMRSubordinateWithLinkedDuplicateSel.zID
                         AND ztGMR.zCheckWithinGroup = dbo.webGMRSubordinateWithLinkedDuplicateSel.zCheckWithinGroup
                         AND ztGMR.zSource = webGMRSubordinateWithLinkedDuplicateSel.zSource
                         AND ztGMR.Number = webGMRSubordinateWithLinkedDuplicateSel.Number
         LEFT OUTER JOIN webGMROverviewSplitPool_zSubordinateDcv
                      ON dbo.ztGMR.zCheckWithinGroup = webGMROverviewSplitPool_zSubordinateDcv.zCheckWithinGroup
                         AND dbo.ztGMR.zSource = webGMROverviewSplitPool_zSubordinateDcv.zSource
                         AND dbo.ztGMR.Number = webGMROverviewSplitPool_zSubordinateDcv.Number
         LEFT OUTER JOIN webGMROverviewSplitPool_zDuplicateDcv
                      ON dbo.ztGMR.zCheckWithinGroup = webGMROverviewSplitPool_zDuplicateDcv.zCheckWithinGroup
                         AND dbo.ztGMR.zSource = webGMROverviewSplitPool_zDuplicateDcv.zSource
                         AND dbo.ztGMR.Number = webGMROverviewSplitPool_zDuplicateDcv.Number
		 LEFT OUTER JOIN webGMROverviewSplitPool_zSameInstanceDcv
                      ON dbo.ztGMR.zCheckWithinGroup = webGMROverviewSplitPool_zSameInstanceDcv.zCheckWithinGroup
                         AND dbo.ztGMR.zSource = webGMROverviewSplitPool_zSameInstanceDcv.zSource
                         AND dbo.ztGMR.Number = webGMROverviewSplitPool_zSameInstanceDcv.Number
         LEFT OUTER JOIN webGMR_zLeadSubordinateDcv
                      ON webGMR_zLeadSubordinateDcv.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND webGMR_zLeadSubordinateDcv.zID = ztGMR.zID
                         AND webGMR_zLeadSubordinateDcv.Number = ztGMR.Number
         INNER JOIN dbo.boaUserzCheckWithinGroupSel
                 ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup

		 /*Flags*/
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute01 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute01
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute01.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute01.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute02 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute02
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute02.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute02.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute03 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute03
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute03.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute03.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute04 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute04
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute04.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute04.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute05 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute05
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute05.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute05.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute06 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute06
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute06.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute06.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute07 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute07
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute07.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute07.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute08 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute08
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute08.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute08.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute09 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute09
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute09.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute09.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute10 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute10
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute10.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute10.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute11 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute11
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute11.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute11.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute12 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute12
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute12.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute12.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute13 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute13
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute13.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute13.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute14 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute14
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute14.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute14.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute15 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute15
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute15.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute15.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute16 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute16
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute16.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute16.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute17 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute17
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute17.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute17.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute18 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute18
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute18.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute18.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute19 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute19
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute19.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute19.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute20 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute20
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute20.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute20.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute21 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute21
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute21.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute21.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute22 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute22
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute22.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute22.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute23 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute23
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute23.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute23.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute24 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute24
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute24.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute24.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute25 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute25
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute25.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute25.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute26 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute26
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute26.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute26.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute27 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute27
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute27.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute27.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute28 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute28
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute28.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute28.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute29 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute29
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute29.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute29.zID
		 LEFT OUTER JOIN (SELECT zCheckWithinGroup, zID FROM ztGMR WHERE FlagAttribute30 = 1 AND (zReadyForReview = 0 AND zConfirmed = 0) GROUP BY zCheckWithinGroup, zID) AS SelectFlagAttribute30
		 ON ztGMR.zCheckWithinGroup = SelectFlagAttribute30.zCheckWithinGroup AND ztGMR.zID = SelectFlagAttribute30.zID

  WHERE  ztGMR.zSplit = 1 
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedSubordinateHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



/*AutoConfirmedSubordinate*/

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedSubordinateHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       webxtGMR_SelectionHor.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
INNER JOIN webxtGMR_SelectionHor
ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup
GROUP BY dbo.ztGMR.zCheckWithinGroup, webxtGMR_SelectionHor.zSystem
GO
/****** Object:  View [dbo].[webGMROverviewSplitPoolHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMROverviewSplitPoolHor]
AS
  SELECT dbo.ztGMR.zCheckWithinGroup,
         dbo.ztGMR.Status,
         dbo.ztGMR.zSystem,
         dbo.ztGMR.zType,
         dbo.ztGMR.zSource,
         dbo.ztGMR.zNumber,
         dbo.ztGMR.Number,
         dbo.ztGMR.zMaster,
         dbo.ztGMR.zSubordinate,
         dbo.ztGMR.zLeadSubordinate,
         dbo.ztGMR.zDuplicate,
		 dbo.ztGMR.zSameInstance,
         dbo.ztGMR.zSubordinateTo,
         dbo.ztGMR.zDuplicateTo,
		 dbo.ztGMR.zSameInstanceTo,
         dbo.ztGMR.zID,
         dbo.ztGMR.FlagAttribute01,
		 dbo.ztGMR.zAttribute01,
         dbo.ztGMR.FlagAttribute02,
		 dbo.ztGMR.zAttribute02,
         dbo.ztGMR.FlagAttribute03,
		 dbo.ztGMR.zAttribute03,
         dbo.ztGMR.FlagAttribute04,
		 dbo.ztGMR.zAttribute04,
         dbo.ztGMR.FlagAttribute05,
		 dbo.ztGMR.zAttribute05,
         dbo.ztGMR.FlagAttribute06,
		 dbo.ztGMR.zAttribute06,
         dbo.ztGMR.FlagAttribute07,
		 dbo.ztGMR.zAttribute07,
         dbo.ztGMR.FlagAttribute08,
		 dbo.ztGMR.zAttribute08,
         dbo.ztGMR.FlagAttribute09,
		 dbo.ztGMR.zAttribute09,
         dbo.ztGMR.FlagAttribute10,
		 dbo.ztGMR.zAttribute10,
         dbo.ztGMR.FlagAttribute11,
		 dbo.ztGMR.zAttribute11,
         dbo.ztGMR.FlagAttribute12,
		 dbo.ztGMR.zAttribute12,
         dbo.ztGMR.FlagAttribute13,
		 dbo.ztGMR.zAttribute13,
         dbo.ztGMR.FlagAttribute14,
		 dbo.ztGMR.zAttribute14,
         dbo.ztGMR.FlagAttribute15,
		 dbo.ztGMR.zAttribute15,
         dbo.ztGMR.FlagAttribute16,
		 dbo.ztGMR.zAttribute16,
         dbo.ztGMR.FlagAttribute17,
		 dbo.ztGMR.zAttribute17,
         dbo.ztGMR.FlagAttribute18,
		 dbo.ztGMR.zAttribute18,
         dbo.ztGMR.FlagAttribute19,
		 dbo.ztGMR.zAttribute19,
         dbo.ztGMR.FlagAttribute20,
		 dbo.ztGMR.zAttribute20,
         dbo.ztGMR.FlagAttribute21,
		 dbo.ztGMR.zAttribute21,
         dbo.ztGMR.FlagAttribute22,
		 dbo.ztGMR.zAttribute22,
         dbo.ztGMR.FlagAttribute23,
		 dbo.ztGMR.zAttribute23,
         dbo.ztGMR.FlagAttribute24,
		 dbo.ztGMR.zAttribute24,
         dbo.ztGMR.FlagAttribute25,
		 dbo.ztGMR.zAttribute25,
         dbo.ztGMR.FlagAttribute26,
		 dbo.ztGMR.zAttribute26,
         dbo.ztGMR.FlagAttribute27,
		 dbo.ztGMR.zAttribute27,
         dbo.ztGMR.FlagAttribute28,
		 dbo.ztGMR.zAttribute28,
         dbo.ztGMR.FlagAttribute29,
		 dbo.ztGMR.zAttribute29,
         dbo.ztGMR.FlagAttribute30,
		 dbo.ztGMR.zAttribute30,

		 dbo.ztGMR.zGroupAttribute01,
		 dbo.ztGMR.zGroupAttribute02,
		 dbo.ztGMR.zGroupAttribute03,
		 dbo.ztGMR.zGroupAttribute04,
		 dbo.ztGMR.zGroupAttribute05,

         dbo.ztGMR.zAssignedTo,
         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         'Assign To Me'                                        AS AssignToMe,
         'Undo Assignment'                                     AS UndoAssignment,
         /*START: Cust / Ven / BP Dedup / Consolidation*/
         'CompanyCodeDetails'                                  AS CompanyCodeDetails,
         'TaxNumbers'                                          AS TaxNumbers,
         'PurchasingSalesOrganizationDetails'                  AS PurchasingSalesOrganizationDetails,
         'BankDetails'                                         AS BankDetails,
         /*END: Cust / Ven / BP Dedup / Consolidation*/
         /*START: Material Deduplication*/
         'DescriptionsDetails'                                 AS DescriptionsDetails,
         'UnitOfMeasureDetails'                                AS UnitOfMeasureDetails,
         'EANDetails'                                          AS EANDetails,
         'PlantDetails'                                        AS PlantDetails,
         'ValuationDetails'                                    AS ValuationDetails,
         'POTextDetails'                                       AS POTextDetails,
         'PIRDetails'                                          AS PIRDetails,
         'PurchasingSourceListDetails'                         AS PurchasingSourceListDetails,
         'BOMComponentDetails'                                 AS BOMComponentDetails,
         'PurchaseOrderDetails'                                AS PurchaseOrderDetails,
         'ContractDetails'                                     AS ContractDetails,
         'SalesOrderDetails'                                   AS SalesOrderDetails,
         'MaterialToBOMLinkDetails'                            AS MaterialToBOMLinkDetails,
         /*END: Material Deduplication*/
         'CommentsByRecord'                                    AS [CommentsByRecord],
         'CommentsByIdentifiedGroups'                          AS [CommentsByIdentifiedGroups],
         'ChangedAttributes'                                   AS ChangedAttributes,
         'ToBeDoubleChecked'                                   AS ToBeDoubleChecked,
         'UndoDoubleCheck'                                     AS UndoDoubleCheck,
         'Submit For Review'                                   AS SubmitForReview,
         'Confirm'                                             AS [Confirm],
         'Reject'                                              AS Reject,
         'Undo Split'                                          AS UndoSplit,
         dbo.ztGMR.zMoveRecordToGroup,
         'Move'                                                AS [Move],
         dbo.webztGMR_Comments_LastCommentBySubjectSel.Subject AS [Last_Subject_Comment_By_Record],
         dbo.ztGMR.BoaStatus,
         dbo.ztGMR.zAssignedToOn,
         dbo.ztGMR.zReadyForReview,
         dbo.ztGMR.zReadyForReviewOn,
         dbo.ztGMR.zSplit,
         dbo.ztGMR.zConfirmed,
         dbo.ztGMR.zConfirmedOn,
         dbo.ztGMR.zRejected,
         dbo.ztGMR.zRejectedOn,
         dbo.ztGMR.zRejectedBy,
         dbo.ztGMR.zASSOCIATION_GROUP_NUMBER,
         NULL                                                  AS Info
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webztGMR_Comments_LastCommentBySubjectSel
                      ON dbo.webztGMR_Comments_LastCommentBySubjectSel.zSource = dbo.ztGMR.zSource
                         AND dbo.webztGMR_Comments_LastCommentBySubjectSel.NUMBER = dbo.ztGMR.Number
                         AND dbo.webztGMR_Comments_LastCommentBySubjectSel.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.zSplit = 1 )
         AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
         AND dbo.ztGMR.zReadyForReview = 0
          OR ( dbo.ztGMR.zSplit = 1 )
             AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
             AND dbo.ztGMR.zReadyForReview = 0
             AND dbo.ztGMR.zRejected = 0
          OR ( dbo.ztGMR.zSplit = 1 )
             AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
             AND dbo.ztGMR.zReadyForReview = 0
             AND dbo.ztGMR.zConfirmed = 0 
GO
/****** Object:  View [dbo].[webGMROverviewSingleRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
 
CREATE VIEW [dbo].[webGMROverviewSingleRecordsHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR_SingleRecords.zCheckWithinGroup,
         dbo.ztGMR_SingleRecords.zSource,
         dbo.ztGMR_SingleRecords.zSystem,
         dbo.ztGMR_SingleRecords.zType,
		 dbo.ztGMR_SingleRecords.zNumber,
         dbo.ztGMR_SingleRecords.Number,
         dbo.ztGMR_SingleRecords.zID,
         dbo.ztGMR_SingleRecords.zAttribute01,
         dbo.ztGMR_SingleRecords.zAttribute02,
         dbo.ztGMR_SingleRecords.zAttribute03,
         dbo.ztGMR_SingleRecords.zAttribute04,
         dbo.ztGMR_SingleRecords.zAttribute05,
         dbo.ztGMR_SingleRecords.zAttribute06,
         dbo.ztGMR_SingleRecords.zAttribute07,
         dbo.ztGMR_SingleRecords.zAttribute08,
         dbo.ztGMR_SingleRecords.zAttribute09,
		 dbo.ztGMR_SingleRecords.zAttribute10,
         dbo.ztGMR_SingleRecords.zAttribute11,
         dbo.ztGMR_SingleRecords.zAttribute12,
         dbo.ztGMR_SingleRecords.zAttribute13,
         dbo.ztGMR_SingleRecords.zAttribute14,
         dbo.ztGMR_SingleRecords.zAttribute15,
         dbo.ztGMR_SingleRecords.zAttribute16,
         dbo.ztGMR_SingleRecords.zAttribute17,
         dbo.ztGMR_SingleRecords.zAttribute18,
		 dbo.ztGMR_SingleRecords.zAttribute19,
		 dbo.ztGMR_SingleRecords.zAttribute20,
		 dbo.ztGMR_SingleRecords.zAttribute21,
         dbo.ztGMR_SingleRecords.zAttribute22,
		 dbo.ztGMR_SingleRecords.zAttribute23,
		 dbo.ztGMR_SingleRecords.zAttribute24,
		 dbo.ztGMR_SingleRecords.zAttribute25,
		 dbo.ztGMR_SingleRecords.zAttribute26,
		 dbo.ztGMR_SingleRecords.zAttribute27,
		 dbo.ztGMR_SingleRecords.zAttribute28,
		 dbo.ztGMR_SingleRecords.zAttribute29,
		 dbo.ztGMR_SingleRecords.zAttribute30,
         dbo.ztGMR_SingleRecords.zSplit,
 
		 /*START: Cust / Ven / BP Dedup / Consolidation*/
		 'BPRelatedCustomerOrSupplier'					AS BPRelatedCustomerOrSupplier,
         'CompanyCodeDetails'                           AS CompanyCodeDetails,
		 'TaxNumbers'								    AS TaxNumbers,
         'PurchasingSalesOrganizationDetails'           AS PurchasingSalesOrganizationDetails,
         'BankDetails'                                  AS BankDetails,
		 /*END: Cust / Ven / BP Dedup / Consolidation*/
 
		 /*START: Material Deduplication*/
		 'DescriptionsDetails'							AS DescriptionsDetails,
		 'UnitOfMeasureDetails'							AS UnitOfMeasureDetails,
		 'EANDetails'									AS EANDetails,
		 'PlantDetails'									AS PlantDetails,
		 'ValuationDetails'								AS ValuationDetails,
		 'POTextDetails'								AS POTextDetails,
		 'PIRDetails'									AS PIRDetails,
		 'PurchasingSourceListDetails'					AS PurchasingSourceListDetails,
		 'BOMComponentDetails'							AS BOMComponentDetails,
		 'PurchaseOrderDetails'							AS PurchaseOrderDetails,
		 'ContractDetails'								AS ContractDetails,
		 'SalesOrderDetails'							AS SalesOrderDetails,
		 'MaterialToBOMLinkDetails'						AS MaterialToBOMLinkDetails,
		 /*END: Material Deduplication*/
 
         'Add to Split Pool'                            AS AddToSplitPool,
         dbo.ztGMR_SingleRecords.zMoveRecordToGroup,
         'Move'                                         AS [Move]
		 ,NULL AS GMRInfo
  FROM   dbo.ztGMR_SingleRecords
  /*CP 20260305 for BPDD conditions*/
		 LEFT OUTER JOIN webGMR_BPDD_zTypeBP_SingleRecordsSel
		 ON  webGMR_BPDD_zTypeBP_SingleRecordsSel.zCheckWithinGroup = ztGMR_SingleRecords.zCheckWithinGroup
		 AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zReviewType = ztGMR_SingleRecords.zReviewType
		 AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zSystem = ztGMR_SingleRecords.zSystem
		 AND webGMR_BPDD_zTypeBP_SingleRecordsSel.zNumber = ztGMR_SingleRecords.zNumber
  WHERE  
  /*CP 20251119 for BPDD - only show the BP in the header and the linked Customer or Supplier if existing not. Those will be shown in the child pane. 
  All other logic for other zReviewTypes remain the same*/
 
  (/*include all records from all different zReviewType other than BPDD */
  (( ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER IS NULL
            OR ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER = 0 )
         AND ( ztGMR_SingleRecords.zSplit = 0 OR ztGMR_SingleRecords.zSplit is null) AND ztGMR_SingleRecords.zReviewType <> 'BPDD')
 
  OR
  /*BPDD specific conditions from here*/
  (( ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER IS NULL
            OR ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER = 0 )
         AND ( ztGMR_SingleRecords.zSplit = 0 OR ztGMR_SingleRecords.zSplit is null) AND ztGMR_SingleRecords.zReviewType = 'BPDD'
 
  AND 
  (
  ( /*Only include CUST or SUPP records if they do not have a related BP - and BP record with NO CUST or SUPP records*/
  (webGMR_BPDD_zTypeBP_SingleRecordsSel.zCheckWithinGroup IS NULL
  AND ztGMR_SingleRecords.zType IN ('CUST', 'SUPP', 'BP')))
 
  OR
  (/*Include only the BP record when CUST or SUPP records exists of them*/
  webGMR_BPDD_zTypeBP_SingleRecordsSel.zCheckWithinGroup IS NOT NULL 
  AND ztGMR_SingleRecords.zType NOT IN ('CUST', 'SUPP'))
		 ))
  )
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel010]
AS
SELECT zCheckWithinGroup, zSystem, ZASSOCIATION_GROUP_NUMBER, zConfirmed
FROM  dbo.ztGMR
GROUP BY zSystem, ZASSOCIATION_GROUP_NUMBER, zConfirmed, zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel020]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel020]
AS
SELECT        zCheckWithinGroup, zSystem, ZASSOCIATION_GROUP_NUMBER, COUNT(*) AS Count
FROM            dbo.webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel010
GROUP BY zSystem, ZASSOCIATION_GROUP_NUMBER, zCheckWithinGroup
HAVING        (COUNT(*) > 1)
GO
/****** Object:  View [dbo].[webGMRSystemSelectionDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRSystemSelectionDcv]
AS
SELECT DISTINCT ISNULL(UserEmail, 'fakeemail.com') boaUserEmail, xtGMR_Selection.zCheckWithinGroup
FROM xtGMR_Selection
LEFT OUTER JOIN boaUserzCheckWithinGroupSel
ON xtGMR_Selection.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, dbo.ztGMR.zSource, dbo.ztGMR.zSystem, dbo.ztGMR.Number, dbo.ztGMR.ASSOCIATION_GROUP_NUMBER, 
dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zReadyForReview, 0 AS zReadyForReviewNew, dbo.ztGMR.zReadyForReviewOn, NULL AS zReadyForReviewOnNew, 
dbo.ztGMR.zConfirmed, 0 AS zConfirmedNew, dbo.ztGMR.zConfirmedOn, NULL AS zConfirmedOnNew, dbo.ztGMR.zConfirmedBy, NULL AS zConfirmedByNew, 
dbo.ztGMR.zID, NULL AS zIDNew
FROM dbo.ztGMR 
INNER JOIN
dbo.webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel020 
ON  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel020.ZASSOCIATION_GROUP_NUMBER 
AND dbo.ztGMR.zCheckWithinGroup = dbo.webGMROverviewSplitPool_UndoSplitRemoveConfirmedUpdSel020.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_OverviewCountVer]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_OverviewCountVer]
AS
SELECT

webxtGMR_SelectionHor.zCheckWithinGroup
,NULL              AS Groups
,AllCounts.AllOpenGroups
,AllCounts.AssignedGroups
,ISNULL(MyAssignedGroups.Count, 0) AS MyAssignedGroups
,AllCounts.ToBeDoubleChecked
,AllCounts.ReadyForReview
,AllCounts.RejectedGroups
,AllCounts.ConfirmedGroups
,AllCounts.AllGroups
,NULL              AS Split
, ISNULL(SplitPool.Count, 0) AS SplitPool
,NULL              AS ReadyForMigration
, ISNULL(SingleRecords.Count, 0) AS SingleRecords
, ISNULL(AutoConfirmedGroups.Count, 0) AS AutoConfirmedGroups
, ISNULL(IdentifiedRecordsAndGroups.Count, 0) AS IdentifiedRecordsAndGroups
, boaUserzCheckWithinGroupSel.UserEmail AS boaUserEmail
FROM webxtGMR_SelectionHor 
INNER JOIN dbo.boaUserzCheckWithinGroupSel 
ON boaUserzCheckWithinGroupSel.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup


LEFT OUTER JOIN
(SELECT 'MyAssignedGroups' AS OverviewName, zCheckWithinGroup, boaUserEmail, COUNT(webGMROverviewAssignedToHor.zCheckWithinGroup) as Count 
FROM webGMROverviewAssignedToHor WHERE zAssignedTo = boaUserEmail
GROUP BY zCheckWithinGroup, boaUserEmail) AS MyAssignedGroups
ON MyAssignedGroups.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup AND MyAssignedGroups.boaUserEmail = boaUserzCheckWithinGroupSel.UserEmail


LEFT OUTER JOIN
(SELECT zCheckWithinGroup
, boaUserEmail
, Sum(CASE WHEN ( ( zConfirmed = 0 AND zReadyForReview = 0 ) OR ( zConfirmed = 0 AND zReadyForReview = 0 AND zRejected = 1 ) OR ( zConfirmed = 0 )) THEN 1 ELSE 0 END) AS AllOpenGroups
, Sum(CASE WHEN (zConfirmed = 0 AND zReadyForReview = 0 AND zAssignedTo IS NOT NULL) THEN 1 ELSE 0 END) AS AssignedGroups
--, Sum(CASE WHEN (zConfirmed = 0 AND zReadyForReview = 0 AND zAssignedTo = boaUserzCheckWithinGroupSel.UserEmail) THEN 1 ELSE 0 END) AS MyAssignedGroups
, Sum(CASE WHEN (zConfirmed = 0 AND zDoubleCheck = 1 ) THEN 1 ELSE 0 END) AS ToBeDoubleChecked
,Sum(CASE WHEN (zConfirmed = 0 AND zReadyForReview = 1) THEN 1 ELSE 0 END) AS ReadyForReview
,Sum(CASE WHEN (zRejected = 1) THEN 1 ELSE 0 END) AS RejectedGroups
,Sum(CASE WHEN (zConfirmed = 1 AND zReadyForReview = 1 AND zConfirmedBy <> 'AutoConfirmation') THEN 1 ELSE 0 END) AS ConfirmedGroups
, COUNT(webGMROverviewHor.zCheckWithinGroup) as AllGroups
FROM webGMROverviewHor
GROUP BY zCheckWithinGroup, boaUserEmail) AS AllCounts
ON AllCounts.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup AND AllCounts.boaUserEmail = boaUserzCheckWithinGroupSel.UserEmail

LEFT OUTER JOIN
(SELECT 'SplitPool' AS OverviewName, zCheckWithinGroup, COUNT(webGMROverviewSplitPoolHor.zCheckWithinGroup) as Count 
FROM webGMROverviewSplitPoolHor
GROUP BY zCheckWithinGroup) AS SplitPool
ON SplitPool.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

LEFT OUTER JOIN
(SELECT 'SingleRecords' AS OverviewName, zCheckWithinGroup, COUNT(webGMROverviewSingleRecordsHor.zCheckWithinGroup) as Count 
FROM webGMROverviewSingleRecordsHor
GROUP BY zCheckWithinGroup) AS SingleRecords
ON SingleRecords.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

LEFT OUTER JOIN
(SELECT 'AutoConfirmedGroups' AS OverviewName, zCheckWithinGroup, boaUserEmail, COUNT(webGMROverviewAutoConfirmedHor.zCheckWithinGroup) as Count 
FROM webGMROverviewAutoConfirmedHor
GROUP BY zCheckWithinGroup, boaUserEmail) AS AutoConfirmedGroups
ON AutoConfirmedGroups.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

LEFT OUTER JOIN
(SELECT 'IdentifiedRecordsAndGroups' AS OverviewName, zCheckWithinGroup, boaUserEmail, COUNT(webGMROverviewNewIdentifiedRecordHor.zCheckWithinGroup) as Count 
FROM webGMROverviewNewIdentifiedRecordHor
GROUP BY zCheckWithinGroup, boaUserEmail) AS IdentifiedRecordsAndGroups
ON IdentifiedRecordsAndGroups.zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup AND IdentifiedRecordsAndGroups.boaUserEmail = boaUserzCheckWithinGroupSel.UserEmail


GO
/****** Object:  View [dbo].[webGMR_zAssignedToSomeOneUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_zAssignedToSomeOneUpdSel010]
AS
SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zAssignedTo, zAssignedToOn
FROM ztGMR 
WHERE ASSOCIATION_GROUP_RANK = 'M' --AND zAssignedTo IS NOT NULL
GO
/****** Object:  View [dbo].[webGMR_zAssignedToSomeOneUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zAssignedToSomeOneUpdSel]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSource
, ztGMR.Number
, ztGMR.zASSOCIATION_GROUP_NUMBER
, ztGMR.zAssignedTo
, ztGMR.zAssignedToOn
, webGMR_zAssignedToSomeOneUpdSel010.zAssignedToOn AS zAssignedToOnNew
, webGMR_zAssignedToSomeOneUpdSel010.zAssignedTo AS zAssignedToNew
FROM ztGMR
INNER JOIN webGMR_zAssignedToSomeOneUpdSel010
ON  webGMR_zAssignedToSomeOneUpdSel010.zCheckWithinGroup = ztGMR.zCheckWithinGroup
AND webGMR_zAssignedToSomeOneUpdSel010.zASSOCIATION_GROUP_NUMBER = ztGMR.ZASSOCIATION_GROUP_NUMBER
WHERE ISNULL(ztGMR.zAssignedTo, '') <> ISNULL(webGMR_zAssignedToSomeOneUpdSel010.zAssignedTo, '')
GO
/****** Object:  View [dbo].[webGMRUserControlViewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRUserControlViewHor]
AS
SELECT UserGroup, [Column], ControlStatus, Comment
FROM xtGMRUserControlView

GO
/****** Object:  View [dbo].[webGMRUcV]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRUcV]
AS

SELECT UserGroup AS boaUserGroup, [Column] AS boaColumn, ControlStatus AS boaControlStatus
FROM webGMRUserControlViewHor

GO
/****** Object:  View [dbo].[webDeploymentXrefSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webDeploymentXrefSel]
AS
SELECT [Priority]
      ,[DeploymentID]
      ,[DeploymentName]
      ,[SourceSystemID]
      ,[OrganizationalLevel]
      ,[OrganizationValue]
      ,[OrgDerivationLevel]
  --FROM [dswDynamicContext].[dbo].[ztDeploymentXref]
  FROM [ztDeploymentXref]
GO
/****** Object:  View [dbo].[webDeploymentXrefBatchGroupSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webDeploymentXrefBatchGroupSel]
AS
SELECT zCheckWithinGroup
	  ,[Priority]
      ,[DeploymentID]
      ,xtGMR_Selection.[DeploymentName]
      ,[SourceSystemID]
      ,[OrganizationalLevel]
      ,[OrganizationValue]
      ,[OrgDerivationLevel]
  FROM webDeploymentXrefSel
  INNER JOIN xtGMR_Selection
  ON webDeploymentXrefSel.DeploymentName = xtGMR_Selection.Deployment
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zDuplicateSplitUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_UpdatezID_zDuplicateSplitUpdSel010]
AS
SELECT Number, zDuplicate, zDuplicateTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 1), '_', '')+'_'+ REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 2), '_', '') AS zSourceTo,
REPLACE(dbo.boaGetWord(dbo.ztGMR.zDuplicateTo, 3), '_', '') AS NumberTo,
zASSOCIATION_GROUP_NUMBER, zID, zCheckWithinGroup, zSource
FROM ztGMR
WHERE zDuplicate = 1
AND zSplit = 1
AND zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMR_UpdatezID_zDuplicateSplitUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_UpdatezID_zDuplicateSplitUpdSel]
AS 
SELECT webGMR_UpdatezID_zDuplicateSplitUpdSel010.zCheckWithinGroup, 
webGMR_UpdatezID_zDuplicateSplitUpdSel010.zASSOCIATION_GROUP_NUMBER,
webGMR_UpdatezID_zDuplicateSplitUpdSel010.zSource,  
webGMR_UpdatezID_zDuplicateSplitUpdSel010.Number,  
webGMR_UpdatezID_zDuplicateSplitUpdSel010.zID, 
ztGMR.zID as zIDNew
FROM ztGMR 
INNER JOIN webGMR_UpdatezID_zDuplicateSplitUpdSel010
ON  ztGMR.zSource = webGMR_UpdatezID_zDuplicateSplitUpdSel010.zSourceTo
AND ztGMR.Number = webGMR_UpdatezID_zDuplicateSplitUpdSel010.NumberTo
AND ztGMR.zCheckWithinGroup = webGMR_UpdatezID_zDuplicateSplitUpdSel010.zCheckWithinGroup
WHERE 
zMaster = 1 AND zConfirmed = 0 AND zSplit = 1
OR 
zSubordinate = 1 AND zConfirmed = 0 AND zSplit = 1
GO
/****** Object:  View [dbo].[webGMROverviewRejectedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMROverviewRejectedHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zRejected,
                  dbo.ztGMR.zRejectedOn,
                  dbo.ztGMR.zRejectedBy,
                  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND dbo.ztGMR.zRejected = 1
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webDeploymentXrefDeploymentNameSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[webDeploymentXrefDeploymentNameSel]
AS
SELECT DISTINCT [Priority]
      ,[DeploymentID]
      ,xtGMR_Selection.[DeploymentName]
      ,[SourceSystemID]
      ,[OrganizationalLevel]
      ,[OrganizationValue]
      ,[OrgDerivationLevel]
  FROM webDeploymentXrefSel
  INNER JOIN xtGMR_Selection
  ON webDeploymentXrefSel.DeploymentName = xtGMR_Selection.Deployment
GO
/****** Object:  View [dbo].[webGMR_UndoSplitSetAssignedToUpdSel010]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_UndoSplitSetAssignedToUpdSel010]
AS
SELECT DISTINCT zAssignedTo, ASSOCIATION_GROUP_NUMBER, zAssignedToOn, zCheckWithinGroup
FROM   dbo.ztGMR
WHERE (zAssignedTo IS NOT NULL)
GO
/****** Object:  View [dbo].[webGMR_UndoSplitSetAssignedToUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_UndoSplitSetAssignedToUpdSel]
AS
SELECT dbo.ztGMR.zSource, dbo.ztGMR.Number, dbo.ztGMR.zCheckWithinGroup, 
	   dbo.ztGMR.zAssignedTo, dbo.webGMR_UndoSplitSetAssignedToUpdSel010.zAssignedTo AS zAssignedToNew, 
	   dbo.ztGMR.ASSOCIATION_GROUP_NUMBER, 
       dbo.ztGMR.zASSOCIATION_GROUP_NUMBER, dbo.ztGMR.zAssignedToOn, 
	   dbo.webGMR_UndoSplitSetAssignedToUpdSel010.zAssignedToOn AS zAssignedToOnNew
FROM   dbo.ztGMR INNER JOIN
             dbo.webGMR_UndoSplitSetAssignedToUpdSel010 ON 
			 dbo.webGMR_UndoSplitSetAssignedToUpdSel010.ASSOCIATION_GROUP_NUMBER = dbo.ztGMR.ASSOCIATION_GROUP_NUMBER 
			 AND dbo.webGMR_UndoSplitSetAssignedToUpdSel010.zCheckWithinGroup = dbo.ztGMR.zCheckWithinGroup
WHERE (dbo.ztGMR.zAssignedTo IS NULL) 
AND (dbo.ztGMR.zASSOCIATION_GROUP_NUMBER = dbo.ztGMR.ASSOCIATION_GROUP_NUMBER)
GO
/****** Object:  View [dbo].[webGMROverviewConfirmedHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMROverviewConfirmedHor]
AS
  select /*DISTINCT*/ [zSource],
                  [zSystem],
                  dbo.ztGMR.zType,
                  ztGMR.[zCheckWithinGroup],
                  [Number],
                  [zID],
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  [zAssignedTo],
                  [zAssignedToOn],
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  ztGMR.[ASSOCIATION_GROUP_NUMBER],
                  ztGMR.[zASSOCIATION_GROUP_NUMBER],
                  [ASSOCIATION_GROUP_RANK],
                  [zReadyForReview],
                  [zReadyForReviewOn],
                  [zConfirmed],
                  [zConfirmedOn],
                  [zConfirmedBy],
                  [zSplit],
                  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  from   ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  where  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND dbo.ztGMR.zConfirmed = 1
         AND dbo.ztGMR.zReadyForReview = 1
         AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
         AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zSubordinateToList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO










CREATE VIEW [dbo].[webGMROverviewSplitPool_zSubordinateToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zSubordinate,
         b.zSource + N'_' + b.Number                     AS zSubordinateTo, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSubordinateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSubordinateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSubordinateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSubordinateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  
 /*20210623 CP: set in the vert. view of Flags Parameter zOneSubordinatePerMaster = 1 - only one Subordinate per Master can be set*/
 LEFT OUTER JOIN webGMR_zSubordinateToListDistinctSel 
 ON a.zCheckWithinGroup = webGMR_zSubordinateToListDistinctSel.zCheckWithinGroup
 AND (a.zSource <> webGMR_zSubordinateToListDistinctSel.zSource
 OR a.Number <> webGMR_zSubordinateToListDistinctSel.Number)
 AND b.zSource + N'_' + b.Number = webGMR_zSubordinateToListDistinctSel.zSubordinateTo
  
  WHERE  a.zSubordinate = 1 
  AND a.zReadyForReview <> 1 
  AND a.zConfirmed <> 1 
  AND a.zSplit = 1
  AND b.zReadyForReview <> 1 
  AND b.zConfirmed <> 1 
  AND b.zSplit = 1
  AND xtGMR_Selection.zFreeze = 0
  AND b.zMaster = 1 
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2)

  /*20210623: only relevant when zOneSubordinatePerMaster = 1*/
  AND webGMR_zSubordinateToListDistinctSel.zSubordinateTo IS NULL
  
GO
/****** Object:  View [dbo].[webGMR_UserList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UserList]
AS
SELECT dbo.boaUserzCheckWithinGroupSel.zCheckWithinGroup
, dbo.BOAUsersEmailSel.UserID
, dbo.BOAUsersEmailSel.UserEmail
, dbo.BOAUsersEmailSel.Name
, dbo.BOAUsersEmailSel.EMailAddress
FROM dbo.boaUserzCheckWithinGroupSel 
INNER JOIN dbo.BOAUsersEmailSel 
ON dbo.BOAUsersEmailSel.UserEmail = dbo.boaUserzCheckWithinGroupSel.UserEmail 
GO
/****** Object:  View [dbo].[webGMRGroupsDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMRGroupsDcv]
AS
  SELECT  dbo.ztGMR.zSource,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zCheckWithinGroup,
                  dbo.webGMR_GroupStatusSel.GroupStatus,
                  dbo.ztGMR.zSplit,
                  CASE
                    WHEN dbo.ztGMR.zReadyForReview = 1
                          OR dbo.ztGMR.zConfirmed = 1 THEN 0
                    ELSE 1
                  END                                                                   AS boaEdit,
                  
				  CASE WHEN (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail
							 AND ztGMR.zReadyForReview = 0 
							 AND webGMR_GroupStatusSel.GroupStatus = 'CranSoft.Status.Running'
							 AND ztGMR.zDoubleCheck = 0) THEN 1
							 WHEN (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
							 OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') <> '' AND Level03Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level03 needs to contain the same value as the Security Role where the user is*/
							 OR Level03Check.IsReviewer = 0  --user defined role 
							 THEN 0 ELSE 0 END AS SubmitForReview,
				  
                  CASE WHEN dbo.ztGMR.zAssignedTo IS NULL THEN 1 ELSE 0 END AS AssignToMe,

                  /*A user can still undo the assignemnt of another one. If it shouldn't be the case, then include the following line in the case.
							 AND (dbo.ztGMR.zAssignedTo = dbo.boaUserzCheckWithinGroupSel.UserEmail)*/
							CASE WHEN dbo.ztGMR.zAssignedTo IS NOT NULL AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0 THEN 1 ELSE 0 END AS UndoAssignment,

				  (ISNULL
                             ((SELECT        0 AS Expr1
                                 WHERE        (dbo.xtGMR_Selection.SubmitForReviewButton = 1) AND ((dbo.ztGMR.zReadyForReview = 0) OR
                                              (dbo.ztGMR.zConfirmed = 1)) 
											  OR ((dbo.xtGMR_Selection.SubmitForReviewButton = 0) AND ( dbo.ztGMR.zReadyForReview = 1 ))
											  OR ( dbo.xtGMR_Selection.zFreeze = 1 )
											  OR ( dbo.webGMR_GroupStatusSel.GroupStatus <> 'CranSoft.Status.Running' )
											  OR ( ISNULL(dbo.ztGMR.zConfirmed, 0) = 1 )
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel04, '') <> '' AND Level04Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level04 needs to contain the same value as the Security Role where the user is*/
											  OR Level04Check.IsApprover = 0  --user defined role
											  ), 1))  AS [Confirm], 	
				  (ISNULL
                             ((SELECT        0 AS Expr1
                                 WHERE        (dbo.ztGMR.zReadyForReview = 0) OR
                                              (dbo.ztGMR.zRejected = 1)
											  OR ( dbo.xtGMR_Selection.zFreeze = 1 )
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = ''  AND Level02Check.SecurityDefinitionValue IS NULL)  /*CP 20220222: User needs to be assigned to the security in Level02. Applies for local where there is not any further Level after it*/
											  OR (ISNULL(ztGMR.zHierarchyLevel01, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel02, '') <> '' AND ISNULL(ztGMR.zHierarchyLevel04, '') <> '' AND Level04Check.SecurityDefinitionValue IS NULL) /*CP 20220222: User needs to be assigned to the security in Level02 and Level04 needs to contain the same value as the Security Role where the user is*/
											  OR Level04Check.IsApprover = 0  --user defined role
											  ), 1))  AS Reject, 
				  /*New for Level03 - it checks if the user is in Level02 for a single value, when it's the same in Level03 then the user is allowed to edit the record*/
				  ztGMR.zHierarchyLevel01,
				  ztGMR.zHierarchyLevel02,
				  ztGMR.zHierarchyLevel03,
				  ztGMR.zHierarchyLevel04,

                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zReadyForReview,
                  dbo.boaUserzCheckWithinGroupSel.UserEmail AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_GroupStatusSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup
                         AND dbo.ztGMR.zASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.zASSOCIATION_GROUP_NUMBER
         INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
         INNER JOIN dbo.xtGMR_Selection
                 ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup

		 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level02Check
				 ON ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level02Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level03Check
				 ON ztGMR.zHierarchyLevel03 = Level03Check.SecurityDefinitionValue /*Level03 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level03Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level03Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level04Check
				 ON ztGMR.zHierarchyLevel04 = Level04Check.SecurityDefinitionValue /*Level04 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level04Check.UserID
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level04Check.zCheckWithinGroup
  WHERE  ztGMR.ASSOCIATION_GROUP_RANK = 'M'
         AND ztGMR.zSplit = 0 

GO
/****** Object:  View [dbo].[webGMR_OverviewCountWithLevelVer]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_OverviewCountWithLevelVer]
AS
  SELECT dbo.ztGMR.zCheckWithinGroup,
         webxtGMR_SelectionHor.zSystem,
         NULL              AS Groups,
         Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                          AND ( dbo.ztGMR.zRejected = 1 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END)          AS AllOpenGroups,

			 Sum(CASE
               WHEN (/*(ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR */(ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail)) AND (
					( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                          AND ( dbo.ztGMR.zRejected = 1 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) ) THEN 1
               ELSE 0
             END)         AS AllMyOpenGroups,


         Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END)          AS AssignedGroups,


         Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo = boaUserzCheckWithinGroupSel.UserEmail ) ) THEN 1
               ELSE 0
             END)          AS MyPersonalAssignedGroups,

			 Sum(CASE
               WHEN   ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail)) AND (
					  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo = boaUserzCheckWithinGroupSel.UserEmail ) ) THEN 1
               ELSE 0
             END)          AS MyAssignedGroups,

		         /*INI 2022-02-08 - Add button to review double check */
         Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zDoubleCheck = 1 ) ) THEN 1
               ELSE 0
             END)          AS ToBeDoubleChecked,
		 Sum(CASE
               WHEN ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail)) AND (
					( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zDoubleCheck = 1 ) ) ) THEN 1
               ELSE 0
             END)          AS MyToBeDoubleCheckedGroups,
         /*END 2022-02-08 - Add button to review double check */
         Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END)          AS ReadyForReview,
		 Sum(CASE
               WHEN ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail)) AND (
					( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END)          AS MyReadyForReviewGroups,
         Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END)          AS RejectedGroups,
		 Sum(CASE
               WHEN ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level04Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level04Check.UserEmail)) AND (
					( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) ) THEN 1
               ELSE 0
             END)          AS MyRejectedGroups,
         Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END)          AS ConfirmedRecords,
		 Sum(CASE
               WHEN ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level04Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level04Check.UserEmail)) AND (
					( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END)          AS MyConfirmedRecords,
         Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END)          AS AllGroups,
         NULL              AS Split,
         Sum(CASE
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
             END)          AS SplitPool,
		 Sum(CASE
               WHEN ((ISNULL(ztGMR.zHierarchyLevel01, '') = '' AND ISNULL(ztGMR.zHierarchyLevel02, '') = '' AND ISNULL(ztGMR.zHierarchyLevel03, '') = '' AND ISNULL(ztGMR.zHierarchyLevel04, '') = '') 
						 OR (ztGMR.zCheckWithinGroup = Level02Check.zCheckWithinGroup AND ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail)) AND (
					( ( dbo.ztGMR.zSplit = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                       OR ( dbo.ztGMR.zSplit = 1 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zRejected = 0 )
                       OR ( dbo.ztGMR.zSplit = 1 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER IS NULL )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zConfirmed = 0 ) ) ) THEN 1
               ELSE 0
             END)          AS MySplitPool,
         NULL              AS ReadyForMigration,
         Sum(CASE
               WHEN ( ( ASSOCIATION_GROUP_NUMBER IS NULL
                         OR ASSOCIATION_GROUP_NUMBER = 0 )
                      AND ( zSplit = 0 )
                    /*NotNeeded 20200723: AND ( zGMRID IS NULL )*/ ) THEN 1
               ELSE 0
             END)          AS SingleRecords,
         Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ztGMR.zConfirmedBy = 'AutoConfirmation'
                    AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END)          AS AutoConfirmedGroups,
         Sum(CASE
               WHEN ( ( dbo.ztGMR.zReadyForReview = 1 )
                      AND ( dbo.ztGMR.zConfirmed = 1 )
                      AND zMaster = 1 ) THEN 1
               ELSE 0
             END)          AS IdentifiedRecordsAndGroups
         ,boaUserzCheckWithinGroupSel.UserEmail as boaUserEmail
  FROM   dbo.ztGMR
         INNER JOIN dbo.boaUserzCheckWithinGroupSel ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
         INNER JOIN webxtGMR_SelectionHor
                 ON [ztGMR].zCheckWithinGroup = webxtGMR_SelectionHor.zCheckWithinGroup

/*Hierarchies*/
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level02Check
				 ON ztGMR.zHierarchyLevel02 = Level02Check.SecurityDefinitionValue
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level02Check.UserEmail
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level02Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level03Check /*Level 3 can flag/edit and click on submit for review*/
				 ON ztGMR.zHierarchyLevel03 = Level03Check.SecurityDefinitionValue /*Level03 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level03Check.UserEmail
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level03Check.zCheckWithinGroup
				 
				 LEFT OUTER JOIN boaUserGMRSecurityDefinitionValueSel Level04Check /*Level 4 can confirm or reject*/
				 ON ztGMR.zHierarchyLevel04 = Level04Check.SecurityDefinitionValue /*Level04 is based on the value in Level02*/
				 AND boaUserzCheckWithinGroupSel.UserEmail = Level04Check.UserEmail
				 AND boaUserzCheckWithinGroupSel.zCheckWithinGroup = Level04Check.zCheckWithinGroup

				
  GROUP  BY dbo.ztGMR.zCheckWithinGroup,
            webxtGMR_SelectionHor.zSystem,
            boaUserzCheckWithinGroupSel.UserEmail 



GO
/****** Object:  View [dbo].[webGMROverviewOpenHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMROverviewOpenHor]
AS
  SELECT /*DISTINCT*/
  dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.zReviewType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.ztGMR.zAssignedTo,
                  dbo.ztGMR.zAssignedToOn,
                  dbo.webGMR_GroupStatusSel.GroupStatus,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.zDoubleCheck                                                             AS ToBeDoubleChecked,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.zRejected,
                  dbo.ztGMR.zRejectedOn,
                  dbo.ztGMR.zRejectedBy,
                  NULL                                                                               AS AssignToMe,
                  NULL                                                                               AS UndoAssignment,
                  NULL                                                                               AS SubmitForReview,
                  NULL                                                                               AS DownloadAllGroups,
                  dbo.ztGMR.zSplit,
                  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         LEFT OUTER JOIN dbo.webGMR_GroupStatusSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_GroupStatusSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_GroupStatusSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND dbo.ztGMR.zConfirmed = 0
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
              If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[webGMROverviewReadyForReviewHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewReadyForReviewHor]
AS
  SELECT /*DISTINCT*/ dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zType,
                  dbo.ztGMR.Number,
                  dbo.ztGMR.zID,
                  dbo.ztGMR.zAttribute01,
                  dbo.ztGMR.zAttribute02,
                  dbo.ztGMR.zAttribute03,
                  dbo.ztGMR.zAttribute04,
                  dbo.ztGMR.zAttribute05,
                  dbo.ztGMR.zAttribute06,
                  dbo.ztGMR.zAttribute07,
                  dbo.ztGMR.zAttribute08,
                  dbo.ztGMR.zAttribute09,
                  dbo.ztGMR.zAttribute10,
                  dbo.ztGMR.zAttribute11,
                  dbo.ztGMR.zAttribute12,
                  dbo.ztGMR.zAttribute13,
                  dbo.ztGMR.zAttribute14,
                  dbo.ztGMR.zAttribute15,
                  dbo.ztGMR.zAttribute16,
                  dbo.ztGMR.zAttribute17,
                  dbo.ztGMR.zAttribute18,
                  dbo.ztGMR.zAttribute19,
                  dbo.ztGMR.zAttribute20,
                  dbo.ztGMR.zAttribute21,
                  dbo.ztGMR.zAttribute22,
                  dbo.ztGMR.zAttribute23,
                  dbo.ztGMR.zAttribute24,
                  dbo.ztGMR.zAttribute25,
                  dbo.ztGMR.zAttribute26,
                  dbo.ztGMR.zAttribute27,
                  dbo.ztGMR.zAttribute28,
                  dbo.ztGMR.zAttribute29,
                  dbo.ztGMR.zAttribute30,
                  dbo.ztGMR.zHierarchyLevel01,
                  dbo.ztGMR.zHierarchyLevel02,
                  dbo.ztGMR.zHierarchyLevel03,
                  dbo.ztGMR.zHierarchyLevel04,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.Count                                  AS Details,
                  dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.DetailsCount,
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.ASSOCIATION_GROUP_RANK,
                  dbo.ztGMR.zDoubleCheck                                                             AS ToBeDoubleChecked,
                  dbo.ztGMR.zReadyForReview,
                  dbo.ztGMR.zReadyForReviewOn,
                  dbo.ztGMR.zConfirmed,
                  dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
                  dbo.ztGMR.zAssignedTo                                                              AS SubmittedFrom,
                  NULL                                                                               AS DownloadAllGroups,
                  'Confirm'                                                                          AS Confirm,
                  'Reject'                                                                           AS Reject,
                  CASE
                    WHEN xtGMR_SecurityRolesUser.UserEmail IS NULL THEN boaUserzCheckWithinGroupSel.UserEmail
                    ELSE xtGMR_SecurityRolesUser.UserEmail
                  END                                                                                AS boaUserEmail
  FROM   dbo.ztGMR
         LEFT OUTER JOIN dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel
                      ON dbo.ztGMR.zCheckWithinGroup = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.zCheckWithinGroup
                         AND dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER = dbo.webGMR_ASSOCIATION_GROUP_NUMBERCountSel.ZASSOCIATION_GROUP_NUMBER
         /*CP 20220224 New left outer join*/
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRoles
                      ON xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                         AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.zActive = 1
         LEFT OUTER JOIN WRKMATCHREVIEW.dbo.xtGMR_SecurityRolesUser
                      ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
                         AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName
         LEFT OUTER JOIN dbo.boaUserzCheckWithinGroupSel
                      ON ztGMR.zCheckWithinGroup = boaUserzCheckWithinGroupSel.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
         AND ( ISNULL(dbo.ztGMR.zReadyForReview, 0) = 1 )
         AND ( ISNULL(dbo.ztGMR.zConfirmed, 0) = 0 )
         AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
         /*CP 20220224: If the Security Definition Value in xtGMR_SecurityRoles is the same as in ztGMR.zHierarchyLevel02 and it is active, show it. 
           If there is not any zHierarchyLevel02 maintained, then show it.*/
         AND ( ( xtGMR_SecurityRoles.SecurityDefinitionValue = ztGMR.zHierarchyLevel02
                 AND xtGMR_SecurityRoles.zCheckWithinGroup = ztGMR.zCheckWithinGroup
                 AND xtGMR_SecurityRoles.zActive = 1 
				 AND xtGMR_SecurityRolesUser.UserEmail = boaUserzCheckWithinGroupSel.UserEmail)
                OR ( ztGMR.zHierarchyLevel02 IS NULL ) ) 
GO
/****** Object:  View [dbo].[ImportJSONFile_USERS]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE VIEW [dbo].[ImportJSONFile_USERS]
AS
SELECT        [ExtractID]
			  ,a.[id] 
			  ,a.[name]
			  ,a.[email] 
			  ,a.[email_notification]
			  ,a.[locale] 
			  ,a.[opt_in] 
			  ,a.[active]
			  ,a.[version_state]
			  ,a.[version]

FROM            WRKMATCHREVIEW.dbo.GETAPIRESULTS CROSS APPLY OPENJSON(GETRESULTS, N'$.data') 
WITH (
	[id] nvarchar(50)  '$.id',
	[name] nvarchar(50)  '$.name',
	[email] nvarchar(255)  '$.email',
	[email_notification] nvarchar(50)  '$.email_notification',
	[locale] nvarchar(50)  '$.locale',
	[opt_in] nvarchar(50)  '$.opt_in',
	[active] nvarchar(50)  '$.active',
	[version_state] nvarchar(50) '$.version_state',
	[version] nvarchar(50) '$.version'
) a
WHERE        URLExtension = 'users'
GO
/****** Object:  View [dbo].[webAssociationDetailHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webAssociationDetailHor]
AS
SELECT 
 [boaStatus]
,[AssociationID]
,[AssociationDetailID]
,[MatchPolicyName]
,[DatabaseName]
,[MatchOutputTable]
,[PrimaryKey]
,[GroupNumber]
,[GroupScore]
,[MaxGroupCount]
 FROM AssociationDetail
GO
/****** Object:  View [dbo].[webAssociationHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webAssociationHor]
AS
SELECT
 [boaStatus]
,[AssociationID]
,[AssociationName]
,[AssociationDescription]
,[zCheckWithinGroup]
,CONCAT('SELECT * FROM WRKMATCHREVIEW.dbo.Association'
, CASE WHEN [zCheckWithinGroup] IS NULL THEN '' ELSE CONCAT('_Batch',CONVERT(NVARCHAR(50),[zCheckWithinGroup])) END
,CONCAT('DetailStuffed_', CONVERT(NVARCHAR(50),AssociationID))) AS AssociationTable
,NULL AS Detail
,NULL AS ExecuteAssociation
 FROM Association

GO
/****** Object:  View [dbo].[webAttributeList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webAttributeList]
AS
/* - Trying to import it into SKP 20230425
SELECT 'Attribute01' AS Attribute, 'Attribute01: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute01' UNION ALL
SELECT 'Attribute02' AS Attribute, 'Attribute02: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute02' UNION ALL
SELECT 'Attribute03' AS Attribute, 'Attribute03: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute03' UNION ALL
SELECT 'Attribute04' AS Attribute, 'Attribute04: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute04' UNION ALL
SELECT 'Attribute05' AS Attribute, 'Attribute05: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute05' UNION ALL
SELECT 'Attribute06' AS Attribute, 'Attribute06: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute06' UNION ALL
SELECT 'Attribute07' AS Attribute, 'Attribute07: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute07' UNION ALL
SELECT 'Attribute08' AS Attribute, 'Attribute08: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute08' UNION ALL
SELECT 'Attribute09' AS Attribute, 'Attribute09: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute09' UNION ALL
SELECT 'Attribute10' AS Attribute, 'Attribute10: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute10' UNION ALL
SELECT 'Attribute11' AS Attribute, 'Attribute11: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute11' UNION ALL
SELECT 'Attribute12' AS Attribute, 'Attribute12: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute12' UNION ALL
SELECT 'Attribute13' AS Attribute, 'Attribute13: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute13' UNION ALL
SELECT 'Attribute14' AS Attribute, 'Attribute14: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute14' UNION ALL
SELECT 'Attribute15' AS Attribute, 'Attribute15: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute15' UNION ALL
SELECT 'Attribute16' AS Attribute, 'Attribute16: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute16' UNION ALL
SELECT 'Attribute17' AS Attribute, 'Attribute17: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute17' UNION ALL
SELECT 'Attribute18' AS Attribute, 'Attribute18: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute18' UNION ALL
SELECT 'Attribute19' AS Attribute, 'Attribute19: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute19' UNION ALL
SELECT 'Attribute20' AS Attribute, 'Attribute20: ' + PhraseOut AS Description FROM CranSoft.dbo.CatalogLanguagePhrase WHERE CatalogID = '73E27EDD-85F8-4797-B4B2-8B80DAF684F5' AND LanguageID = 'B16EA10F-7D20-4851-B941-D84252632951' AND Phrase = 'zAttribute20'

*/


SELECT 'Attribute01' AS Attribute, 'Attribute01' AS Description UNION ALL
SELECT 'Attribute02' AS Attribute, 'Attribute02' AS Description UNION ALL
SELECT 'Attribute03' AS Attribute, 'Attribute03' AS Description UNION ALL
SELECT 'Attribute04' AS Attribute, 'Attribute04' AS Description UNION ALL
SELECT 'Attribute05' AS Attribute, 'Attribute05' AS Description UNION ALL
SELECT 'Attribute06' AS Attribute, 'Attribute06' AS Description UNION ALL
SELECT 'Attribute07' AS Attribute, 'Attribute07' AS Description UNION ALL
SELECT 'Attribute08' AS Attribute, 'Attribute08' AS Description UNION ALL
SELECT 'Attribute09' AS Attribute, 'Attribute09' AS Description UNION ALL
SELECT 'Attribute10' AS Attribute, 'Attribute10' AS Description UNION ALL
SELECT 'Attribute11' AS Attribute, 'Attribute11' AS Description UNION ALL
SELECT 'Attribute12' AS Attribute, 'Attribute12' AS Description UNION ALL
SELECT 'Attribute13' AS Attribute, 'Attribute13' AS Description UNION ALL
SELECT 'Attribute14' AS Attribute, 'Attribute14' AS Description UNION ALL
SELECT 'Attribute15' AS Attribute, 'Attribute15' AS Description UNION ALL
SELECT 'Attribute16' AS Attribute, 'Attribute16' AS Description UNION ALL
SELECT 'Attribute17' AS Attribute, 'Attribute17' AS Description UNION ALL
SELECT 'Attribute18' AS Attribute, 'Attribute18' AS Description UNION ALL
SELECT 'Attribute19' AS Attribute, 'Attribute19' AS Description UNION ALL
SELECT 'Attribute20' AS Attribute, 'Attribute20' AS Description


GO
/****** Object:  View [dbo].[webClusterAdminUserIDSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


  CREATE VIEW [dbo].[webClusterAdminUserIDSel]
  AS
  SELECT DISTINCT zCheckWithinGroup, email, email AS UserID, GroupName FROM ztMatchReviewUserGroup
  WHERE GroupName like '%X030_GMR_All%'
  
GO
/****** Object:  View [dbo].[webClusterConfigHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE VIEW [dbo].[webClusterConfigHor]
AS
SELECT ztClusterConfig.[zCheckWithinGroup]
      ,[Market]
      ,[MatchScenario]
      ,ztClusterConfig.[Cluster]
      ,[ClusterDescription]
	  ,[ClusterReviewerGroup]

      ,[Reviewer]
      ,[DoubleChecker]
	  ,[Validator]
	  ,[Validator2]
	  ,[Validator3]
      ,[Approver]
      ,[PowerUser]

	  ,[ReviewerRoleID]
	  ,[DoubleCheckerRoleID]
	  ,[ValidatorRoleID]
	  ,[Validator2RoleID]
	  ,[Validator3RoleID]
	  ,[ApproverRoleID]
	  ,PowerUserRoleID

	  ,Comments
	  ,NULL AS RefreshClusterUserAssignment
	  ,NULL AS RefreshFullProcess
	  ,isnull(MatchGroupCount,0) as MatchGroupCount
  FROM [WRKMATCHREVIEW].[dbo].[ztClusterConfig]

  /* JFu 4 Feb 2026 */
  LEFT JOIN (SELECT zcheckwithingroup, cluster, count(*) as MatchGroupCount FROM ztgmr GROUP BY zcheckwithingroup, cluster) c
	ON c.zCheckWithinGroup = ztClusterConfig.zCheckWithinGroup and c.Cluster = ztClusterConfig.Cluster
GO
/****** Object:  View [dbo].[webClusterGroupList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  CREATE VIEW [dbo].[webClusterGroupList]
  AS
  SELECT DISTINCT GroupName, GroupDescription FROM ztMatchReviewGroup
  WHERE GroupName like '%X030_GMR%'
  and active = 1
GO
/****** Object:  View [dbo].[webDeployment_InsSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webDeployment_InsSel]
AS

  WITH xref AS (
	SELECT DISTINCT DeploymentID, DeploymentName, isnull([Priority],999) as [Priority]
    FROM   ztDeploymentXref 
	WHERE OrganizationalLevel = 'CompanyCode'
  )

  SELECT xref.DeploymentID, 
         string_agg (xref.DeploymentName, ', ') as DeploymentName,
	     min(xref.[Priority]) as [Priority]
  FROM xref
  LEFT JOIN ztDeployment z on z.DeploymentID = xref.DeploymentID
  WHERE z.DeploymentID is NULL
  GROUP BY xref.DeploymentID

GO
/****** Object:  View [dbo].[webDeployment_List]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   view [dbo].[webDeployment_List]
as
	SELECT DeploymentID,
	       DeploymentName,
		   FriendlyDeploymentName,
	       DeploymentID + ' - ' + FriendlyDeploymentName as Deployment
	  FROM ztDeployment
GO
/****** Object:  View [dbo].[webDeployment_LoadCycleList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[webDeployment_LoadCycleList]
AS
SELECT 'DL1' as LoadCycle UNION
SELECT 'DL2' as LoadCycle UNION
SELECT 'DL3' as LoadCycle UNION
SELECT 'DL4' as LoadCycle UNION
SELECT 'PDL' as LoadCycle
GO
/****** Object:  View [dbo].[webDeployment_ReviewTypeList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[webDeployment_ReviewTypeList]
AS
SELECT DISTINCT zReviewType FROM xtGMR_Selection
WHERE XREFPriority is not null
GO
/****** Object:  View [dbo].[webDeployment_TargetSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[webDeployment_TargetSystemHor]
AS
SELECT [DeploymentID]
      ,[LoadCycle]
      ,[zReviewType]
      ,[TargetSystemID]
      ,[Comments]
  FROM [WRKMATCHREVIEW].[dbo].[ztDeployment_TargetSystem]
GO
/****** Object:  View [dbo].[webDeployment_TargetSystemList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   VIEW [dbo].[webDeployment_TargetSystemList]
AS
SELECt DISTINCT '' TargetSystemID 
--FROM xtGMR_XREF_CrossReferenceMapping
UNION
SELECT '<TDB>'




/*
CREATE OR ALTER VIEW [dbo].[xtGMR_XREF_CrossReferenceMapping_010]
AS

/* Determine source to target vendor mapping*/
SELECT CONCAT(SourceSystemID, '_SUPP_', right(Legacy_Vendor_Number,10)) as zID, 
	   TargetSystemID,
	   TargetSystemID + '_BP_' + Target_Vendor_Number as zIDNew
FROM ztGlobalBPVendorCrossReferenceMapping
WHERE isnull([SourceSystemID],'') <> ''
AND [SourceSystemID] <> 'Construct'		-- ignore intercompany (full construct)
AND isnull([Legacy Account Group],'') <> '' -- ignore contact persons

UNION

/* Determine source to target customer mapping*/
SELECT CONCAT(SourceSystemID, '_CUST_', right(Legacy_Customer_Number,10)) as zID, 
	   TargetSystemID,
       TargetSystemID + '_BP_' + Target_Customer_Number as zIDNew
FROM ztGlobalBPCustomerCrossReferenceMapping
WHERE isnull([SourceSystemID],'') <> ''
AND [SourceSystemID] <> 'Construct'		-- ignore intercompany (full construct)
AND isnull([Legacy Account Group],'') <> ''

*/

/*
CREATE OR ALTER VIEW [dbo].[xtGMR_XREF_CrossReferenceMapping]
AS

/* Determine source to target vendor mapping*/
SELECT * FROM xtGMR_XREF_CrossReferenceMapping_010

UNION

/* Determine mapping of equivalent BPs in the Master System, i.e. MDP100, and other target systems used in Data Loads */
SELECT M.zIDNew as [zID], 
	   S.TargetSystemID,
	   S.zIDNew as [zIDNew]
FROM xtGMR_XREF_CrossReferenceMapping_010 M
INNER JOIN xtGMR_XREF_CrossReferenceMapping_010 S ON S.zID = M.zID
WHERE M.TargetSystemID in (SELECT DISTINCT zMasterSystem from WRKMATCHREVIEW.dbo.xtGMR_Selection)


*/


GO
/****** Object:  View [dbo].[webDeployment_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   VIEW [dbo].[webDeployment_UpdSel]
AS

  WITH xref AS (
    -- DeploymentXREF collected from DPaaS External Lookups
	SELECT DISTINCT DeploymentID, DeploymentName, isnull([Priority],999) as [Priority]
    FROM   ztDeploymentXref 
	WHERE OrganizationalLevel = 'CompanyCode'
  )

  SELECT z.DeploymentID
        ,z.DeploymentName
        ,string_agg (xref.DeploymentName, ', ') as DeploymentNameNew
		,z.FriendlyDeploymentName
        ,CASE 
		      WHEN isnull(z.FriendlyDeploymentName,'') = '' THEN string_agg (xref.DeploymentName, ', ') 
		      ELSE z.FriendlyDeploymentName 
		 END as FriendlyDeploymentNameNew
		,z.[Priority]
		,CASE 
		     WHEN z.DeploymentStatus = 0 THEN min(xref.[Priority]) -- update priority if Not Started
			 ELSE z.Priority	
		 END as [PriorityNew]
  FROM  ztDeployment z 
  INNER JOIN xref on xref.DeploymentID = z.DeploymentID
  WHERE xref.DeploymentName <> 'No Name Assigned'
  GROUP BY z.DeploymentID, z.DeploymentName, z.FriendlyDeploymentName, z.DeploymentStatus, z.Priority
GO
/****** Object:  View [dbo].[webDeploymentDcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[webDeploymentDcv]
AS
  SELECT z.DeploymentUNID,
		 CASE WHEN x.DeploymentID is NULL THEN 1 ELSE 0 END as DeploymentID,
		 CASE WHEN x.DeploymentID is NULL THEN 1 ELSE 0 END as DeploymentName
  FROM  ztDeployment z 
  -- DeploymentXREF collected from DPaaS External Lookups
  LEFT JOIN (SELECT DISTINCT DeploymentID FROM ztDeploymentXref) x on z.DeploymentID = x.DeploymentID

GO
/****** Object:  View [dbo].[webDeploymentHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE   view [dbo].[webDeploymentHor]
AS
SELECT [DeploymentUNID]
      ,[Priority]
      ,[DeploymentID]
      ,[DeploymentName]
      ,[FriendlyDeploymentName]
      ,[DeploymentStatus]
	  ,[WaveName]
	  ,[Cutover]
	  ,[Comments]
	  ,NULL as TargetSystems
  FROM [WRKMATCHREVIEW].[dbo].[ztDeployment]
GO
/****** Object:  View [dbo].[webDeploymentStatus_List]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webDeploymentStatus_List]
AS
SELECT 0 as [Status], 'Not Started' as [Display]
UNION
SELECT 1 as [Status], 'Active' as [Display]
UNION
SELECT 2 as [Status], 'Complete' as [Display]
UNION
SELECT 3 as [Status], 'Inactive' as [Display]
GO
/****** Object:  View [dbo].[webGMR_Appendix_BankDetailsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Appendix_BankDetailsHor]
AS
  SELECT dbo.ztGMR_Appendix_BankDetails.zCheckWithinGroup,
         dbo.ztGMR.zSystem,
         dbo.ztGMR_Appendix_BankDetails.zSource,
         dbo.ztGMR.zType,
         dbo.ztGMR.zNumber,
         dbo.ztGMR_Appendix_BankDetails.Number,
         dbo.ztGMR.zAttribute01,
         dbo.ztGMR.BoaStatus,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKS,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKL,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKN,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_IBAN,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BKONT,
         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.zID
  FROM   dbo.ztGMR
         INNER JOIN dbo.ztGMR_Appendix_BankDetails
                 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_BankDetails.zSource
                    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_BankDetails.Number
                    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_BankDetails.zCheckWithinGroup 
UNION
  SELECT dbo.ztGMR_Appendix_BankDetails.zCheckWithinGroup,
         dbo.ztGMR_SingleRecords.zSystem,
         dbo.ztGMR_Appendix_BankDetails.zSource,
         dbo.ztGMR_SingleRecords.zType,
         dbo.ztGMR_SingleRecords.zNumber,
         dbo.ztGMR_Appendix_BankDetails.Number,
         dbo.ztGMR_SingleRecords.zAttribute01,
         dbo.ztGMR_SingleRecords.BoaStatus,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKS,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKL,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BANKN,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_IBAN,
         dbo.ztGMR_Appendix_BankDetails.KNBK_LFBK_TIBAN_BKONT,
         dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.zID
  FROM   dbo.ztGMR_SingleRecords
         INNER JOIN dbo.ztGMR_Appendix_BankDetails
                 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_BankDetails.zSource
                    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_BankDetails.Number
                    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_BankDetails.zCheckWithinGroup 
GO
/****** Object:  View [dbo].[webGMR_Appendix_BOMComponentHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_BOMComponentHor]
AS
SELECT
	 ztGMR.zSource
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
FROM ztGMR
INNER JOIN ztGMR_Appendix_BOMComponent
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_BOMComponent.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_BOMComponent.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_BOMComponent.zCheckWithinGroup 
UNION
SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,STKO_STLTY
	,STKO_STLNR
	,STKO_STLAL
	,STKO_STKOZ
	,STPO_STLNK
	,STPO_STPOZ
	,STPO_IDNRK
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_BOMComponent
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_BOMComponent.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_BOMComponent.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_BOMComponent.zCheckWithinGroup 

GO
/****** Object:  View [dbo].[webGMR_Appendix_CompanyCodeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Appendix_CompanyCodeHor]
AS
  SELECT dbo.ztGMR_Appendix_CompanyCode.zCheckWithinGroup,
         dbo.ztGMR.zSystem,
         dbo.ztGMR_Appendix_CompanyCode.zSource,
         dbo.ztGMR.zType,
         dbo.ztGMR.zNumber,
         dbo.ztGMR_Appendix_CompanyCode.Number,
         dbo.ztGMR.zAttribute01,
         dbo.ztGMR.BoaStatus,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_BUKRS,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ZUAWA,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_AKONT,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ALTKN,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ZTERM,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_BEGRU,
         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.zID
  FROM   dbo.ztGMR
         INNER JOIN dbo.ztGMR_Appendix_CompanyCode
                 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_CompanyCode.zSource
                    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_CompanyCode.Number
                    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_CompanyCode.zCheckWithinGroup 
UNION

  SELECT dbo.ztGMR_Appendix_CompanyCode.zCheckWithinGroup,
         dbo.ztGMR_SingleRecords.zSystem,
         dbo.ztGMR_Appendix_CompanyCode.zSource,
         dbo.ztGMR_SingleRecords.zType,
         dbo.ztGMR_SingleRecords.zNumber,
         dbo.ztGMR_Appendix_CompanyCode.Number,
         dbo.ztGMR_SingleRecords.zAttribute01,
         dbo.ztGMR_SingleRecords.BoaStatus,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_BUKRS,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ZUAWA,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_AKONT,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ALTKN,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_ZTERM,
         ztGMR_Appendix_CompanyCode.KNB1_LFB1_BEGRU,
         dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.zID
  FROM   dbo.ztGMR_SingleRecords
         INNER JOIN dbo.ztGMR_Appendix_CompanyCode
                 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_CompanyCode.zSource
                    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_CompanyCode.Number
                    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_CompanyCode.zCheckWithinGroup 

GO
/****** Object:  View [dbo].[webGMR_Appendix_ContractHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_ContractHor]
AS
SELECT
	 ztGMR.zSource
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
FROM ztGMR
INNER JOIN ztGMR_Appendix_PurchasingDocument
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_PurchasingDocument.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_PurchasingDocument.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingDocument.zCheckWithinGroup 
WHERE EKKO_BSTYP = 'K'
UNION
SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,EKKO_EBELN
	,EKKO_BUKRS
	,EKKO_BSTYP
	,EKPO_WERKS
	,EKPO_EBELP
	,EKPO_MATNR
	,EKPO_MENGE
	,EKPO_MEINS
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_PurchasingDocument
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_PurchasingDocument.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_PurchasingDocument.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingDocument.zCheckWithinGroup 
WHERE EKKO_BSTYP = 'K'

GO
/****** Object:  View [dbo].[webGMR_Appendix_DescriptionsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_DescriptionsHor]
AS
SELECT   
 dbo.ztGMR_Appendix_Description.zCheckWithinGroup
 ,dbo.ztGMR_Appendix_Description.zSource
,dbo.ztGMR.zSystem
,dbo.ztGMR.zNumber
,dbo.ztGMR_Appendix_Description.Number
,zMaster
,zSubordinate
,zDuplicate
,dbo.ztGMR_Appendix_Description.MAKT_SPRAS
,dbo.ztGMR_Appendix_Description.MAKT_MAKTX
,dbo.ztGMR.boaStatus
,dbo.ztGMR.ASSOCIATION_GROUP_NUMBER
,dbo.ztGMR.zASSOCIATION_GROUP_NUMBER
,dbo.ztGMR.zID 
FROM  dbo.ztGMR_Appendix_Description INNER JOIN
dbo.ztGMR ON 
dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_Description.zCheckWithinGroup 
AND dbo.ztGMR.zSource = dbo.ztGMR_Appendix_Description.zSource 
AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_Description.Number
UNION

SELECT   
 dbo.ztGMR_Appendix_Description.zCheckWithinGroup
 ,dbo.ztGMR_Appendix_Description.zSource
,dbo.ztGMR_SingleRecords.zSystem
,dbo.ztGMR_SingleRecords.zNumber
,dbo.ztGMR_Appendix_Description.Number
,zMaster
,zSubordinate
,zDuplicate
,dbo.ztGMR_Appendix_Description.MAKT_SPRAS
,dbo.ztGMR_Appendix_Description.MAKT_MAKTX
,dbo.ztGMR_SingleRecords.boaStatus
,dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER
,dbo.ztGMR_SingleRecords.zASSOCIATION_GROUP_NUMBER
,dbo.ztGMR_SingleRecords.zID 
FROM  dbo.ztGMR_Appendix_Description INNER JOIN
dbo.ztGMR_SingleRecords ON 
dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_Description.zCheckWithinGroup 
AND dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_Description.zSource 
AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_Description.Number


GO
/****** Object:  View [dbo].[webGMR_Appendix_EANHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[webGMR_Appendix_EANHor]
AS
SELECT    
 dbo.ztGMR_Appendix_EAN.zCheckWithinGroup
,dbo.ztGMR_Appendix_EAN.zSource
,dbo.ztGMR.zSystem
,dbo.ztGMR.zNumber
,dbo.ztGMR_Appendix_EAN.Number
,zMaster
,zSubordinate
,zDuplicate, WRKMATCHREVIEW.dbo.boagetword(zSubordinateTo,3)+' ('+WRKMATCHREVIEW.dbo.boagetword(zSubordinateTo,1)+')' AS zSubordinateTo
,WRKMATCHREVIEW.dbo.boagetword(zDuplicateTo,3)+' ('+WRKMATCHREVIEW.dbo.boagetword(zDuplicateTo,1)+')' AS zDuplicateTo
,MEAN_MEINH
,MEAN_EAN11
,MEAN_EANTP
,MEAN_HPEAN
,MEAN_LFNUM
,dbo.ztGMR.boaStatus
,dbo.ztGMR.ASSOCIATION_GROUP_NUMBER
,dbo.ztGMR.zASSOCIATION_GROUP_NUMBER
,dbo.ztGMR.zID
FROM   dbo.ztGMR INNER JOIN
             dbo.ztGMR_Appendix_EAN ON dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_EAN.zCheckWithinGroup 
			 AND dbo.ztGMR.zSource = dbo.ztGMR_Appendix_EAN.ZSOURCE 
			 AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_EAN.Number
UNION
SELECT    
 dbo.ztGMR_Appendix_EAN.zCheckWithinGroup
,dbo.ztGMR_Appendix_EAN.zSource
,dbo.ztGMR_SingleRecords.zSystem
,dbo.ztGMR_SingleRecords.zNumber
,dbo.ztGMR_Appendix_EAN.Number
,zMaster
,zSubordinate
,zDuplicate, WRKMATCHREVIEW.dbo.boagetword(zSubordinateTo,3)+' ('+WRKMATCHREVIEW.dbo.boagetword(zSubordinateTo,1)+')' AS zSubordinateTo
,WRKMATCHREVIEW.dbo.boagetword(zDuplicateTo,3)+' ('+WRKMATCHREVIEW.dbo.boagetword(zDuplicateTo,1)+')' AS zDuplicateTo
,MEAN_MEINH
,MEAN_EAN11
,MEAN_EANTP
,MEAN_HPEAN
,MEAN_LFNUM
,dbo.ztGMR_SingleRecords.boaStatus
,dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER
,dbo.ztGMR_SingleRecords.zASSOCIATION_GROUP_NUMBER
,dbo.ztGMR_SingleRecords.zID
FROM   dbo.ztGMR_SingleRecords INNER JOIN
             dbo.ztGMR_Appendix_EAN ON dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_EAN.zCheckWithinGroup 
			 AND dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_EAN.ZSOURCE 
			 AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_EAN.Number

GO
/****** Object:  View [dbo].[webGMR_Appendix_MaterialToBOMLinkHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Appendix_MaterialToBOMLinkHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,MAST_WERKS
	,MAST_STLAN
	,MAST_STLNR
	,MAST_STLAL
FROM ztGMR
INNER JOIN ztGMR_Appendix_MaterialToBOMLink
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_MaterialToBOMLink.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_MaterialToBOMLink.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_MaterialToBOMLink.zCheckWithinGroup 
UNION
SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,MAST_WERKS
	,MAST_STLAN
	,MAST_STLNR
	,MAST_STLAL
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_MaterialToBOMLink
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_MaterialToBOMLink.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_MaterialToBOMLink.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_MaterialToBOMLink.zCheckWithinGroup 

GO
/****** Object:  View [dbo].[webGMR_Appendix_PIRHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_PIRHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,EINA_INFNR
	,EINA_MATKL
	,EINE_EKORG
	,EINE_ESOKZ
	,EINE_WERKS
	,EINA_LIFNR
FROM ztGMR
INNER JOIN ztGMR_Appendix_PIR
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_PIR.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_PIR.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_PIR.zCheckWithinGroup 
UNION
SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,EINA_INFNR
	,EINA_MATKL
	,EINE_EKORG
	,EINE_ESOKZ
	,EINE_WERKS
	,EINA_LIFNR
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_PIR
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_PIR.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_PIR.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_PIR.zCheckWithinGroup 
GO
/****** Object:  View [dbo].[webGMR_Appendix_PlantsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_PlantsHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,MARC_WERKS
	,MARC_EKGRP
FROM ztGMR
INNER JOIN ztGMR_Appendix_Plants
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_Plants.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_Plants.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_Plants.zCheckWithinGroup 
UNION

SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,MARC_WERKS
	,MARC_EKGRP
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_Plants
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_Plants.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_Plants.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_Plants.zCheckWithinGroup 

GO
/****** Object:  View [dbo].[webGMR_Appendix_POTextHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_POTextHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,zCategory
	,MAKT_SPRAS
	,MAKT_MAKTX
	,POText
FROM ztGMR
INNER JOIN ztGMR_Appendix_POText
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_POText.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_POText.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_POText.zCheckWithinGroup
UNION
SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,zCategory
	,MAKT_SPRAS
	,MAKT_MAKTX
	,POText
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_POText
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_POText.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_POText.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_POText.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_Appendix_PurchaseOrderHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_PurchaseOrderHor]
AS
SELECT
	 ztGMR.zSource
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
FROM ztGMR
INNER JOIN ztGMR_Appendix_PurchasingDocument
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_PurchasingDocument.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_PurchasingDocument.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingDocument.zCheckWithinGroup 
WHERE EKKO_BSTYP = 'F'
UNION

SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,EKKO_EBELN
	,EKKO_BUKRS
	,EKKO_BSTYP
	,EKPO_WERKS
	,EKPO_EBELP
	,EKPO_MATNR
	,EKPO_MENGE
	,EKPO_MEINS
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_PurchasingDocument
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_PurchasingDocument.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_PurchasingDocument.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingDocument.zCheckWithinGroup 
WHERE EKKO_BSTYP = 'F'

GO
/****** Object:  View [dbo].[webGMR_Appendix_PurchasingSourceListHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_PurchasingSourceListHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,EORD_WERKS
	,EORD_ZEORD
	,EORD_LIFNR
	,EORD_FLIFN
	,EORD_EKORG
	,EORD_VRTYP
FROM ztGMR
INNER JOIN ztGMR_Appendix_PurchasingSourceList
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_PurchasingSourceList.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_PurchasingSourceList.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingSourceList.zCheckWithinGroup 
UNION

SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,EORD_WERKS
	,EORD_ZEORD
	,EORD_LIFNR
	,EORD_FLIFN
	,EORD_EKORG
	,EORD_VRTYP
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_PurchasingSourceList
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_PurchasingSourceList.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_PurchasingSourceList.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchasingSourceList.zCheckWithinGroup 

GO
/****** Object:  View [dbo].[webGMR_Appendix_PurchNSalesOrgHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Appendix_PurchNSalesOrgHor]
AS
  SELECT dbo.ztGMR_Appendix_PurchNSalesOrg.zCheckWithinGroup,
         dbo.ztGMR.zSystem,
         dbo.ztGMR_Appendix_PurchNSalesOrg.zSource,
         dbo.ztGMR.zType,
         dbo.ztGMR.zNumber,
         dbo.ztGMR_Appendix_PurchNSalesOrg.Number,
         dbo.ztGMR.zAttribute01,
         dbo.ztGMR.BoaStatus,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VKORG_EKORG,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VTWEG,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_SPART,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_KDGRP_EKGRP,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VWERK,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_KTGRD,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_WAERS,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_ZTERM,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_INCO1,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_INCO2,
         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.zID
  FROM   dbo.ztGMR
         INNER JOIN dbo.ztGMR_Appendix_PurchNSalesOrg
                 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_PurchNSalesOrg.zSource
                    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_PurchNSalesOrg.Number
                    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchNSalesOrg.zCheckWithinGroup 
UNION
  SELECT dbo.ztGMR_Appendix_PurchNSalesOrg.zCheckWithinGroup,
         dbo.ztGMR_SingleRecords.zSystem,
         dbo.ztGMR_Appendix_PurchNSalesOrg.zSource,
         dbo.ztGMR_SingleRecords.zType,
         dbo.ztGMR_SingleRecords.zNumber,
         dbo.ztGMR_Appendix_PurchNSalesOrg.Number,
         dbo.ztGMR_SingleRecords.zAttribute01,
         dbo.ztGMR_SingleRecords.BoaStatus,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VKORG_EKORG,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VTWEG,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_SPART,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_KDGRP_EKGRP,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_VWERK,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_KTGRD,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_WAERS,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_ZTERM,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_INCO1,
         dbo.ztGMR_Appendix_PurchNSalesOrg.KNVV_LFM1_INCO2,
         dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.zID
  FROM   dbo.ztGMR_SingleRecords
         INNER JOIN dbo.ztGMR_Appendix_PurchNSalesOrg
                 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_PurchNSalesOrg.zSource
                    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_PurchNSalesOrg.Number
                    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_PurchNSalesOrg.zCheckWithinGroup 
GO
/****** Object:  View [dbo].[webGMR_Appendix_SalesOrderHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_SalesOrderHor]
AS
SELECT
	 ztGMR.zSource
	,ztGMR.zCheckWithinGroup
	,ztGMR.Number
	,ztGMR.zNumber
	,VBAK_VBELN
	,VBAP_POSNR
	,VBAP_MATNR
	,VBAP_WERKS
	,VBAP_ZMENG
	,VBAP_ZIEME
FROM ztGMR
INNER JOIN ztGMR_Appendix_SalesOrder
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_SalesOrder.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_SalesOrder.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_SalesOrder.zCheckWithinGroup
UNION

SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,VBAK_VBELN
	,VBAP_POSNR
	,VBAP_MATNR
	,VBAP_WERKS
	,VBAP_ZMENG
	,VBAP_ZIEME
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_SalesOrder
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_SalesOrder.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_SalesOrder.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_SalesOrder.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_Appendix_TaxNumbersHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Appendix_TaxNumbersHor]
AS
  SELECT dbo.ztGMR_Appendix_TaxNumbers.zCheckWithinGroup,
         dbo.ztGMR.zSystem,
         dbo.ztGMR_Appendix_TaxNumbers.zSource,
         dbo.ztGMR.zType,
         dbo.ztGMR.zNumber,
         dbo.ztGMR_Appendix_TaxNumbers.Number,
         dbo.ztGMR.zAttribute01,
         dbo.ztGMR.BoaStatus,
         ztGMR_Appendix_TaxNumbers.STCEG,
         ztGMR_Appendix_TaxNumbers.STCD1,
         ztGMR_Appendix_TaxNumbers.STCD2,
         ztGMR_Appendix_TaxNumbers.STCD3,
         ztGMR_Appendix_TaxNumbers.STCD4,
         ztGMR_Appendix_TaxNumbers.STCD5,
		 --ztGMR_Appendix_TaxNumbers.LAND1,
		 --ztGMR_Appendix_TaxNumbers.KNAS_LFAS_STCEG,
         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR.zID
  FROM   dbo.ztGMR
         INNER JOIN dbo.ztGMR_Appendix_TaxNumbers
                 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_TaxNumbers.zSource
                    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_TaxNumbers.Number
                    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_TaxNumbers.zCheckWithinGroup 
UNION

  SELECT dbo.ztGMR_Appendix_TaxNumbers.zCheckWithinGroup,
         dbo.ztGMR_SingleRecords.zSystem,
         dbo.ztGMR_Appendix_TaxNumbers.zSource,
         dbo.ztGMR_SingleRecords.zType,
         dbo.ztGMR_SingleRecords.zNumber,
         dbo.ztGMR_Appendix_TaxNumbers.Number,
         dbo.ztGMR_SingleRecords.zAttribute01,
         dbo.ztGMR_SingleRecords.BoaStatus,
         ztGMR_Appendix_TaxNumbers.STCEG,
         ztGMR_Appendix_TaxNumbers.STCD1,
         ztGMR_Appendix_TaxNumbers.STCD2,
         ztGMR_Appendix_TaxNumbers.STCD3,
         ztGMR_Appendix_TaxNumbers.STCD4,
         ztGMR_Appendix_TaxNumbers.STCD5,
		 --ztGMR_Appendix_TaxNumbers.LAND1,
		 --ztGMR_Appendix_TaxNumbers.KNAS_LFAS_STCEG,
         dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.ZASSOCIATION_GROUP_NUMBER,
         dbo.ztGMR_SingleRecords.zID
  FROM   dbo.ztGMR_SingleRecords
         INNER JOIN dbo.ztGMR_Appendix_TaxNumbers
                 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_TaxNumbers.zSource
                    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_TaxNumbers.Number
                    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_TaxNumbers.zCheckWithinGroup 
GO
/****** Object:  View [dbo].[webGMR_Appendix_UoMHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Appendix_UoMHor]
AS
SELECT   
dbo.ztGMR_Appendix_UoM.zCheckWithinGroup
, dbo.ztGMR_Appendix_UoM.zSource
, dbo.ztGMR.zSystem
, dbo.ztGMR.zNumber
, dbo.ztGMR_Appendix_UoM.Number
, zMaster
, zSubordinate
, zDuplicate
, MEAN_MEINH
, dbo.ztGMR.boaStatus
, dbo.ztGMR.ASSOCIATION_GROUP_NUMBER
, dbo.ztGMR.zASSOCIATION_GROUP_NUMBER
, dbo.ztGMR.zID
FROM   dbo.ztGMR INNER JOIN
             dbo.ztGMR_Appendix_UoM ON 
			 dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_UoM.zCheckWithinGroup 
			 AND dbo.ztGMR.zSource = dbo.ztGMR_Appendix_UoM.zSource 
			 AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_UoM.Number
UNION

SELECT   
dbo.ztGMR_Appendix_UoM.zCheckWithinGroup
, dbo.ztGMR_Appendix_UoM.zSource
, dbo.ztGMR_SingleRecords.zSystem
, dbo.ztGMR_SingleRecords.zNumber
, dbo.ztGMR_Appendix_UoM.Number
, zMaster
, zSubordinate
, zDuplicate
, MEAN_MEINH
, dbo.ztGMR_SingleRecords.boaStatus
, dbo.ztGMR_SingleRecords.ASSOCIATION_GROUP_NUMBER
, dbo.ztGMR_SingleRecords.zASSOCIATION_GROUP_NUMBER
, dbo.ztGMR_SingleRecords.zID
FROM   dbo.ztGMR_SingleRecords INNER JOIN
             dbo.ztGMR_Appendix_UoM ON 
			 dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_UoM.zCheckWithinGroup 
			 AND dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_UoM.zSource 
			 AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_UoM.Number

GO
/****** Object:  View [dbo].[webGMR_Appendix_ValuationHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Appendix_ValuationHor]
AS
SELECT
	 ztGMR.zSource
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
FROM ztGMR
INNER JOIN ztGMR_Appendix_Valuation
 ON dbo.ztGMR.zSource = dbo.ztGMR_Appendix_Valuation.zSource
    AND dbo.ztGMR.Number = dbo.ztGMR_Appendix_Valuation.Number
    AND dbo.ztGMR.zCheckWithinGroup = dbo.ztGMR_Appendix_Valuation.zCheckWithinGroup 
UNION

SELECT
	 ztGMR_SingleRecords.zSource
	,ztGMR_SingleRecords.zCheckWithinGroup
	,ztGMR_SingleRecords.Number
	,ztGMR_SingleRecords.zNumber
	,MBEW_BWKEY
	,MBEW_BWTAR
	,MBEW_LBKUM
	,MBEW_SALK3
	,MBEW_VPRSV
	,MBEW_VERPR
	,MBEW_PEINH
	,MBEW_BKLAS
FROM ztGMR_SingleRecords
INNER JOIN ztGMR_Appendix_Valuation
 ON dbo.ztGMR_SingleRecords.zSource = dbo.ztGMR_Appendix_Valuation.zSource
    AND dbo.ztGMR_SingleRecords.Number = dbo.ztGMR_Appendix_Valuation.Number
    AND dbo.ztGMR_SingleRecords.zCheckWithinGroup = dbo.ztGMR_Appendix_Valuation.zCheckWithinGroup 


GO
/****** Object:  View [dbo].[webGMR_AssignedTo_FillInNameDateUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_AssignedTo_FillInNameDateUpdSel]
AS
SELECT zSource, zCheckWithinGroup, zAssignedTo, zAssignedToOn, GETDATE() AS zAssignedToOnNew, ZASSOCIATION_GROUP_NUMBER
FROM dbo.ztGMR
GO
/****** Object:  View [dbo].[webGMR_BackupTablesArchiveHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_BackupTablesArchiveHor]
AS
  SELECT boaStatus,
         LoadCycle,
         Deployment,
		 FileDescription,
         AddedOn,
         TableName,
         CONCAT('SELECT * FROM ', TableName)                   AS SelectStatement,
         WhereClause,
         CONCAT('SELECT * FROM ', TableName, ' ', WhereClause) AS SelectStatementWithWhereClause,
         Comments
         --,AddedBy
         --,AddedVia
         --,ChangedBy
         --,ChangedOn
         --,ChangedVia
         ,
		 NULL AS UndoArchive
  FROM   ztGMR_BackupTables 
  WHERE zArchive = 1
GO
/****** Object:  View [dbo].[webGMR_BackupTablesHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_BackupTablesHor]
AS
  SELECT boaStatus,
         LoadCycle,
         Deployment,
		 FileDescription,
         AddedOn,
         TableName,
         CONCAT('SELECT * FROM ', TableName)                   AS SelectStatement,
         WhereClause,
         CONCAT('SELECT * FROM ', TableName, ' ', WhereClause) AS SelectStatementWithWhereClause,
         Comments
         --,AddedBy
         --,AddedVia
         --,ChangedBy
         --,ChangedOn
         --,ChangedVia
         ,
         NULL                                                  AS RefreshBackupOfTables,
         NULL                                                  AS TakeSnapshotOfBackups,
		 NULL AS Archive
  FROM   ztGMR_BackupTables 
  WHERE zArchive = 0
GO
/****** Object:  View [dbo].[webGMR_BackupTablesList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_BackupTablesList]
AS
SELECT TABLE_NAME AS TableName
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%xtGMR_XREF%bak_%'
OR TABLE_NAME LIKE '%ztGMR_Appendix_%_bak_%'
GO
/****** Object:  View [dbo].[webGMR_ChangedAttributesHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_ChangedAttributesHor]
AS
  SELECT dbo.ztGMR.zCheckWithinGroup,
         dbo.ztGMR.zSystem,
         dbo.ztGMR.zSource,
         dbo.ztGMR.zType,

         dbo.ztGMR.zNumber,
         dbo.ztGMR.Number,

         CASE WHEN dbo.ztGMR.Attribute01 <> dbo.ztGMR.zAttribute01 THEN '<strike>' + dbo.ztGMR.Attribute01 + '</strike>' ELSE dbo.ztGMR.Attribute01 END AS Attribute01,
         CASE WHEN dbo.ztGMR.Attribute02 <> dbo.ztGMR.zAttribute02 THEN '<strike>' + dbo.ztGMR.Attribute02 + '</strike>' ELSE dbo.ztGMR.Attribute02 END AS Attribute02,
         CASE WHEN dbo.ztGMR.Attribute03 <> dbo.ztGMR.zAttribute03 THEN '<strike>' + dbo.ztGMR.Attribute03 + '</strike>' ELSE dbo.ztGMR.Attribute03 END AS Attribute03,
         CASE WHEN dbo.ztGMR.Attribute04 <> dbo.ztGMR.zAttribute04 THEN '<strike>' + dbo.ztGMR.Attribute04 + '</strike>' ELSE dbo.ztGMR.Attribute04 END AS Attribute04,
         CASE WHEN dbo.ztGMR.Attribute05 <> dbo.ztGMR.zAttribute05 THEN '<strike>' + dbo.ztGMR.Attribute05 + '</strike>' ELSE dbo.ztGMR.Attribute05 END AS Attribute05,
         CASE WHEN dbo.ztGMR.Attribute06 <> dbo.ztGMR.zAttribute06 THEN '<strike>' + dbo.ztGMR.Attribute06 + '</strike>' ELSE dbo.ztGMR.Attribute06 END AS Attribute06,
         CASE WHEN dbo.ztGMR.Attribute07 <> dbo.ztGMR.zAttribute07 THEN '<strike>' + dbo.ztGMR.Attribute07 + '</strike>' ELSE dbo.ztGMR.Attribute07 END AS Attribute07,
         CASE WHEN dbo.ztGMR.Attribute08 <> dbo.ztGMR.zAttribute08 THEN '<strike>' + dbo.ztGMR.Attribute08 + '</strike>' ELSE dbo.ztGMR.Attribute08 END AS Attribute08,
         CASE WHEN dbo.ztGMR.Attribute09 <> dbo.ztGMR.zAttribute09 THEN '<strike>' + dbo.ztGMR.Attribute09 + '</strike>' ELSE dbo.ztGMR.Attribute09 END AS Attribute09,
         CASE WHEN dbo.ztGMR.Attribute10 <> dbo.ztGMR.zAttribute10 THEN '<strike>' + dbo.ztGMR.Attribute10 + '</strike>' ELSE dbo.ztGMR.Attribute10 END AS Attribute10,
         CASE WHEN dbo.ztGMR.Attribute11 <> dbo.ztGMR.zAttribute11 THEN '<strike>' + dbo.ztGMR.Attribute11 + '</strike>' ELSE dbo.ztGMR.Attribute11 END AS Attribute11,
         CASE WHEN dbo.ztGMR.Attribute12 <> dbo.ztGMR.zAttribute12 THEN '<strike>' + dbo.ztGMR.Attribute12 + '</strike>' ELSE dbo.ztGMR.Attribute12 END AS Attribute12,
         CASE WHEN dbo.ztGMR.Attribute13 <> dbo.ztGMR.zAttribute13 THEN '<strike>' + dbo.ztGMR.Attribute13 + '</strike>' ELSE dbo.ztGMR.Attribute13 END AS Attribute13,
         CASE WHEN dbo.ztGMR.Attribute14 <> dbo.ztGMR.zAttribute14 THEN '<strike>' + dbo.ztGMR.Attribute14 + '</strike>' ELSE dbo.ztGMR.Attribute14 END AS Attribute14,
         CASE WHEN dbo.ztGMR.Attribute15 <> dbo.ztGMR.zAttribute15 THEN '<strike>' + dbo.ztGMR.Attribute15 + '</strike>' ELSE dbo.ztGMR.Attribute15 END AS Attribute15,
         CASE WHEN dbo.ztGMR.Attribute16 <> dbo.ztGMR.zAttribute16 THEN '<strike>' + dbo.ztGMR.Attribute16 + '</strike>' ELSE dbo.ztGMR.Attribute16 END AS Attribute16,
         CASE WHEN dbo.ztGMR.Attribute17 <> dbo.ztGMR.zAttribute17 THEN '<strike>' + dbo.ztGMR.Attribute17 + '</strike>' ELSE dbo.ztGMR.Attribute17 END AS Attribute17,
         CASE WHEN dbo.ztGMR.Attribute18 <> dbo.ztGMR.zAttribute18 THEN '<strike>' + dbo.ztGMR.Attribute18 + '</strike>' ELSE dbo.ztGMR.Attribute18 END AS Attribute18,
         CASE WHEN dbo.ztGMR.Attribute19 <> dbo.ztGMR.zAttribute19 THEN '<strike>' + dbo.ztGMR.Attribute19 + '</strike>' ELSE dbo.ztGMR.Attribute19 END AS Attribute19,
         CASE WHEN dbo.ztGMR.Attribute20 <> dbo.ztGMR.zAttribute20 THEN '<strike>' + dbo.ztGMR.Attribute20 + '</strike>' ELSE dbo.ztGMR.Attribute20 END AS Attribute20,
		 CASE WHEN dbo.ztGMR.Attribute21 <> dbo.ztGMR.zAttribute21 THEN '<strike>' + dbo.ztGMR.Attribute21 + '</strike>' ELSE dbo.ztGMR.Attribute21 END AS Attribute21,
         CASE WHEN dbo.ztGMR.Attribute22 <> dbo.ztGMR.zAttribute22 THEN '<strike>' + dbo.ztGMR.Attribute22 + '</strike>' ELSE dbo.ztGMR.Attribute22 END AS Attribute22,
         CASE WHEN dbo.ztGMR.Attribute23 <> dbo.ztGMR.zAttribute23 THEN '<strike>' + dbo.ztGMR.Attribute23 + '</strike>' ELSE dbo.ztGMR.Attribute23 END AS Attribute23,
         CASE WHEN dbo.ztGMR.Attribute24 <> dbo.ztGMR.zAttribute24 THEN '<strike>' + dbo.ztGMR.Attribute24 + '</strike>' ELSE dbo.ztGMR.Attribute24 END AS Attribute24,
         CASE WHEN dbo.ztGMR.Attribute25 <> dbo.ztGMR.zAttribute25 THEN '<strike>' + dbo.ztGMR.Attribute25 + '</strike>' ELSE dbo.ztGMR.Attribute25 END AS Attribute25,
         CASE WHEN dbo.ztGMR.Attribute26 <> dbo.ztGMR.zAttribute26 THEN '<strike>' + dbo.ztGMR.Attribute26 + '</strike>' ELSE dbo.ztGMR.Attribute26 END AS Attribute26,
         CASE WHEN dbo.ztGMR.Attribute27 <> dbo.ztGMR.zAttribute27 THEN '<strike>' + dbo.ztGMR.Attribute27 + '</strike>' ELSE dbo.ztGMR.Attribute27 END AS Attribute27,
         CASE WHEN dbo.ztGMR.Attribute28 <> dbo.ztGMR.zAttribute28 THEN '<strike>' + dbo.ztGMR.Attribute28 + '</strike>' ELSE dbo.ztGMR.Attribute28 END AS Attribute28,
         CASE WHEN dbo.ztGMR.Attribute29 <> dbo.ztGMR.zAttribute29 THEN '<strike>' + dbo.ztGMR.Attribute29 + '</strike>' ELSE dbo.ztGMR.Attribute29 END AS Attribute29,
         CASE WHEN dbo.ztGMR.Attribute30 <> dbo.ztGMR.zAttribute30 THEN '<strike>' + dbo.ztGMR.Attribute30 + '</strike>' ELSE dbo.ztGMR.Attribute30 END AS Attribute30,

		 dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
		 
         dbo.ztGMR.zAttribute01,
         dbo.ztGMR.zAttribute02,
         dbo.ztGMR.zAttribute03,
         dbo.ztGMR.zAttribute04,
         dbo.ztGMR.zAttribute05,
         dbo.ztGMR.zAttribute06,
         dbo.ztGMR.zAttribute07,
         dbo.ztGMR.zAttribute08,
         dbo.ztGMR.zAttribute09,
         dbo.ztGMR.zAttribute10,
         dbo.ztGMR.zAttribute11,
         dbo.ztGMR.zAttribute12,
         dbo.ztGMR.zAttribute13,
         dbo.ztGMR.zAttribute14,
         dbo.ztGMR.zAttribute15,
         dbo.ztGMR.zAttribute16,
         dbo.ztGMR.zAttribute17,
         dbo.ztGMR.zAttribute18,
         dbo.ztGMR.zAttribute19,
         dbo.ztGMR.zAttribute20,
		 dbo.ztGMR.zAttribute21,
         dbo.ztGMR.zAttribute22,
         dbo.ztGMR.zAttribute23,
         dbo.ztGMR.zAttribute24,
         dbo.ztGMR.zAttribute25,
         dbo.ztGMR.zAttribute26,
         dbo.ztGMR.zAttribute27,
         dbo.ztGMR.zAttribute28,
         dbo.ztGMR.zAttribute29,
         dbo.ztGMR.zAttribute30,

         dbo.ztGMR.ASSOCIATION_GROUP_NUMBER,
         
         dbo.ztGMR.zID
  FROM   dbo.ztGMR 
GO
/****** Object:  View [dbo].[webGMR_ConfirmedSetTo1UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_ConfirmedSetTo1UpdSel]
AS
SELECT zSource, zCheckWithinGroup, zConfirmed, 1 AS zConfirmedNew, zConfirmedOn, GETDATE() AS zConfirmedOnNew, zConfirmedBy, ZASSOCIATION_GROUP_NUMBER, 
zSplit, zID, zDoubleCheck, 0 AS zDoubleCheckNew
FROM dbo.ztGMR

GO
/****** Object:  View [dbo].[webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webGMR_DifferentzHierarchyValuesPerZASSOCIATION_GROUP_NUMBERSel]
AS
SELECT TotalCount.zCheckWithinGroup, TotalCount.ZASSOCIATION_GROUP_NUMBER, COUNT(*) AS Count
FROM (SELECT zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel01, zHierarchyLevel02, zHierarchyLevel03, zHierarchyLevel04
, count(*) AS Count 
FROM ztGMR
GROUP BY zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER, zHierarchyLevel01, zHierarchyLevel02, zHierarchyLevel03, zHierarchyLevel04
HAVING ZASSOCIATION_GROUP_NUMBER > 0
) AS TotalCount
GROUP BY TotalCount.zCheckWithinGroup, TotalCount.ZASSOCIATION_GROUP_NUMBER
HAVING COUNT(*) > 1
GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute01Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute01Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute01
, ztGMR.zAttribute01
, LEN(ztGMR.zAttribute01) as Length01
, EditableLengthAttribute01
, zInputAttribute01
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute01 > 0 
AND isnull(ztGMR.zAttribute01,'') <> isnull(ztGMR.Attribute01,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute01) > EditableLengthAttribute01
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute02Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute02Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute02
, ztGMR.zAttribute02
, LEN(ztGMR.zAttribute02) as Length02
, EditableLengthAttribute02
, zInputAttribute02
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute02 > 0 
AND isnull(ztGMR.zAttribute02,'') <> isnull(ztGMR.Attribute02,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute02) > EditableLengthAttribute02
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute03Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute03Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute03
, ztGMR.zAttribute03
, LEN(ztGMR.zAttribute03) as Length03
, EditableLengthAttribute03
, zInputAttribute03
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute03 > 0 
AND isnull(ztGMR.zAttribute03,'') <> isnull(ztGMR.Attribute03,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute03) > EditableLengthAttribute03
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute04Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute04Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute04
, ztGMR.zAttribute04
, LEN(ztGMR.zAttribute04) as Length04
, EditableLengthAttribute04
, zInputAttribute04
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute04 > 0 
AND isnull(ztGMR.zAttribute04,'') <> isnull(ztGMR.Attribute04,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute04) > EditableLengthAttribute04
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute05Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute05Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute05
, ztGMR.zAttribute05
, LEN(ztGMR.zAttribute05) as Length05
, EditableLengthAttribute05
, zInputAttribute05
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute05 > 0 
AND isnull(ztGMR.zAttribute05,'') <> isnull(ztGMR.Attribute05,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute05) > EditableLengthAttribute05
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute06Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute06Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute06
, ztGMR.zAttribute06
, LEN(ztGMR.zAttribute06) as Length06
, EditableLengthAttribute06
, zInputAttribute06
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute06 > 0 
AND isnull(ztGMR.zAttribute06,'') <> isnull(ztGMR.Attribute06,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute06) > EditableLengthAttribute06
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute07Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute07Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute07
, ztGMR.zAttribute07
, LEN(ztGMR.zAttribute07) as Length07
, EditableLengthAttribute07
, zInputAttribute07
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute07 > 0 
AND isnull(ztGMR.zAttribute07,'') <> isnull(ztGMR.Attribute07,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute07) > EditableLengthAttribute07
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute08Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute08Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute08
, ztGMR.zAttribute08
, LEN(ztGMR.zAttribute08) as Length08
, EditableLengthAttribute08
, zInputAttribute08
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute08 > 0 
AND isnull(ztGMR.zAttribute08,'') <> isnull(ztGMR.Attribute08,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute08) > EditableLengthAttribute08
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute09Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute09Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute09
, ztGMR.zAttribute09
, LEN(ztGMR.zAttribute09) as Length09
, EditableLengthAttribute09
, zInputAttribute09
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute09 > 0 
AND isnull(ztGMR.zAttribute09,'') <> isnull(ztGMR.Attribute09,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute09) > EditableLengthAttribute09
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute10Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute10Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute10
, ztGMR.zAttribute10
, LEN(ztGMR.zAttribute10) as Length10
, EditableLengthAttribute10
, zInputAttribute10
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute10 > 0 
AND isnull(ztGMR.zAttribute10,'') <> isnull(ztGMR.Attribute10,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute10) > EditableLengthAttribute10
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute11Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute11Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute11
, ztGMR.zAttribute11
, LEN(ztGMR.zAttribute11) as Length11
, EditableLengthAttribute11
, zInputAttribute11
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute11 > 0 
AND isnull(ztGMR.zAttribute11,'') <> isnull(ztGMR.Attribute11,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute11) > EditableLengthAttribute11
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute12Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute12Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute12
, ztGMR.zAttribute12
, LEN(ztGMR.zAttribute12) as Length12
, EditableLengthAttribute12
, zInputAttribute12
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute12 > 0 
AND isnull(ztGMR.zAttribute12,'') <> isnull(ztGMR.Attribute12,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute12) > EditableLengthAttribute12
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute13Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute13Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute13
, ztGMR.zAttribute13
, LEN(ztGMR.zAttribute13) as Length13
, EditableLengthAttribute13
, zInputAttribute13
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute13 > 0 
AND isnull(ztGMR.zAttribute13,'') <> isnull(ztGMR.Attribute13,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute13) > EditableLengthAttribute13
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute14Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute14Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute14
, ztGMR.zAttribute14
, LEN(ztGMR.zAttribute14) as Length14
, EditableLengthAttribute14
, zInputAttribute14
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute14 > 0 
AND isnull(ztGMR.zAttribute14,'') <> isnull(ztGMR.Attribute14,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute14) > EditableLengthAttribute14
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute15Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute15Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute15
, ztGMR.zAttribute15
, LEN(ztGMR.zAttribute15) as Length15
, EditableLengthAttribute15
, zInputAttribute15
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute15 > 0 
AND isnull(ztGMR.zAttribute15,'') <> isnull(ztGMR.Attribute15,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute15) > EditableLengthAttribute15
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute16Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute16Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute16
, ztGMR.zAttribute16
, LEN(ztGMR.zAttribute16) as Length16
, EditableLengthAttribute16
, zInputAttribute16
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute16 > 0 
AND isnull(ztGMR.zAttribute16,'') <> isnull(ztGMR.Attribute16,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute16) > EditableLengthAttribute16
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute17Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute17Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute17
, ztGMR.zAttribute17
, LEN(ztGMR.zAttribute17) as Length17
, EditableLengthAttribute17
, zInputAttribute17
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute17 > 0 
AND isnull(ztGMR.zAttribute17,'') <> isnull(ztGMR.Attribute17,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute17) > EditableLengthAttribute17
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute18Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute18Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute18
, ztGMR.zAttribute18
, LEN(ztGMR.zAttribute18) as Length18
, EditableLengthAttribute18
, zInputAttribute18
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute18 > 0 
AND isnull(ztGMR.zAttribute18,'') <> isnull(ztGMR.Attribute18,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute18) > EditableLengthAttribute18
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute19Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute19Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute19
, ztGMR.zAttribute19
, LEN(ztGMR.zAttribute19) as Length19
, EditableLengthAttribute19
, zInputAttribute19
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute19 > 0 
AND isnull(ztGMR.zAttribute19,'') <> isnull(ztGMR.Attribute19,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute19) > EditableLengthAttribute19
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute20Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute20Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute20
, ztGMR.zAttribute20
, LEN(ztGMR.zAttribute20) as Length20
, EditableLengthAttribute20
, zInputAttribute20
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute20 > 0 
AND isnull(ztGMR.zAttribute20,'') <> isnull(ztGMR.Attribute20,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute20) > EditableLengthAttribute20
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute21Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute21Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute21
, ztGMR.zAttribute21
, LEN(ztGMR.zAttribute21) as Length21
, EditableLengthAttribute21
, zInputAttribute21
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute21 > 0 
AND isnull(ztGMR.zAttribute21,'') <> isnull(ztGMR.Attribute21,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute21) > EditableLengthAttribute21
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute22Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute22Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute22
, ztGMR.zAttribute22
, LEN(ztGMR.zAttribute22) as Length22
, EditableLengthAttribute22
, zInputAttribute22
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute22 > 0 
AND isnull(ztGMR.zAttribute22,'') <> isnull(ztGMR.Attribute22,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute22) > EditableLengthAttribute22
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute23Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute23Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute23
, ztGMR.zAttribute23
, LEN(ztGMR.zAttribute23) as Length23
, EditableLengthAttribute23
, zInputAttribute23
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute23 > 0 
AND isnull(ztGMR.zAttribute23,'') <> isnull(ztGMR.Attribute23,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute23) > EditableLengthAttribute23
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute24Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute24Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute24
, ztGMR.zAttribute24
, LEN(ztGMR.zAttribute24) as Length24
, EditableLengthAttribute24
, zInputAttribute24
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute24 > 0 
AND isnull(ztGMR.zAttribute24,'') <> isnull(ztGMR.Attribute24,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute24) > EditableLengthAttribute24
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute25Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute25Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute25
, ztGMR.zAttribute25
, LEN(ztGMR.zAttribute25) as Length25
, EditableLengthAttribute25
, zInputAttribute25
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute25 > 0 
AND isnull(ztGMR.zAttribute25,'') <> isnull(ztGMR.Attribute25,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute25) > EditableLengthAttribute25
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute26Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute26Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute26
, ztGMR.zAttribute26
, LEN(ztGMR.zAttribute26) as Length26
, EditableLengthAttribute26
, zInputAttribute26
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute26 > 0 
AND isnull(ztGMR.zAttribute26,'') <> isnull(ztGMR.Attribute26,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute26) > EditableLengthAttribute26
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute27Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute27Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute27
, ztGMR.zAttribute27
, LEN(ztGMR.zAttribute27) as Length27
, EditableLengthAttribute27
, zInputAttribute27
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute27 > 0 
AND isnull(ztGMR.zAttribute27,'') <> isnull(ztGMR.Attribute27,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute27) > EditableLengthAttribute27
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute28Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute28Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute28
, ztGMR.zAttribute28
, LEN(ztGMR.zAttribute28) as Length28
, EditableLengthAttribute28
, zInputAttribute28
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute28 > 0 
AND isnull(ztGMR.zAttribute28,'') <> isnull(ztGMR.Attribute28,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute28) > EditableLengthAttribute28
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute29Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute29Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute29
, ztGMR.zAttribute29
, LEN(ztGMR.zAttribute29) as Length29
, EditableLengthAttribute29
, zInputAttribute29
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute29 > 0 
AND isnull(ztGMR.zAttribute29,'') <> isnull(ztGMR.Attribute29,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute29) > EditableLengthAttribute29
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_EditableLengthAttribute30Val]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_EditableLengthAttribute30Val]
AS
SELECT 
  ztGMR.zCheckWithinGroup
, ztGMR.zSystem
, ztGMR.zSource
, ztGMR.zType
, ztGMR.Number
, ztGMR.zNumber
, ztGMR.Attribute30
, ztGMR.zAttribute30
, LEN(ztGMR.zAttribute30) as Length30
, EditableLengthAttribute30
, zInputAttribute30
FROM ztGMR
INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE EditableLengthAttribute30 > 0 
AND isnull(ztGMR.zAttribute30,'') <> isnull(ztGMR.Attribute30,'') -- attribute has been enriched
AND LEN(ztGMR.zAttribute30) > EditableLengthAttribute30
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zViewOnlySystem,'')
AND ztGMR.zSystem <> ISNULL(xtGMR_Selection.zMasterSystem, '')

GO
/****** Object:  View [dbo].[webGMR_MatchingReasonHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
 
 
	
CREATE VIEW [dbo].[webGMR_MatchingReasonHor]
AS
  SELECT ztGMR.zCheckWithinGroup,
		 ztGMR.zSystem,
		 ztGMR.zType,
		 ztGMR.Number,
		 ztGMR.[GROUP_NUMBER01]
		,ztGMR.[GROUP_SCORE01]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE01
		,ztGMR.[GROUP_NUMBER02]
		,ztGMR.[GROUP_SCORE02]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE02
		,ztGMR.[GROUP_NUMBER03]
		,ztGMR.[GROUP_SCORE03]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE03
		,ztGMR.[GROUP_NUMBER04]
		,ztGMR.[GROUP_SCORE04]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE04
		,ztGMR.[GROUP_NUMBER05]
		,ztGMR.[GROUP_SCORE05]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE05
		,ztGMR.[GROUP_NUMBER06]
		,ztGMR.[GROUP_SCORE06]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE06
		,ztGMR.[GROUP_NUMBER07]
		,ztGMR.[GROUP_SCORE07]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE07
		,ztGMR.[GROUP_NUMBER08]
		,ztGMR.[GROUP_SCORE08]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE08
		,ztGMR.[GROUP_NUMBER09]
		,ztGMR.[GROUP_SCORE09]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE09
		,ztGMR.[GROUP_NUMBER10]
		,ztGMR.[GROUP_SCORE10]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE10
		,ztGMR.[GROUP_NUMBER11]
		,ztGMR.[GROUP_SCORE11]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE11
		,ztGMR.[GROUP_NUMBER12]
		,ztGMR.[GROUP_SCORE12]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE12
		,ztGMR.[GROUP_NUMBER13]
		,ztGMR.[GROUP_SCORE13]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE13
		,ztGMR.[GROUP_NUMBER14]
		,ztGMR.[GROUP_SCORE14]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE14
		,ztGMR.[GROUP_NUMBER15]
		,ztGMR.[GROUP_SCORE15]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE15
		,ztGMR.[GROUP_NUMBER16]
		,ztGMR.[GROUP_SCORE16]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE16
		,ztGMR.[GROUP_NUMBER17]
		,ztGMR.[GROUP_SCORE17]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE17
		,ztGMR.[GROUP_NUMBER18]
		,ztGMR.[GROUP_SCORE18]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE18
		,ztGMR.[GROUP_NUMBER19]
		,ztGMR.[GROUP_SCORE19]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE19
		,ztGMR.[GROUP_NUMBER20]
		,ztGMR.[GROUP_SCORE20]
		,ztGMR_Appendix_MatchValue.MATCH_VALUE20
		,ASSOCIATION_GROUP_NUMBER
		,ZASSOCIATION_GROUP_NUMBER
  FROM   ztGMR 
  LEFT OUTER JOIN ztGMR_Appendix_MatchValue
  on ztGMR.zCheckWithinGroup = ztGMR_Appendix_MatchValue.zCheckWithinGroup
  and ztGMR.zSystem = ztGMR_Appendix_MatchValue.zSystem
  and ztGMR.Number = ztGMR_Appendix_MatchValue.Number
 
  /*20032026 PP: Were caluse added to remove BP records*/
  WHERE 
  ztGMR.[GROUP_NUMBER01] <> '' 
  OR ztGMR.[GROUP_NUMBER02] <> ''
  OR ztGMR.[GROUP_NUMBER03] <> '' 
  OR ztGMR.[GROUP_NUMBER04] <> '' 
  OR ztGMR.[GROUP_NUMBER05] <> '' 
  OR ztGMR.[GROUP_NUMBER06] <> '' 
  OR ztGMR.[GROUP_NUMBER07] <> '' 
  OR ztGMR.[GROUP_NUMBER08] <> '' 
  OR ztGMR.[GROUP_NUMBER09] <> '' 
  OR ztGMR.[GROUP_NUMBER10] <> '' 
  OR ztGMR.[GROUP_NUMBER11] <> ''
  OR ztGMR.[GROUP_NUMBER12] <> ''
  OR ztGMR.[GROUP_NUMBER13] <> ''
  OR ztGMR.[GROUP_NUMBER14] <> ''
  OR ztGMR.[GROUP_NUMBER15] <> ''
  OR ztGMR.[GROUP_NUMBER16] <> ''
  OR ztGMR.[GROUP_NUMBER17] <> ''
  OR ztGMR.[GROUP_NUMBER18] <> ''
  OR ztGMR.[GROUP_NUMBER19] <> ''
  OR ztGMR.[GROUP_NUMBER20] <> ''
 
GO
/****** Object:  View [dbo].[webGMR_MatchScenario_UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE   VIEW [dbo].[webGMR_MatchScenario_UpdSel]
AS
SELECT ztGMR.zCheckWithinGroup, 
       ztGMR.ZASSOCIATION_GROUP_NUMBER, 
	   min(ztGMR.Attribute17) as Attribute17,
	   min(ztGMR.zAttribute17) as zAttribute17,
	   -- all records for group details
	   CASE WHEN (SUM(CASE WHEN zTYPE = 'SUPP' THEN 1 ELSE 0 END)) > 0 THEN 'SUPP' ELSE 'CUST' END + '-' +
	   CASE WHEN (SUM(CASE WHEN zTYPE = 'CUST' THEN 1 ELSE 0 END)) > 0 THEN 'CUST' ELSE 'SUPP' END + ' ' +
	   UPPER(min(s.Scenario)) as Attribute17New,
	   -- only local records for workflow		  
	   CASE WHEN (SUM(CASE WHEN ztGMR.zAttribute18 = 'local' AND zTYPE = 'SUPP' THEN 1 ELSE 0 END)) > 0 THEN 'SUPP' ELSE 'CUST' END + '-' +
	   CASE WHEN (SUM(CASE WHEN ztGMR.zAttribute18 = 'local' AND zTYPE = 'CUST' THEN 1 ELSE 0 END)) > 0 THEN 'CUST' ELSE 'SUPP' END + ' ' +
	   UPPER(min(s.Scenario)) as ClusterMatchScenario
from ztGMR
INNER JOIN xtGMR_Selection s on s.zCheckWithinGroup = ztGMR.zCheckWithinGroup
-- JF 20251201 Add BPDD
WHERE ztGMr.zReviewType in ('BPCO','BPDD') and ztGMR.ZASSOCIATION_GROUP_NUMBER is not null
GROUP BY ztGMR.zCheckWithinGroup, ztGMR.ZASSOCIATION_GROUP_NUMBER
GO
/****** Object:  View [dbo].[webGMR_MoveRecordToGroupUpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
 
  CREATE VIEW [dbo].[webGMR_MoveRecordToGroupUpdSel]
  AS
  SELECT 
  a.zCheckWithinGroup,
  a.zSource,
  a.Number,
  a.boaStatus,
  a.zMoveRecordToGroup,
  NULL AS zMoveRecordToGroupNew,
  a.ASSOCIATION_GROUP_NUMBER,
  b.ASSOCIATION_GROUP_NUMBER AS ASSOCIATION_GROUP_NUMBERNew,
  a.zASSOCIATION_GROUP_NUMBER,
  b.zASSOCIATION_GROUP_NUMBER AS zASSOCIATION_GROUP_NUMBERNew,
  a.ASSOCIATION_GROUP_RANK,
  'S' AS ASSOCIATION_GROUP_RANKNew,
  a.zAssignedTo,
  b.zAssignedTo AS zAssignedToNew,
  a.zAssignedToOn,
  b.zAssignedToOn AS zAssignedToOnNew,
  a.Status,
  'CranSoft.Status.Stopped' AS StatusNew,
  a.zSplit,
  0 AS zSplitNew
  /*updated 16042026 PP new fields added */
  ,a.zNumber
  ,a.zSystem
  FROM ztGMR a
  INNER JOIN
  ztGMR b
  ON a.zCheckWithinGroup = b.zCheckWithinGroup
  AND a.zMoveRecordToGroup = b.ZASSOCIATION_GROUP_NUMBER
  WHERE b.ASSOCIATION_GROUP_RANK = 'M'
GO
/****** Object:  View [dbo].[webGMR_MoveToOtherGroupList]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE VIEW [dbo].[webGMR_MoveToOtherGroupList]
AS
  SELECT DISTINCT dbo.ztGMR.zCheckWithinGroup,
                  dbo.ztGMR.zSource,
                  dbo.ztGMR.zSystem,
                  dbo.ztGMR.zAttribute01 + ISNULL('; ' + dbo.ztGMR.zAttribute02, '') AS [Name1-2],
                  dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER,
				  --dbo.ztGMR.zAttribute01 + ISNULL('; ' + dbo.ztGMR.zAttribute02, '') + ' - ' +
				  --CONVERT(nvarchar(10),dbo.ztGMR.zASSOCIATION_GROUP_NUMBER) AS Description,
				  CASE zListAttribute
				  WHEN 'Attribute01' THEN ztGMR.zAttribute01 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute02' THEN ztGMR.zAttribute02 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute03' THEN ztGMR.zAttribute03 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute04' THEN ztGMR.zAttribute04 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute05' THEN ztGMR.zAttribute05 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute06' THEN ztGMR.zAttribute06 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute07' THEN ztGMR.zAttribute07 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute08' THEN ztGMR.zAttribute08 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute09' THEN ztGMR.zAttribute09 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute10' THEN ztGMR.zAttribute10 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute11' THEN ztGMR.zAttribute11 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute12' THEN ztGMR.zAttribute12 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute13' THEN ztGMR.zAttribute13 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute14' THEN ztGMR.zAttribute14 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute15' THEN ztGMR.zAttribute15 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute16' THEN ztGMR.zAttribute16 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute17' THEN ztGMR.zAttribute17 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute18' THEN ztGMR.zAttribute18 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute19' THEN ztGMR.zAttribute19 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute20' THEN ztGMR.zAttribute20 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute21' THEN ztGMR.zAttribute21 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute22' THEN ztGMR.zAttribute22 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute23' THEN ztGMR.zAttribute23 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute24' THEN ztGMR.zAttribute24 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute25' THEN ztGMR.zAttribute25 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute26' THEN ztGMR.zAttribute26 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute27' THEN ztGMR.zAttribute27 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute28' THEN ztGMR.zAttribute28 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute29' THEN ztGMR.zAttribute29 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  WHEN 'Attribute30' THEN ztGMR.zAttribute30 + N' - ' + CONVERT(nvarchar(10),ztGMR.zASSOCIATION_GROUP_NUMBER) 
				  ELSE ''
				  END AS Description
  FROM   dbo.ztGMR
  INNER JOIN xtGMR_Selection ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  WHERE  ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
    AND dbo.ztGMR.zReadyForReview = 0 AND dbo.ztGMR.zConfirmed = 0
    AND ( dbo.ztGMR.ZASSOCIATION_GROUP_NUMBER > 0 )
GO
/****** Object:  View [dbo].[webGMR_OverviewPagesPcv]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_OverviewPagesPcv]
AS
SELECT DISTINCT
 zCheckWithinGroup
,CASE WHEN zFreeze = 1 OR AssignToSomeone = 0 THEN 2 ELSE 1 END AS boaEdit
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlAssignToMe
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlConfirm
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlReject
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlUndoAssignment
,CASE WHEN zFreeze = 1 THEN 0 WHEN DoubleCheckButton = 0 THEN 2 ELSE 1 END AS boaCtlToBeDoubleChecked
,CASE WHEN zFreeze = 1 THEN 0 WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlSubmitForReview
,CASE WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlzReadyForReview
,CASE WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlzReadyForReviewOn

,CASE WHEN OverviewzAttribute01 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute01
,CASE WHEN OverviewzAttribute02 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute02
,CASE WHEN OverviewzAttribute03 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute03
,CASE WHEN OverviewzAttribute04 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute04
,CASE WHEN OverviewzAttribute05 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute05
,CASE WHEN OverviewzAttribute06 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute06
,CASE WHEN OverviewzAttribute07 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute07
,CASE WHEN OverviewzAttribute08 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute08
,CASE WHEN OverviewzAttribute09 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute09
,CASE WHEN OverviewzAttribute10 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute10
,CASE WHEN OverviewzAttribute11 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute11
,CASE WHEN OverviewzAttribute12 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute12
,CASE WHEN OverviewzAttribute13 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute13
,CASE WHEN OverviewzAttribute14 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute14
,CASE WHEN OverviewzAttribute15 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute15
,CASE WHEN OverviewzAttribute16 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute16
,CASE WHEN OverviewzAttribute17 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute17
,CASE WHEN OverviewzAttribute18 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute18
,CASE WHEN OverviewzAttribute19 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute19
,CASE WHEN OverviewzAttribute20 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute20
,CASE WHEN OverviewzAttribute21 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute21
,CASE WHEN OverviewzAttribute22 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute22
,CASE WHEN OverviewzAttribute23 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute23
,CASE WHEN OverviewzAttribute24 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute24
,CASE WHEN OverviewzAttribute25 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute25
,CASE WHEN OverviewzAttribute26 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute26
,CASE WHEN OverviewzAttribute27 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute27
,CASE WHEN OverviewzAttribute28 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute28
,CASE WHEN OverviewzAttribute29 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute29
,CASE WHEN OverviewzAttribute30 = 0 THEN 2 ELSE 0 END AS boaCtlzAttribute30

/*START: BP Dedup / Consolidation*/
,CASE WHEN zReviewType IN ('BPCO', 'BPDD') THEN 1 ELSE 2 END AS boaCtlDetailsCount
/*END: BP Dedup / Consolidation*/

,CASE WHEN zHierarchyLevel01Table IS NOT NULL THEN 0 ELSE 2 END AS boaCtlzHierarchyLevel01
,CASE WHEN zHierarchyLevel02Table IS NOT NULL THEN 0 ELSE 2 END AS boaCtlzHierarchyLevel02
,CASE WHEN zHierarchyLevel03Table IS NOT NULL THEN 0 ELSE 2 END AS boaCtlzHierarchyLevel03
,CASE WHEN zHierarchyLevel04Table IS NOT NULL THEN 0 ELSE 2 END AS boaCtlzHierarchyLevel04

,CASE WHEN SplitPoolButton = 1 THEN 1 ELSE 2 END AS boaCtlSplitPool

  FROM   dbo.xtGMR_Selection 
GO
/****** Object:  View [dbo].[webGMR_ReadyForReviewSetTo1UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_ReadyForReviewSetTo1UpdSel]
AS
SELECT 
zSource, 
zCheckWithinGroup, 
zReadyForReview, 
1 AS zReadyForReviewNew, 
zReadyForReviewOn, 
GETDATE() AS zReadyForReviewOnNew, 
zRejected, 0 AS zRejectedNew, 
zRejectedOn, 
NULL AS zRejectedOnNew, 
zRejectedBy, 
NULL AS zRejectedByNew, 
ZASSOCIATION_GROUP_NUMBER, 
zSplit, 
zConfirmed, 
0 AS zConfirmedNew, 
zConfirmedOn, 
NULL AS zConfirmedOnNew, 
zConfirmedBy, 
NULL AS zConfirmedByNew
FROM dbo.ztGMR
WHERE (zReadyForReview  = 0)
GO
/****** Object:  View [dbo].[webGMR_RejectedSetTo1UpdSel]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_RejectedSetTo1UpdSel]
AS
SELECT zSource, 
zCheckWithinGroup, 
zRejected, 
1 AS zRejectedNew, 
zRejectedOn, 
GETDATE() AS zRejectedOnNew, 
zRejectedBy, 
zReadyForReview, 
0 AS zReadyForReviewNew, 
zReadyForReviewOn, 
NULL AS zReadyForReviewOnNew, 
ZASSOCIATION_GROUP_NUMBER, 
zConfirmed, 
0 AS zConfirmedNew, 
zConfirmedOn, 
NULL AS zConfirmedOnNew, 
zConfirmedBy, 
NULL AS zConfirmedByNew, 
zSplit, 
zID
FROM dbo.ztGMR
GO
/****** Object:  View [dbo].[webGMR_Report_CommentsByIdentifiedGroupHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[webGMR_Report_CommentsByIdentifiedGroupHor]
AS 
SELECT ztGMR.[zSource]
      ,ztGMR.[zSystem]
      ,ztGMR.[zType]
      ,ztGMR.[zReviewType]
      ,ztGMR.[zCheckWithinGroup]
      ,ztGMR.[Number]
      ,ztGMR.[zNumber]
      ,ztGMR.[zMaster]
      ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.[zID]
      ,ztGMR.[Attribute01]
      ,ztGMR.[zAttribute01]
      ,ztGMR.[Attribute02]
      ,ztGMR.[zAttribute02]
      ,ztGMR.[Attribute03]
      ,ztGMR.[zAttribute03]
      ,ztGMR.[Attribute04]
      ,ztGMR.[zAttribute04]
      ,ztGMR.[Attribute05]
      ,ztGMR.[zAttribute05]
      ,ztGMR.[Attribute06]
      ,ztGMR.[zAttribute06]
      ,ztGMR.[Attribute07]
      ,ztGMR.[zAttribute07]
      ,ztGMR.[Attribute08]
      ,ztGMR.[zAttribute08]
      ,ztGMR.[Attribute09]
      ,ztGMR.[zAttribute09]
      ,ztGMR.[Attribute10]
      ,ztGMR.[zAttribute10]
      ,ztGMR.[Attribute11]
      ,ztGMR.[zAttribute11]
      ,ztGMR.[Attribute12]
      ,ztGMR.[zAttribute12]
      ,ztGMR.[Attribute13]
      ,ztGMR.[zAttribute13]
      ,ztGMR.[Attribute14]
      ,ztGMR.[zAttribute14]
      ,ztGMR.[Attribute15]
      ,ztGMR.[zAttribute15]
      ,ztGMR.[Attribute16]
      ,ztGMR.[zAttribute16]
      ,ztGMR.[Attribute17]
      ,ztGMR.[zAttribute17]
      ,ztGMR.[Attribute18]
      ,ztGMR.[zAttribute18]
      ,ztGMR.[Attribute19]
      ,ztGMR.[zAttribute19]
      ,ztGMR.[Attribute20]
      ,ztGMR.[zAttribute20]
	  ,ztGMR.[Attribute21]
      ,ztGMR.[zAttribute21]
      ,ztGMR.[Attribute22]
      ,ztGMR.[zAttribute22]
      ,ztGMR.[Attribute23]
      ,ztGMR.[zAttribute23]
      ,ztGMR.[Attribute24]
      ,ztGMR.[zAttribute24]
      ,ztGMR.[Attribute25]
      ,ztGMR.[zAttribute25]
      ,ztGMR.[Attribute26]
      ,ztGMR.[zAttribute26]
      ,ztGMR.[Attribute27]
      ,ztGMR.[zAttribute27]
      ,ztGMR.[Attribute28]
      ,ztGMR.[zAttribute28]
      ,ztGMR.[Attribute29]
      ,ztGMR.[zAttribute29]
      ,ztGMR.[Attribute30]
      ,ztGMR.[zAttribute30]
      ,ztGMR.[ASSOCIATION_GROUP_NUMBER]
      ,ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR.[ASSOCIATION_GROUP_RANK]
      ,ztGMR.[ASSOCIATION_GROUP_SCORE]
	  ,ztGMR_Comments.[Subject]
	  ,ztGMR_Comments.Comment
	  ,ztGMR_Comments.Response
	  ,ztGMR_Comments.ResponseBody
	  ,ztGMR_Comments.[Type]
	  ,ztGMR_Comments.AddedBy
	  ,ztGMR_Comments.AddedOn
	  ,ztGMR_Comments.[To]
      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[zDoubleCheck]
	  ,'CranSoft.Framework.LoopPlus' AS Groups
	  ,'CranSoft.Framework.LoopPlus' AS SplitPool
	  ,'CranSoft.Framework.LoopPlus' AS SingleRecords
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
INNER JOIN ztGMR_Comments
ON ztGMR.zCheckWithinGroup = ztGMR_Comments.zCheckWithinGroup
AND ztGMR.zID = ztGMR_Comments.zID
GO
/****** Object:  View [dbo].[webGMR_Report_CommentsByRecordHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_Report_CommentsByRecordHor]
AS 
SELECT ztGMR.[zSource]
      ,ztGMR.[zSystem]
      ,ztGMR.[zType]
      ,ztGMR.[zReviewType]
      ,ztGMR.[zCheckWithinGroup]
      ,ztGMR.[Number]
      ,ztGMR.[zNumber]
      ,ztGMR.[zMaster]
      ,ztGMR.[zLeadSubordinate]
      ,ztGMR.[zSubordinate]
      ,ztGMR.[zDuplicate]
      ,ztGMR.[zSubordinateTo]
      ,ztGMR.[zDuplicateTo]
      ,ztGMR.[zID]
      ,ztGMR.[Attribute01]
      ,ztGMR.[zAttribute01]
      ,ztGMR.[Attribute02]
      ,ztGMR.[zAttribute02]
      ,ztGMR.[Attribute03]
      ,ztGMR.[zAttribute03]
      ,ztGMR.[Attribute04]
      ,ztGMR.[zAttribute04]
      ,ztGMR.[Attribute05]
      ,ztGMR.[zAttribute05]
      ,ztGMR.[Attribute06]
      ,ztGMR.[zAttribute06]
      ,ztGMR.[Attribute07]
      ,ztGMR.[zAttribute07]
      ,ztGMR.[Attribute08]
      ,ztGMR.[zAttribute08]
      ,ztGMR.[Attribute09]
      ,ztGMR.[zAttribute09]
      ,ztGMR.[Attribute10]
      ,ztGMR.[zAttribute10]
      ,ztGMR.[Attribute11]
      ,ztGMR.[zAttribute11]
      ,ztGMR.[Attribute12]
      ,ztGMR.[zAttribute12]
      ,ztGMR.[Attribute13]
      ,ztGMR.[zAttribute13]
      ,ztGMR.[Attribute14]
      ,ztGMR.[zAttribute14]
      ,ztGMR.[Attribute15]
      ,ztGMR.[zAttribute15]
      ,ztGMR.[Attribute16]
      ,ztGMR.[zAttribute16]
      ,ztGMR.[Attribute17]
      ,ztGMR.[zAttribute17]
      ,ztGMR.[Attribute18]
      ,ztGMR.[zAttribute18]
      ,ztGMR.[Attribute19]
      ,ztGMR.[zAttribute19]
      ,ztGMR.[Attribute20]
      ,ztGMR.[zAttribute20]
	  ,ztGMR.[Attribute21]
      ,ztGMR.[zAttribute21]
      ,ztGMR.[Attribute22]
      ,ztGMR.[zAttribute22]
      ,ztGMR.[Attribute23]
      ,ztGMR.[zAttribute23]
      ,ztGMR.[Attribute24]
      ,ztGMR.[zAttribute24]
      ,ztGMR.[Attribute25]
      ,ztGMR.[zAttribute25]
      ,ztGMR.[Attribute26]
      ,ztGMR.[zAttribute26]
      ,ztGMR.[Attribute27]
      ,ztGMR.[zAttribute27]
      ,ztGMR.[Attribute28]
      ,ztGMR.[zAttribute28]
      ,ztGMR.[Attribute29]
      ,ztGMR.[zAttribute29]
      ,ztGMR.[Attribute30]
      ,ztGMR.[zAttribute30]
      ,ztGMR.[ASSOCIATION_GROUP_NUMBER]
      ,ztGMR.[ZASSOCIATION_GROUP_NUMBER]
      ,ztGMR.[ASSOCIATION_GROUP_RANK]
      ,ztGMR.[ASSOCIATION_GROUP_SCORE]
	  ,ztGMR_Comments.[Subject]
	  ,ztGMR_Comments.Comment
	  ,ztGMR_Comments.Response
	  ,ztGMR_Comments.ResponseBody
	  ,ztGMR_Comments.[Type]
	  ,ztGMR_Comments.AddedBy
	  ,ztGMR_Comments.AddedOn
	  ,ztGMR_Comments.[To]
      ,ztGMR.[zAssignedTo]
      ,ztGMR.[zAssignedToOn]
      ,ztGMR.[zReadyForReview]
      ,ztGMR.[zReadyForReviewOn]
      ,ztGMR.[zConfirmed]
      ,ztGMR.[zConfirmedOn]
      ,ztGMR.[zConfirmedBy]
      ,ztGMR.[zRejected]
      ,ztGMR.[zRejectedOn]
      ,ztGMR.[zRejectedBy]
      ,ztGMR.[zSplit]
      ,ztGMR.[zDoubleCheck]
	  ,'CranSoft.Framework.LoopPlus' AS Groups
	  ,'CranSoft.Framework.LoopPlus' AS SplitPool
	  ,'CranSoft.Framework.LoopPlus' AS SingleRecords
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
INNER JOIN ztGMR_Comments
ON ztGMR.zCheckWithinGroup = ztGMR_Comments.zCheckWithinGroup
AND ztGMR.zSource = ztGMR_Comments.zSource
AND ztGMR.Number = ztGMR_Comments.Number
GO
/****** Object:  View [dbo].[webGMR_Report_ConfirmedGroupsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_ConfirmedGroupsHor]
AS 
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
  WHERE (zConfirmed = 1)
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAllGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllGroupsRecordsInGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAllGroupsRecordsInGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
                      AND ( dbo.ztGMR.zReadyForReview = 0 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zReadyForReview = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                          AND ( dbo.ztGMR.zRejected = 1 )
                       OR ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                          AND ( dbo.ztGMR.zConfirmed = 0 )
                          AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
             ELSE 0
           END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroupsRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroupsRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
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
           END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAllOpenGroupsRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAllOpenGroupsRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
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
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAssignedGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountAssignedGroups_zSystemHor]
AS


SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zConfirmed = 0 )
			   /*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
                      --AND ( dbo.ztGMR.zReadyForReview = 0 )
					  AND ((dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND zReadyForReview = 0) OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0))
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
/*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/

INNER JOIN dbo.xtGMR_Selection ON dbo.ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup


GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAssignedGroupsRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountAssignedGroupsRecords_zSystemHor]
AS


SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zConfirmed = 0 )
			   /*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
                      --AND ( dbo.ztGMR.zReadyForReview = 0 )
					  AND ((dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND zReadyForReview = 0) OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0))

                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
/*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/

INNER JOIN dbo.xtGMR_Selection ON dbo.ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup


GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAssignedGroupsRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAssignedGroupsRecords_zTypeHor]
AS

SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zConfirmed = 0 )
			   /*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/
                      --AND ( dbo.ztGMR.zReadyForReview = 0 )
					  AND ((dbo.xtGMR_Selection.SubmitForReviewButton = 1 AND zReadyForReview = 0) OR (dbo.xtGMR_Selection.SubmitForReviewButton = 0))

                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 )
                      AND ( dbo.ztGMR.zAssignedTo IS NOT NULL ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
/*16/02/2026 Piotr: rules updated for correct in confirmed groups counts*/

INNER JOIN dbo.xtGMR_Selection ON dbo.ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, dbo.ztGMR.zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedDuplicate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedDuplicate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedGroupsRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
			 END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedMaster_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedMaster_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountAutoConfirmedSubordinate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountAutoConfirmedSubordinate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy = 'AutoConfirmation' AND ztGMR.ChangedBy IS NULL THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedDuplicate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedDuplicate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountConfirmedGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedGroupsRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedGroupsRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedGroupsRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountConfirmedGroupsRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation'
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedMaster_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedMaster_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountConfirmedSubordinate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountConfirmedSubordinate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 1 )
					AND ztGMR.zConfirmedBy <> 'AutoConfirmation' THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zReadyForReview = 1 )
                      AND ( dbo.ztGMR.zConfirmed = 1 ) 
					  AND zMaster = 1) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountIdentifiedGroupsAndRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zReadyForReview = 1 )
                      AND ( dbo.ztGMR.zConfirmed = 1 ) 
					  AND zMaster = 1) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReview_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountReadyForReview_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReview_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Report_CountReadyForReview_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewDuplicate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewDuplicate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewMaster_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewMaster_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountReadyForReviewSubordinate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_CountReadyForReviewSubordinate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zConfirmed = 0 )
                    AND ( dbo.ztGMR.zReadyForReview = 1 )
                    AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountRejectedGroups_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountRejectedGroups_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.ASSOCIATION_GROUP_RANK = 'M' )
                      AND ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountRejectedGroupsRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountRejectedGroupsRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountRejectedGroupsRecords_zTypeHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_CountRejectedGroupsRecords_zTypeHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem,
	   ztGMR.zType, ztGMR.zReviewType,
	   ISNULL(ASSOCIATION_GROUP_RANK, 'S') AS ASSOCIATION_GROUP_RANK,
       Sum(CASE
               WHEN ( ( dbo.ztGMR.zRejected = 1 )
                      AND ( dbo.ztGMR.zASSOCIATION_GROUP_NUMBER > 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zType, ztGMR.zSystem, zReviewType, ISNULL(ASSOCIATION_GROUP_RANK, 'S')
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedDuplicate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountSelectedDuplicate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zDuplicate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedMaster_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountSelectedMaster_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zMaster = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountSelectedSubordinate_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountSelectedSubordinate_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( dbo.ztGMR.zSubordinate = 1 )
                    AND ( dbo.ztGMR.zReadyForReview = 0 )
					AND ( dbo.ztGMR.zConfirmed = 0 ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountSingleRecords_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountSingleRecords_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
               WHEN ( ( ASSOCIATION_GROUP_NUMBER IS NULL
                         OR ASSOCIATION_GROUP_NUMBER = 0 )
                      AND ( zSplit = 0 ) ) THEN 1
               ELSE 0
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_CountSplitPool_zSystemHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_CountSplitPool_zSystemHor]
AS
SELECT dbo.ztGMR.zCheckWithinGroup,
       ztGMR.zSystem,
       Sum(CASE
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
             END) AS Count
FROM   dbo.ztGMR
GROUP BY dbo.ztGMR.zCheckWithinGroup, ztGMR.zSystem
GO
/****** Object:  View [dbo].[webGMR_Report_Delta_GoneRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Report_Delta_GoneRecordsHor]
AS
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[DeltaInsertionDate]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR_Report_Delta_GoneRecords]

GO
/****** Object:  View [dbo].[webGMR_Report_Delta_NewRecordsHor]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

  

CREATE VIEW [dbo].[webGMR_Report_Delta_NewRecordsHor]
AS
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
      ,[DeltaInsertionDate]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR_Report_Delta_NewRecords]
GO
/****** Object:  View [dbo].[webGMR_Report_OverAllBySystemByTypeChart]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_OverAllBySystemByTypeChart]
AS
SELECT
 Groups.InsertDate
,Groups.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,Groups.zSystem
,Groups.zType
,Groups.RecordsInOpenGroups				AS AllOpenGroups
,Groups.RecordsInAssignedGroups			AS AssignedGroups
,Groups.RecordsInReadyForReviewGroups	AS ReadyForReviewGroups
,Groups.RecordsInRejectedGroups			AS RejectedGroups
,Groups.RecordsInConfirmedGroups		AS ConfirmedGroups
,Groups.RecordsInGroups					AS AllGroups
,Records.RecordsInSplitPool				AS SplitPool
,Records.SingleRecords					AS SingleRecords
,Records.IdentifiedGroupsRecords		AS IdentifiedRecordsAndGroups
FROM

(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zSystem
	  ,zType
      ,SUM(RecordsInGroups)				   AS RecordsInGroups
      ,SUM(RecordsInOpenGroups)			   AS RecordsInOpenGroups
      ,SUM(RecordsInAssignedGroups)		   AS RecordsInAssignedGroups
	  ,SUM(RecordsInReadyForReviewGroups)  AS RecordsInReadyForReviewGroups
	  ,SUM(RecordsInRejectedGroups)		   AS RecordsInRejectedGroups
      ,SUM(RecordsInConfirmedGroups)	   AS RecordsInConfirmedGroups
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  WHERE ASSOCIATION_GROUP_RANK = 'M'
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zSystem
  ,zType
  ) Groups

INNER JOIN 
(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zSystem
	  ,zType
	  ,SUM(RecordsInSplitPool)			   AS RecordsInSplitPool
      ,SUM(SingleRecords)				   AS SingleRecords
      ,SUM(IdentifiedGroupsRecords)		   AS IdentifiedGroupsRecords
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zSystem
  ,zType
  ) Records
  ON Groups.zCheckWithinGroup = Records.zCheckWithinGroup 
  AND Groups.zSystem = Records.zSystem 
  AND Groups.zType = Records.zType
  AND Groups.InsertDate = Records.InsertDate

INNER JOIN xtGMR_Selection
ON Groups.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_Report_OverAllBySystemChart]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_OverAllBySystemChart]
AS
SELECT
 Groups.InsertDate
,Groups.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,Groups.zSystem
,Groups.RecordsInOpenGroups				AS AllOpenGroups
,Groups.RecordsInAssignedGroups			AS AssignedGroups
,Groups.RecordsInReadyForReviewGroups	AS ReadyForReviewGroups
,Groups.RecordsInRejectedGroups			AS RejectedGroups
,Groups.RecordsInConfirmedGroups		AS ConfirmedGroups
,Groups.RecordsInGroups					AS AllGroups
,Records.RecordsInSplitPool				AS SplitPool
,Records.SingleRecords					AS SingleRecords
,Records.IdentifiedGroupsRecords		AS IdentifiedRecordsAndGroups
FROM

(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zSystem
      ,SUM(RecordsInGroups)				   AS RecordsInGroups
      ,SUM(RecordsInOpenGroups)			   AS RecordsInOpenGroups
      ,SUM(RecordsInAssignedGroups)		   AS RecordsInAssignedGroups
	  ,SUM(RecordsInReadyForReviewGroups)  AS RecordsInReadyForReviewGroups
	  ,SUM(RecordsInRejectedGroups)		   AS RecordsInRejectedGroups
      ,SUM(RecordsInConfirmedGroups)	   AS RecordsInConfirmedGroups
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  WHERE ASSOCIATION_GROUP_RANK = 'M'
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zSystem
  ) Groups

INNER JOIN 
(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zSystem
	  ,SUM(RecordsInSplitPool)			   AS RecordsInSplitPool
      ,SUM(SingleRecords)				   AS SingleRecords
      ,SUM(IdentifiedGroupsRecords)		   AS IdentifiedGroupsRecords
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zSystem
  ) Records
  ON Groups.zCheckWithinGroup = Records.zCheckWithinGroup AND Groups.zSystem = Records.zSystem AND Groups.InsertDate = Records.InsertDate

INNER JOIN xtGMR_Selection
ON Groups.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_Report_OverAllByTypeChart]    Script Date: 6/1/2026 8:32:47 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_OverAllByTypeChart]
AS
SELECT
 Groups.InsertDate
,Groups.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,Groups.zType
,Groups.RecordsInOpenGroups				AS AllOpenGroups
,Groups.RecordsInAssignedGroups			AS AssignedGroups
,Groups.RecordsInReadyForReviewGroups	AS ReadyForReviewGroups
,Groups.RecordsInRejectedGroups			AS RejectedGroups
,Groups.RecordsInConfirmedGroups		AS ConfirmedGroups
,Groups.RecordsInGroups					AS AllGroups
,Records.RecordsInSplitPool				AS SplitPool
,Records.SingleRecords					AS SingleRecords
,Records.IdentifiedGroupsRecords		AS IdentifiedRecordsAndGroups
FROM

(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zType
      ,SUM(RecordsInGroups)				   AS RecordsInGroups
      ,SUM(RecordsInOpenGroups)			   AS RecordsInOpenGroups
      ,SUM(RecordsInAssignedGroups)		   AS RecordsInAssignedGroups
	  ,SUM(RecordsInReadyForReviewGroups)  AS RecordsInReadyForReviewGroups
	  ,SUM(RecordsInRejectedGroups)		   AS RecordsInRejectedGroups
      ,SUM(RecordsInConfirmedGroups)	   AS RecordsInConfirmedGroups
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  WHERE ASSOCIATION_GROUP_RANK = 'M'
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zType
  ) Groups

INNER JOIN 
(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,zType
	  ,SUM(RecordsInSplitPool)			   AS RecordsInSplitPool
      ,SUM(SingleRecords)				   AS SingleRecords
      ,SUM(IdentifiedGroupsRecords)		   AS IdentifiedGroupsRecords
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ,zType
  ) Records
  ON Groups.zCheckWithinGroup = Records.zCheckWithinGroup 
  AND Groups.zType = Records.zType
  AND Groups.InsertDate = Records.InsertDate

INNER JOIN xtGMR_Selection
ON Groups.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_Report_OverAllChart]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_OverAllChart]
AS
SELECT
 Groups.InsertDate
,Groups.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,Groups.RecordsInOpenGroups				AS AllOpenGroups
,Groups.RecordsInAssignedGroups			AS AssignedGroups
,Groups.RecordsInReadyForReviewGroups	AS ReadyForReviewGroups
,Groups.RecordsInRejectedGroups			AS RejectedGroups
,Groups.RecordsInConfirmedGroups		AS ConfirmedGroups
,Groups.RecordsInGroups					AS AllGroups
,Records.RecordsInSplitPool				AS SplitPool
,Records.SingleRecords					AS SingleRecords
,Records.IdentifiedGroupsRecords		AS IdentifiedRecordsAndGroups
FROM

(
SELECT InsertDate
      ,zCheckWithinGroup
      ,SUM(RecordsInGroups)				   AS RecordsInGroups
      ,SUM(RecordsInOpenGroups)			   AS RecordsInOpenGroups
      ,SUM(RecordsInAssignedGroups)		   AS RecordsInAssignedGroups
	  ,SUM(RecordsInReadyForReviewGroups)  AS RecordsInReadyForReviewGroups
	  ,SUM(RecordsInRejectedGroups)		   AS RecordsInRejectedGroups
      ,SUM(RecordsInConfirmedGroups)	   AS RecordsInConfirmedGroups
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  WHERE ASSOCIATION_GROUP_RANK = 'M'
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ) Groups

INNER JOIN 
(
SELECT InsertDate
      ,zCheckWithinGroup
	  ,SUM(RecordsInSplitPool)			   AS RecordsInSplitPool
      ,SUM(SingleRecords)				   AS SingleRecords
      ,SUM(IdentifiedGroupsRecords)		   AS IdentifiedGroupsRecords
  FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
  GROUP BY InsertDate
  ,zCheckWithinGroup
  ) Records
  ON Groups.zCheckWithinGroup = Records.zCheckWithinGroup AND Groups.InsertDate = Records.InsertDate

INNER JOIN xtGMR_Selection
ON Groups.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GO
/****** Object:  View [dbo].[webGMR_Report_RecordsOverAllBySystemByTypeChart]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_RecordsOverAllBySystemByTypeChart]
AS
SELECT 
InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,ztGMR_Metrics.zSystem
,zType
,SUM(RecordsInOpenGroups)				AS RecordsInOpenGroups
,SUM(RecordsInAssignedGroups)			AS RecordsInAssignedGroups
,SUM(RecordsInReadyForReviewGroups)		AS RecordsInReadyForReviewGroups
,SUM(RecordsInRejectedGroups)			AS RecordsInRejectedGroups
,SUM(RecordsInConfirmedGroups)			AS RecordsInConfirmedGroups
,SUM(RecordsInGroups)					AS AllRecordsInGroups
,SUM(RecordsInSplitPool)				AS RecordsInSplitPool
,SUM(SingleRecords)						AS SingleRecords
,SUM(IdentifiedGroupsRecords)			AS IdentifiedGroupsRecords
FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
INNER JOIN xtGMR_Selection
ON ztGMR_Metrics.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GROUP BY InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,ztGMR_Metrics.zSystem
,xtGMR_Selection.zSystem
,zType
,xtGMR_Selection.Comment

GO
/****** Object:  View [dbo].[webGMR_Report_RecordsOverAllBySystemChart]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_RecordsOverAllBySystemChart]
AS
SELECT 
InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,ztGMR_Metrics.zSystem
,SUM(RecordsInOpenGroups)				AS RecordsInOpenGroups
,SUM(RecordsInAssignedGroups)			AS RecordsInAssignedGroups
,SUM(RecordsInReadyForReviewGroups)		AS RecordsInReadyForReviewGroups
,SUM(RecordsInRejectedGroups)			AS RecordsInRejectedGroups
,SUM(RecordsInConfirmedGroups)			AS RecordsInConfirmedGroups
,SUM(RecordsInGroups)					AS AllRecordsInGroups
,SUM(RecordsInSplitPool)				AS RecordsInSplitPool
,SUM(SingleRecords)						AS SingleRecords
,SUM(IdentifiedGroupsRecords)			AS IdentifiedGroupsRecords
FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
INNER JOIN xtGMR_Selection
ON ztGMR_Metrics.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GROUP BY InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,ztGMR_Metrics.zSystem
,xtGMR_Selection.zSystem
,xtGMR_Selection.Comment

GO
/****** Object:  View [dbo].[webGMR_Report_RecordsOverAllByTypeChart]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_RecordsOverAllByTypeChart]
AS
SELECT 
InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,zType
,SUM(RecordsInOpenGroups)				AS RecordsInOpenGroups
,SUM(RecordsInAssignedGroups)			AS RecordsInAssignedGroups
,SUM(RecordsInReadyForReviewGroups)		AS RecordsInReadyForReviewGroups
,SUM(RecordsInRejectedGroups)			AS RecordsInRejectedGroups
,SUM(RecordsInConfirmedGroups)			AS RecordsInConfirmedGroups
,SUM(RecordsInGroups)					AS AllRecordsInGroups
,SUM(RecordsInSplitPool)				AS RecordsInSplitPool
,SUM(SingleRecords)						AS SingleRecords
,SUM(IdentifiedGroupsRecords)			AS IdentifiedGroupsRecords
FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
INNER JOIN xtGMR_Selection
ON ztGMR_Metrics.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GROUP BY InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,zType
,xtGMR_Selection.zSystem
,xtGMR_Selection.Comment


GO
/****** Object:  View [dbo].[webGMR_Report_RecordsOverAllChart]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Report_RecordsOverAllChart]
AS
SELECT
 ztGMR_Metrics.InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,xtGMR_Selection.zSystem AS zSystems
,xtGMR_Selection.Comment
,SUM(RecordsInOpenGroups)				AS RecordsInOpenGroups
,SUM(RecordsInAssignedGroups)			AS RecordsInAssignedGroups
,SUM(RecordsInReadyForReviewGroups)		AS RecordsInReadyForReviewGroups
,SUM(RecordsInRejectedGroups)			AS RecordsInRejectedGroups
,SUM(RecordsInConfirmedGroups)			AS RecordsInConfirmedGroups
,SUM(RecordsInGroups)					AS AllRecordsInGroups
,SUM(RecordsInSplitPool)				AS RecordsInSplitPool
,SUM(SingleRecords)						AS SingleRecords
,SUM(IdentifiedGroupsRecords)			AS IdentifiedGroupsRecords
FROM WRKMATCHREVIEW.dbo.ztGMR_Metrics
INNER JOIN xtGMR_Selection
ON ztGMR_Metrics.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
GROUP BY InsertDate
,ztGMR_Metrics.zCheckWithinGroup
,xtGMR_Selection.zSystem
,xtGMR_Selection.Comment
GO
/****** Object:  View [dbo].[webGMR_Report_zDuplicateHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_zDuplicateHor]
AS 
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
  WHERE (zDuplicate = 1) AND (zConfirmed = 1)
GO
/****** Object:  View [dbo].[webGMR_Report_zMasterHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_zMasterHor]
AS 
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
WHERE (zMaster = 0) AND (zSubordinate = 0) AND (zDuplicate = 0) AND (ISNULL(ASSOCIATION_GROUP_NUMBER, 0) = 0) OR
      (zMaster = 1) AND (zConfirmed = 1)
GO
/****** Object:  View [dbo].[webGMR_Report_zMasterWithoutSingleRecordsHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_Report_zMasterWithoutSingleRecordsHor]
AS 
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
WHERE (zMaster = 1) AND (zConfirmed = 1)
GO
/****** Object:  View [dbo].[webGMR_Report_zSubordinateHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_Report_zSubordinateHor]
AS 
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
      ,[zSubordinateTo]
      ,[zDuplicateTo]
      ,[zID]
      ,[Attribute01]
      ,[zAttribute01]
      ,[Attribute02]
      ,[zAttribute02]
      ,[Attribute03]
      ,[zAttribute03]
      ,[Attribute04]
      ,[zAttribute04]
      ,[Attribute05]
      ,[zAttribute05]
      ,[Attribute06]
      ,[zAttribute06]
      ,[Attribute07]
      ,[zAttribute07]
      ,[Attribute08]
      ,[zAttribute08]
      ,[Attribute09]
      ,[zAttribute09]
      ,[Attribute10]
      ,[zAttribute10]
      ,[Attribute11]
      ,[zAttribute11]
      ,[Attribute12]
      ,[zAttribute12]
      ,[Attribute13]
      ,[zAttribute13]
      ,[Attribute14]
      ,[zAttribute14]
      ,[Attribute15]
      ,[zAttribute15]
      ,[Attribute16]
      ,[zAttribute16]
      ,[Attribute17]
      ,[zAttribute17]
      ,[Attribute18]
      ,[zAttribute18]
      ,[Attribute19]
      ,[zAttribute19]
      ,[Attribute20]
      ,[zAttribute20]
	  ,[Attribute21]
      ,[zAttribute21]
      ,[Attribute22]
      ,[zAttribute22]
      ,[Attribute23]
      ,[zAttribute23]
      ,[Attribute24]
      ,[zAttribute24]
      ,[Attribute25]
      ,[zAttribute25]
      ,[Attribute26]
      ,[zAttribute26]
      ,[Attribute27]
      ,[zAttribute27]
      ,[Attribute28]
      ,[zAttribute28]
      ,[Attribute29]
      ,[zAttribute29]
      ,[Attribute30]
      ,[zAttribute30]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[ASSOCIATION_GROUP_RANK]
      ,[ASSOCIATION_GROUP_SCORE]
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
      ,[AddedBy]
      ,[AddedOn]
      ,[AddedVia]
      ,[ChangedBy]
      ,[ChangedOn]
      ,[ChangedVia]
  FROM [WRKMATCHREVIEW].[dbo].[ztGMR]
WHERE (zSubordinate = 1) AND (zConfirmed = 1)
GO
/****** Object:  View [dbo].[webGMR_SecurityDefinitionValueList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_SecurityDefinitionValueList]
AS
SELECT DISTINCT zCheckWithinGroup, SecurityDefinitionValue FROM xtGMR_SecurityRoles
WHERE SecurityDefinitionValue not like '%,%'
UNION
SELECT DISTINCT zCheckWithinGroup, 'All' AS SecurityDefinitionValue FROM xtGMR_SecurityRoles
GO
/****** Object:  View [dbo].[webGMR_SecurityRolesHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_SecurityRolesHor]
AS
SELECT xtGMR_SecurityRoles.[zCheckWithinGroup]
	  ,xtGMR_SecurityRoles.[SecurityRoleName]
	  ,xtGMR_SecurityRoles.[Description]
      ,xtGMR_SecurityRoles.[zActive]
      ,xtGMR_SecurityRoles.[SecurityDefinitionValue]
      ,xtGMR_SecurityRoles.[zComment]
	  ,NULL AS Activate
	  ,NULL AS Deactivate
	  ,NULL AS ExecuteSecurityRoleInsert
	  ,NULL AS AssignUsersAutomatically
	  ,COUNT(UserID) AS UserCount
  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_SecurityRoles]
  LEFT OUTER JOIN [WRKMATCHREVIEW].[dbo].[xtGMR_SecurityRolesUser]
  ON xtGMR_SecurityRoles.zCheckWithinGroup = xtGMR_SecurityRolesUser.zCheckWithinGroup
 AND xtGMR_SecurityRoles.SecurityRoleName = xtGMR_SecurityRolesUser.SecurityRoleName

 GROUP BY
 xtGMR_SecurityRoles.[zCheckWithinGroup]
	  ,xtGMR_SecurityRoles.[SecurityRoleName]
	  ,xtGMR_SecurityRoles.[Description]
      ,xtGMR_SecurityRoles.[zActive]
      ,xtGMR_SecurityRoles.[SecurityDefinitionValue]
      ,xtGMR_SecurityRoles.[zComment]
GO
/****** Object:  View [dbo].[webGMR_SecurityRolesUserAssignmentHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_SecurityRolesUserAssignmentHor]
AS
SELECT zCheckWithinGroup, UserID, UserEmail, [Value], [Add], [Remove], NULL AS ExecuteAssignment FROM xtGMR_SecurityRolesUserAssignment
GO
/****** Object:  View [dbo].[webGMR_SecurityRolesUserPcv]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_SecurityRolesUserPcv]
AS
SELECT zCheckWithinGroup, SecurityRoleName,
CASE WHEN SecurityRoleName like '%Cluster%' THEN 2 ELSE 1 END  as IsReviewer, 
CASE WHEN SecurityRoleName like '%Cluster%' THEN 2 ELSE 1 END  as IsApprover
FROM xtGMR_SecurityRoles
GO
/****** Object:  View [dbo].[webGMR_Selection_BPDD_MasterSystem_zID_UpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webGMR_Selection_BPDD_MasterSystem_zID_UpdSel]
AS

-- Author:		John Furzeman
-- Date:		21 Nov 2025
-- Description:	Identify records with wrong zID after loaded records have been moved to be subordinates of S/4 BP

SELECT ztGMR.zCheckWithinGroup
      ,CONCAT (ztGMR.zSource, '_', ztGMR.Number) as RecordID
	  ,ztGMR.zSubordinateTo
	  ,s.zSubordinateTo as zSubordinateToNew
	  ,ztGMR.zID
	  ,s.zID as zIDNew
FROM ztGMR
-- compare zID with that of its master record 
INNER JOIN ztGMR s ON s.zCheckWithinGroup = ztGMR.zCheckWithinGroup and CONCAT(s.zSource,'_',s.Number) = ztGMR.zID
WHERE isnull(s.zID,'') <> isnull(ztGMR.zID,'')
AND ztGMR.zReviewType = 'BPDD' 
GO
/****** Object:  View [dbo].[webGMR_Selection_ColumnMappingList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_Selection_ColumnMappingList]
AS
/* - Trying to import it into SKP 20230425
  SELECT [ID],
         [DataBaseName],
         [TableName],
         [ColumnName]
  FROM   [WRKMATCHREVIEW].[dbo].[ztGMR_Selection_ColumnMappingList] 
*/

SELECT   'Test' [ID],
         'Test' [DataBaseName],
         'Test' [TableName],
         'Test' [ColumnName]

GO
/****** Object:  View [dbo].[webGMR_Selection_NoGroupFilledVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_NoGroupFilledVal]
AS
SELECT zCheckWithinGroup 
FROM xtGMR_Selection
WHERE ISNULL(GROUP_NUMBER01, '') = ''
AND ISNULL(GROUP_NUMBER02, '') = ''
AND ISNULL(GROUP_NUMBER03, '') = ''
AND ISNULL(GROUP_NUMBER04, '') = ''
AND ISNULL(GROUP_NUMBER05, '') = ''
AND ISNULL(GROUP_NUMBER06, '') = ''
GO
/****** Object:  View [dbo].[webGMR_Selection_NoMatchResultDatabaseTableSelectedVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_NoMatchResultDatabaseTableSelectedVal]
AS
SELECT zCheckWithinGroup 
FROM xtGMR_Selection
WHERE ISNULL(zMatchResultDatabase, '') = '' OR ISNULL(zMatchResultTable, '') = ''
GO
/****** Object:  View [dbo].[webGMR_Selection_zComparezCheckWithinGroupNotFilledVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_zComparezCheckWithinGroupNotFilledVal]
AS
SELECT zCheckWithinGroup 
FROM xtGMR_Selection
WHERE zRunProcess = 'Delta' AND ISNULL(zComparezCheckWithinGroup, '') = ''
GO
/****** Object:  View [dbo].[webGMR_Selection_zNewCheckWithinGroupAlreadyExistingVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_zNewCheckWithinGroupAlreadyExistingVal]
AS
SELECT xtGMR_Selection.zCheckWithinGroup 
FROM xtGMR_Selection
INNER JOIN xtGMR_Selection AS b
ON xtGMR_Selection.zNewzCheckWithinGroup = b.zCheckWithinGroup
WHERE xtGMR_Selection.zRunProcess = 'Delta'
GO
/****** Object:  View [dbo].[webGMR_Selection_zNewzCheckWithinGroupNotFilledVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_zNewzCheckWithinGroupNotFilledVal]
AS
SELECT zCheckWithinGroup 
FROM xtGMR_Selection
WHERE zRunProcess = 'Delta' AND NewzCheckWithinGroupNeeded = 1 AND ISNULL(zNewzCheckWithinGroup, '') = ''
GO
/****** Object:  View [dbo].[webGMR_Selection_zNewzCheckWithinNeededNotFilledVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_Selection_zNewzCheckWithinNeededNotFilledVal]
AS
SELECT zCheckWithinGroup 
FROM xtGMR_Selection
WHERE zRunProcess = 'Delta' AND ISNULL(zNewzCheckWithinGroup, '') <> '' AND ISNULL(NewzCheckWithinGroupNeeded, 0) = 0 
GO
/****** Object:  View [dbo].[webGMR_SelectionPcv]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE   VIEW [dbo].[webGMR_SelectionPcv]
AS
SELECT zCheckWithinGroup
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputBankDetail
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputCompanyCode
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputPurchNSalesOrg
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputTaxNumbers
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputPartnerFunctions
,CASE WHEN zReviewType IN ('BPCO', 'BPDD', 'CUST', 'SUPP') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputContactPersons
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_General
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_Description
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_EAN
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_UoM
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_Valuation
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_Plants
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_PIR
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_PurchasingDocument
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_PurchasingSourceList
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_SalesOrder
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_BOMComponent
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_MaterialToBOMLink
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_POText
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_StorageLocation
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_ClassificationData
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_GlobalAttributes
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_ClassificationDMC
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_SourceList
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_QIR
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_InspectionLot
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_QMNotification
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_RecipeBOMAllocation
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_InspectionPlan
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_Contract
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlzMatchReviewInputMM_Scoring
FROM xtGMR_Selection
GO
/****** Object:  View [dbo].[webGMR_SelectionProcessDetailHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[webGMR_SelectionProcessDetailHor]
AS
SELECT 
boaStatus
,zCheckWithinGroup
,Comment
,zMatchResultDatabase
,zMatchResultTable
,zMatchReviewInputDatabase
,zMatchReviewInputTable
,zRunProcess
,zComparezCheckWithinGroup
,NewzCheckWithinGroupNeeded
,zNewzCheckWithinGroup
,AutoConfirmation
,AutoIdentification
,ExecutionComment
,ExecutedOn
,ExecutedBy
,NULL AS ExecuteInitialInsert
,NULL AS ExecuteDeltaInsert
FROM xtGMR_Selection
GO
/****** Object:  View [dbo].[webGMR_SelectionProcessDetailVer]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_SelectionProcessDetailVer]
AS
SELECT 
zCheckWithinGroup
,Comment
,NULL AS MatchResultDetails
,zMatchResultDatabase
,zMatchResultTable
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
,NULL AS MatchReviewInputDetails
,zMatchReviewInputDatabase
,zMatchReviewInputTable
,zInputNumber
,zInputzNumber
,zInputAttribute01
,zInputAttribute02
,zInputAttribute03
,zInputAttribute04
,zInputAttribute05
,zInputAttribute06
,zInputAttribute07
,zInputAttribute08
,zInputAttribute09
,zInputAttribute10
,zInputAttribute11
,zInputAttribute12
,zInputAttribute13
,zInputAttribute14
,zInputAttribute15
,zInputAttribute16
,zInputAttribute17
,zInputAttribute18
,zInputAttribute19
,zInputAttribute20
,zInputAttribute21
,zInputAttribute22
,zInputAttribute23
,zInputAttribute24
,zInputAttribute25
,zInputAttribute26
,zInputAttribute27
,zInputAttribute28
,zInputAttribute29
,zInputAttribute30
,NULL AS MatchReviewInputContext
,zMatchReviewInputBankDetail
,zMatchReviewInputCompanyCode
,zMatchReviewInputPurchNSalesOrg
,zMatchReviewInputTaxNumbers
,zMatchReviewInputMM_Description
,zMatchReviewInputMM_EAN
,zMatchReviewInputMM_UoM
,zMatchReviewInputMM_Valuation
,zMatchReviewInputMM_Plants
,zMatchReviewInputMM_PIR
,zMatchReviewInputMM_PurchasingDocument
,zMatchReviewInputMM_PurchasingSourceList
,zMatchReviewInputMM_SalesOrder
,zMatchReviewInputMM_BOMComponent
,zMatchReviewInputMM_MaterialToBOMLink
,zMatchReviewInputMM_POText
,zMatchReviewInputMM_StorageLocation
,NULL AS HierarchyLevels
,zHierarchyLevel01Comment
,zHierarchyLevel01Database
,zHierarchyLevel01Table
,zHierarchyLevel02Comment
,zHierarchyLevel02Database
,zHierarchyLevel02Table
,zHierarchyLevel03Comment
,zHierarchyLevel03Database
,zHierarchyLevel03Table
,zHierarchyLevel04Comment
,zHierarchyLevel04Database
,zHierarchyLevel04Table
FROM xtGMR_Selection
GO
/****** Object:  View [dbo].[webGMR_SingleRecordsDcv]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMR_SingleRecordsDcv]
AS
SELECT dbo.ztGMR_SingleRecords.zCheckWithinGroup, dbo.ztGMR_SingleRecords.zSource, dbo.ztGMR_SingleRecords.Number, 
zMoveRecordToGroup, 
CASE WHEN dbo.ztGMR_SingleRecords.zMoveRecordToGroup IS NOT NULL THEN 1 ELSE 0 END AS [Move]
FROM            dbo.ztGMR_SingleRecords
WHERE  ( ASSOCIATION_GROUP_NUMBER IS NULL
            OR ASSOCIATION_GROUP_NUMBER = 0 )
         AND ( zSplit = 0 )
GO
/****** Object:  View [dbo].[webGMR_UndoAssignedTo_FillInNameDateUpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_UndoAssignedTo_FillInNameDateUpdSel]
AS
SELECT zSource, zCheckWithinGroup, zSystem, zAssignedTo, zAssignedToOn, NULL AS zAssignedToNew, NULL AS zAssignedToOnNew, ZASSOCIATION_GROUP_NUMBER
FROM dbo.ztGMR
WHERE (zAssignedTo IS NOT NULL)
GO
/****** Object:  View [dbo].[webGMR_XrefHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webGMR_XrefHor]
AS
SELECT [zCheckWithinGroup]
      ,[zSource]
      ,[zSystem]
      ,[zType]
      ,[zReviewType]
      ,[Number]
      ,[zNumber]
      ,[zMaster]
      ,[zSubordinate]
      ,[zLeadSubordinate]
      ,[zSubordinateTo]
      ,[zDuplicate]
      ,[zDuplicateTo]
      ,[ID]
      ,[ASSOCIATION_GROUP_NUMBER]
      ,[ZASSOCIATION_GROUP_NUMBER]
      ,[zDoubleCheck]
      ,[zReadyForReview]
      ,[zConfirmed]
      ,[FlagAttribute01]
      ,[zAttribute01]
      ,[FlagAttribute02]
      ,[zAttribute02]
      ,[FlagAttribute03]
      ,[zAttribute03]
      ,[FlagAttribute04]
      ,[zAttribute04]
      ,[FlagAttribute05]
      ,[zAttribute05]
      ,[FlagAttribute06]
      ,[zAttribute06]
      ,[FlagAttribute07]
      ,[zAttribute07]
      ,[FlagAttribute08]
      ,[zAttribute08]
      ,[FlagAttribute09]
      ,[zAttribute09]
      ,[FlagAttribute10]
      ,[zAttribute10]
      ,[FlagAttribute11]
      ,[zAttribute11]
      ,[FlagAttribute12]
      ,[zAttribute12]
      ,[FlagAttribute13]
      ,[zAttribute13]
      ,[FlagAttribute14]
      ,[zAttribute14]
      ,[FlagAttribute15]
      ,[zAttribute15]
      ,[FlagAttribute16]
      ,[zAttribute16]
      ,[FlagAttribute17]
      ,[zAttribute17]
      ,[FlagAttribute18]
      ,[zAttribute18]
      ,[FlagAttribute19]
      ,[zAttribute19]
      ,[FlagAttribute20]
      ,[zAttribute20]
      ,[FlagAttribute21]
      ,[zAttribute21]
      ,[FlagAttribute22]
      ,[zAttribute22]
      ,[FlagAttribute23]
      ,[zAttribute23]
      ,[FlagAttribute24]
      ,[zAttribute24]
      ,[FlagAttribute25]
      ,[zAttribute25]
      ,[FlagAttribute26]
      ,[zAttribute26]
      ,[FlagAttribute27]
      ,[zAttribute27]
      ,[FlagAttribute28]
      ,[zAttribute28]
      ,[FlagAttribute29]
      ,[zAttribute29]
      ,[FlagAttribute30]
      ,[zAttribute30]
  FROM [WRKMATCHREVIEW].[dbo].[xtGMR_XREF]
GO
/****** Object:  View [dbo].[webGMR_zCheckWithinGroupList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zCheckWithinGroupList]
AS
SELECT zCheckWithinGroup, CONVERT(NVARCHAR(50), zCheckWithinGroup ) + ' - ' + Comment AS FriendlyField FROM xtGMR_Selection
GO
/****** Object:  View [dbo].[webGMR_zDuplicate_zDuplicateToCannotBeNullVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zDuplicate_zDuplicateToCannotBeNullVal]
AS
SELECT zSource, zCheckWithinGroup, Number, zDuplicate, zDuplicateTo
FROM dbo.ztGMR
WHERE (zDuplicate = 1) AND (zDuplicateTo IS NULL)
GO
/****** Object:  View [dbo].[webGMR_zDuplicateToList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE VIEW [dbo].[webGMR_zDuplicateToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zDuplicate,
         b.zSource + N'_' + b.Number                     AS zDuplicateTo, 
         a.zASSOCIATION_GROUP_NUMBER, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
		 
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zDuplicateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zDuplicateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zDuplicateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zDuplicateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE  a.zDuplicate = 1 
  --AND a.zReadyForReview <> 1 
  --AND a.zConfirmed <> 1 
  AND a.zSplit <> 1
  --AND b.zReadyForReview <> 1 
  --AND b.zConfirmed <> 1 
  AND b.zSplit <> 1
  AND xtGMR_Selection.zFreeze = 0
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1) 
GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute01Hor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zGroupAttribute01Hor]
AS

SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR_zGroupAttribute01.zGroupAttribute01, ztGMR_zGroupAttribute01.zDescription
FROM ztGMR_zGroupAttribute01
INNER JOIN ztGMR
ON ztGMR.zCheckWithinGroup = ztGMR_zGroupAttribute01.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute01List]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zGroupAttribute01List]
AS 
SELECT zCheckWithinGroup, zGroupAttribute01, zDescription
FROM ztGMR_zGroupAttribute01
GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute02Hor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute02Hor]
AS

SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR_zGroupAttribute02.zGroupAttribute02, ztGMR_zGroupAttribute02.zDescription
FROM ztGMR_zGroupAttribute02
INNER JOIN ztGMR
ON ztGMR.zCheckWithinGroup = ztGMR_zGroupAttribute02.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute02List]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute02List]
AS 
SELECT zCheckWithinGroup, zGroupAttribute02, zDescription
FROM ztGMR_zGroupAttribute02
GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute03Hor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create VIEW [dbo].[webGMR_zGroupAttribute03Hor]
AS

SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR_zGroupAttribute03.zGroupAttribute03, ztGMR_zGroupAttribute03.zDescription
FROM ztGMR_zGroupAttribute03
INNER JOIN ztGMR
ON ztGMR.zCheckWithinGroup = ztGMR_zGroupAttribute03.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute03List]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute03List]
AS 
SELECT zCheckWithinGroup, zGroupAttribute03, zDescription
FROM ztGMR_zGroupAttribute03
GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute04Hor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create VIEW [dbo].[webGMR_zGroupAttribute04Hor]
AS

SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR_zGroupAttribute04.zGroupAttribute04, ztGMR_zGroupAttribute04.zDescription
FROM ztGMR_zGroupAttribute04
INNER JOIN ztGMR
ON ztGMR.zCheckWithinGroup = ztGMR_zGroupAttribute04.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute04List]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute04List]
AS 
SELECT zCheckWithinGroup, zGroupAttribute04, zDescription
FROM ztGMR_zGroupAttribute04
GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute05Hor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute05Hor]
AS

SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR_zGroupAttribute05.zGroupAttribute05, ztGMR_zGroupAttribute05.zDescription
FROM ztGMR_zGroupAttribute05
INNER JOIN ztGMR
ON ztGMR.zCheckWithinGroup = ztGMR_zGroupAttribute05.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webGMR_zGroupAttribute05List]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create VIEW [dbo].[webGMR_zGroupAttribute05List]
AS 
SELECT zCheckWithinGroup, zGroupAttribute05, zDescription
FROM ztGMR_zGroupAttribute05
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel01UpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[webGMR_zHierarchyLevel01UpdSel]
AS

-- Author:		John Furzeman
-- Amend Date:	2 Sep 2025
-- Description: Exclude View Only System and Master System (i.e. target) in CountOfSystems

SELECT 
 ztGMR.zCheckWithinGroup
,ztGMR.zASSOCIATION_GROUP_NUMBER
,ztGMR.zSource
,ztGMR.Number
,ztGMR.zHierarchyLevel01
,CASE WHEN CountView.CountOfSystems > 1 THEN 'global' ELSE 'local' END AS zHierarchyLevel01New
FROM ztGMR
INNER JOIN
	/*count of how many systems are in one group*/
	(SELECT ztGMR.zCheckWithinGroup,ZASSOCIATION_GROUP_NUMBER, COUNT(DISTINCT ztGMR.zSystem)  AS CountOfSystems
	FROM ztGMR
	INNER JOIN xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR.zCheckWithinGroup 
	WHERE ZASSOCIATION_GROUP_NUMBER > 0 
	  AND ztGMR.zSystem <> isnull(xtGMR_Selection.zMasterSystem,'')
	  AND ztGMR.zSystem <> isnull(xtGMR_Selection.zViewOnlySystem,'')
	GROUP BY ztGMR.zCheckWithinGroup, ZASSOCIATION_GROUP_NUMBER) AS CountView
ON ztGMR.zCheckWithinGroup = CountView.zCheckWithinGroup
AND ztGMR.zASSOCIATION_GROUP_NUMBER = CountView.zASSOCIATION_GROUP_NUMBER
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel02Sec]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zHierarchyLevel02Sec]
AS
  SELECT DISTINCT zHierarchyLevel02
  FROM   dbo.ztGMR
  WHERE  zHierarchyLevel02 IS NOT NULL 
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel02UpdSel005]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE   VIEW [dbo].[webGMR_zHierarchyLevel02UpdSel005]
AS
			    /*Select to get all the ones that have no ValueType*/
			    /*a takes all defined records and links it to the ztGMR table to know which records belong to which ReviewerGroup for each zASSOCIATION_GROUP_NUMBER*/
				SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR.zASSOCIATION_GROUP_NUMBER, ztGMR.zSource, ztGMR.zType, ztGMR.Number, ztHierarchyPriority.Organisation, --zHierarchyLevel02,
				--CASE WHEN ztHierarchyPriority.[Priority] IS NULL THEN '...' ELSE ValueConsolidation END AS ValueConsolidation, 
				REPLACE(ztHierarchyPriority.ReviewerGroup, ' ', '') AS ValueConsolidation,
				--CASE WHEN ztHierarchyPriority.[GroupPriority] IS NULL THEN 99999 ELSE ztHierarchyPriority.[GroupPriority] END AS [GroupPriority]
				CASE WHEN ztHierarchyPriority.[Priority] IS NULL THEN 99999 ELSE ztHierarchyPriority.[Priority] END AS [Priority], ztHierarchyPriority.GroupPriority
				FROM ztGMR
				INNER JOIN WRKMATCHREVIEW.dbo.ztHierarchyPriority
				ON ztHierarchyPriority.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				--AND ztHierarchyPriority.Organisation = REPLACE(ztClusterRecords.ReviewerGroup, ' ', '')
				--AND ztHierarchyPriority.zSystem = ztClusterRecords.SystemID
				--AND ztHierarchyPriority.zType = ztClusterRecords.RecordType
				--AND ztHierarchyPriority.[Value] = ztClusterRecords.Market
				AND ISNULL(ztHierarchyPriority.ValueType, '') IN ('-', '')
				AND ztHierarchyPriority.zActive = 1

				UNION 



				 /*Select to get all the ones that are ValueType RecordList*/
			    /*a takes all defined records and links it to the ztGMR table to know which records belong to which ReviewerGroup for each zASSOCIATION_GROUP_NUMBER*/
				SELECT DISTINCT ztGMR.zCheckWithinGroup, ztGMR.zASSOCIATION_GROUP_NUMBER, ztGMR.zSource, ztGMR.zType, ztGMR.Number, ztHierarchyPriority.Organisation, --zHierarchyLevel02,
				--CASE WHEN ztHierarchyPriority.[Priority] IS NULL THEN '...' ELSE ValueConsolidation END AS ValueConsolidation, 
				REPLACE(ztHierarchyPriority.ReviewerGroup, ' ', '') AS ValueConsolidation,
				--CASE WHEN ztHierarchyPriority.[GroupPriority] IS NULL THEN 99999 ELSE ztHierarchyPriority.[GroupPriority] END AS [GroupPriority]
				CASE WHEN ztHierarchyPriority.[Priority] IS NULL THEN 99999 ELSE ztHierarchyPriority.[Priority] END AS [Priority], ztHierarchyPriority.GroupPriority
				FROM ztGMR 
				--inner join xtGMR_DMC_ESMCriticalMaterials
				--on ztGMR.Number = xtGMR_DMC_ESMCriticalMaterials.MaterialNumber
				--AND ztGMR.zSystem = xtGMR_DMC_ESMCriticalMaterials.zSystem
				INNER JOIN WRKMATCHREVIEW.dbo.ztHierarchyPriority
				ON ztHierarchyPriority.zCheckWithinGroup = ztGMR.zCheckWithinGroup
				--AND ztHierarchyPriority.zSystem = xtGMR_DMC_ESMCriticalMaterials.zSystem
				AND ztHierarchyPriority.ValueType = 'RecordList'
				AND ztHierarchyPriority.zActive = 1
				WHERE ZASSOCIATION_GROUP_NUMBER > 0
				
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel03UpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE   VIEW [dbo].[webGMR_zHierarchyLevel03UpdSel]
AS
SELECT b.zCheckWithinGroup, b.ZASSOCIATION_GROUP_NUMBER, b.zSource, b.Number, b.zHierarchyLevel03, c.zHierarchyLevel03New
FROM ztGMR AS b
LEFT OUTER JOIN (
Select a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER,
MAX(KNB1_LFB1_BUKRS) AS zHierarchyLevel03New
FROM ztGMR AS a
INNER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_CompanyCode
ON  a.zCheckWithinGroup = ztGMR_Appendix_CompanyCode.zCheckWithinGroup
AND a.zSource = ztGMR_Appendix_CompanyCode.zSource
AND a.Number = ztGMR_Appendix_CompanyCode.Number
WHERE ZASSOCIATION_GROUP_NUMBER > 0
GROUP BY a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER
) AS c
ON b.zCheckWithinGroup = c.zCheckWithinGroup AND b.ZASSOCIATION_GROUP_NUMBER = c.ZASSOCIATION_GROUP_NUMBER
WHERE b.ZASSOCIATION_GROUP_NUMBER > 0
GO
/****** Object:  View [dbo].[webGMR_zHierarchyLevel04UpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE   VIEW [dbo].[webGMR_zHierarchyLevel04UpdSel]
AS
SELECT b.zCheckWithinGroup, b.ZASSOCIATION_GROUP_NUMBER, b.zSource, b.Number, b.zHierarchyLevel04, c.zHierarchyLevel04New
FROM ztGMR AS b
LEFT OUTER JOIN (
Select a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER,
MIN(KNB1_LFB1_BUKRS) AS zHierarchyLevel04New
FROM ztGMR AS a
INNER JOIN WRKMATCHREVIEW.dbo.ztGMR_Appendix_CompanyCode
ON  a.zCheckWithinGroup = ztGMR_Appendix_CompanyCode.zCheckWithinGroup
AND a.zSource = ztGMR_Appendix_CompanyCode.zSource
AND a.Number = ztGMR_Appendix_CompanyCode.Number
WHERE ZASSOCIATION_GROUP_NUMBER > 0
GROUP BY a.zCheckWithinGroup, a.ZASSOCIATION_GROUP_NUMBER
) AS c
ON b.zCheckWithinGroup = c.zCheckWithinGroup AND b.ZASSOCIATION_GROUP_NUMBER = c.ZASSOCIATION_GROUP_NUMBER
WHERE c.ZASSOCIATION_GROUP_NUMBER > 0
GO
/****** Object:  View [dbo].[webGMR_zLeadSubordinateNotUniqueVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zLeadSubordinateNotUniqueVal]
AS
SELECT ztGMR.zCheckWithinGroup, ztGMR.zID, ztGMR.zLeadSubordinate, COUNT(*) AS [Count]
FROM ztGMR
INNER JOIN xtGMR_Selection 
ON ztGMR.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
WHERE ztGMR.zLeadSubordinate = 1
GROUP BY ztGMR.zCheckWithinGroup, ztGMR.zID, ztGMR.zLeadSubordinate
HAVING COUNT(*) > 1
GO
/****** Object:  View [dbo].[webGMR_zReviewTypeList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMR_zReviewTypeList]
AS
SELECT 'CUST' AS zReviewType, 'Customer' AS zReviewTypeFriendly
UNION
SELECT 'SUPP' AS zReviewType, 'Supplier' AS zReviewTypeFriendly
UNION
SELECT 'BPCO' AS zReviewType, 'BP Consolidation' AS zReviewTypeFriendly
UNION
SELECT 'BPDD' AS zReviewType, 'BP Deduplication' AS zReviewTypeFriendly
UNION
SELECT 'MATN' AS zReviewType, 'Material' AS zReviewTypeFriendly
UNION
SELECT 'CLAS' AS zReviewType, 'Classes' AS zReviewTypeFriendly
UNION
SELECT 'CHAR' AS zReviewType, 'Characteristics' AS zReviewTypeFriendly



GO
/****** Object:  View [dbo].[webGMR_zRunProcessList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zRunProcessList]
AS
SELECT 'Initial' AS zRunProcess
UNION ALL
SELECT 'Delta' AS zRunProcess
GO
/****** Object:  View [dbo].[webGMR_zSameInstance_zSameInstanceToCannotBeNullVal]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webGMR_zSameInstance_zSameInstanceToCannotBeNullVal]
AS
SELECT zSource, zCheckWithinGroup, Number, zSameInstance, zSameInstanceTo
FROM dbo.ztGMR
WHERE (zSameInstance = 1) AND (zSameInstanceTo IS NULL)
GO
/****** Object:  View [dbo].[webGMR_zSameInstanceToList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMR_zSameInstanceToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         a.zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zSameInstance,
         b.zSource + N'_' + b.Number                     AS zSameInstanceTo, 
         a.zASSOCIATION_GROUP_NUMBER, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
		 
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 AND a.zASSOCIATION_GROUP_NUMBER = b.zASSOCIATION_GROUP_NUMBER 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSameInstanceToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSameInstanceToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSameInstanceToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSameInstanceToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE  a.zSameInstance = 1 
  --AND a.zReadyForReview <> 1 
  --AND a.zConfirmed <> 1 
  AND a.zSplit <> 1
  --AND b.zReadyForReview <> 1 
  --AND b.zConfirmed <> 1 
  AND b.zSplit <> 1
  AND xtGMR_Selection.zFreeze = 0
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2) 
  AND (b.zMaster = 1 OR b.zSubordinate = 1 OR b.zDuplicate = 1) 
GO
/****** Object:  View [dbo].[webGMRInfoHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRInfoHor]
AS
SELECT 'Select a context view at the top to display further information.' AS Info
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_AssignedTo_FillInNameDateUpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_AssignedTo_FillInNameDateUpdSel]
AS
SELECT zCheckWithinGroup, zSource, zSystem, zAssignedTo, zAssignedToOn, GETDATE() AS zAssignedToOnNew, Number, zID
FROM dbo.ztGMR
WHERE (zAssignedTo IS NULL)
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_ReadyForReviewSetTo1UpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_ReadyForReviewSetTo1UpdSel]
AS
SELECT zCheckWithinGroup, zSource, zSystem, zReadyForReview, 1 AS zReadyForReviewNew, zReadyForReviewOn, GETDATE() AS zReadyForReviewOnNew, zRejected, 0 AS zRejectedNew, Number, zID, ASSOCIATION_GROUP_NUMBER
FROM dbo.ztGMR
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpdSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_UndoAssignedTo_FillInNameDateUpdSel]
AS
SELECT zCheckWithinGroup, zSource, zSystem, zAssignedTo, zAssignedToOn, NULL AS zAssignedToNew, NULL AS zAssignedToOnNew, Number, zID
FROM dbo.ztGMR
WHERE (zAssignedTo IS NOT NULL)
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zDuplicateToList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[webGMROverviewSplitPool_zDuplicateToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         Replace(dbo.boaGetWord(a.zSource, 1), '_', '') AS zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zDuplicate,
         b.zSource + N'_' + b.Number                     AS zDuplicateTo, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zDuplicateToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zDuplicateToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zDuplicateToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zDuplicateToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE  a.zDuplicate = 1 
  AND a.zReadyForReview <> 1 
  AND a.zConfirmed <> 1 
  AND a.zSplit = 1
  AND b.zReadyForReview <> 1 
  AND b.zConfirmed <> 1 
  AND b.zSplit = 1
  AND xtGMR_Selection.zFreeze = 0
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2) 
  AND /*(*/(b.zMaster = 1 OR b.zSubordinate = 1) --OR ( b.zMaster = 0 AND  b.zSubordinate = 0 AND  b.zDuplicate = 0)) 
GO
/****** Object:  View [dbo].[webGMROverviewSplitPool_zSameInstanceToList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMROverviewSplitPool_zSameInstanceToList]
AS
/*
List Where Clause in ADM:
zCheckWithinGroup = '#zCheckWithinGroup#' AND zSource = '#zSource#'  AND Number = '#Number#'
*/
  SELECT a.zCheckWithinGroup,
		 a.zSource, 
         Replace(dbo.boaGetWord(a.zSource, 1), '_', '') AS zSystem, 
		 a.Number, 
         a.zMaster, 
		 a.zSameInstance,
         b.zSource + N'_' + b.Number                     AS zSameInstanceTo, 
         b.Number + N' (' + b.zSource + N')'             AS Description_simple,
		 CASE zListAttribute
		 WHEN 'Attribute01' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute01
		 WHEN 'Attribute02' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute02
		 WHEN 'Attribute03' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute03
		 WHEN 'Attribute04' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute04
		 WHEN 'Attribute05' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute05
		 WHEN 'Attribute06' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute06
		 WHEN 'Attribute07' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute07
		 WHEN 'Attribute08' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute08
		 WHEN 'Attribute09' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute09
		 WHEN 'Attribute10' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute10
		 WHEN 'Attribute11' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute11
		 WHEN 'Attribute12' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute12
		 WHEN 'Attribute13' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute13
		 WHEN 'Attribute14' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute14
		 WHEN 'Attribute15' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute15
		 WHEN 'Attribute16' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute16
		 WHEN 'Attribute17' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute17
		 WHEN 'Attribute18' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute18
		 WHEN 'Attribute19' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute19
		 WHEN 'Attribute20' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute20
		 WHEN 'Attribute21' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute21
		 WHEN 'Attribute22' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute22
		 WHEN 'Attribute23' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute23
		 WHEN 'Attribute24' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute24
		 WHEN 'Attribute25' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute25
		 WHEN 'Attribute26' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute26
		 WHEN 'Attribute27' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute27
		 WHEN 'Attribute28' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute28
		 WHEN 'Attribute29' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute29
		 WHEN 'Attribute30' THEN b.Number + N' (' + b.zSource + N')' + ' - ' + b.zAttribute30
		 ELSE ''
		 END AS Description
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
			 /*20210623 CP: Flags are set in the vert. view of Flags Parameter */ 
			 AND ((zSameInstanceToSameSystemSameType = 1 AND a.zSystem = b.zSystem AND a.zType = b.zType)
			 OR (zSameInstanceToDiffSystemSameType = 1 AND a.zSystem <> b.zSystem AND a.zType = b.zType) 
			 OR (zSameInstanceToSameSystemDiffType = 1 AND a.zSystem = b.zSystem AND a.zType <> b.zType) 
			 OR (zSameInstanceToDiffSystemDiffType = 1 AND a.zSystem <> b.zSystem AND a.zType <> b.zType))
  WHERE  a.zSameInstance = 1 
  AND a.zReadyForReview <> 1 
  AND a.zConfirmed <> 1 
  AND a.zSplit = 1
  AND b.zReadyForReview <> 1 
  AND b.zConfirmed <> 1 
  AND b.zSplit = 1
  AND xtGMR_Selection.zFreeze = 0
  AND ISNULL(b.BoaStatus, 0) NOT IN (1,2) 
  AND /*(*/(b.zMaster = 1 OR b.zSubordinate = 1 OR b.zDuplicate = 1) --OR ( b.zMaster = 0 AND  b.zSubordinate = 0 AND  b.zSameInstance = 0)) 
GO
/****** Object:  View [dbo].[webGMRPcv]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO










/*CP 20251118 - boaCtlToBeValidated 2 and 3 added
 CP 20251119 - boaCtlBPRelatedCustomerOrSupplier added
*/

CREATE VIEW [dbo].[webGMRPcv]
AS
SELECT DISTINCT
 zCheckWithinGroup
,CASE WHEN zFreeze = 1 THEN 2 ELSE 1 END AS boaEdit
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzMaster
,CASE WHEN zLeadSubordinate = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzLeadSubordinate
,CASE WHEN DoubleCheckButton = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlToBeDoubleChecked
,CASE WHEN DoubleCheckButton = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlUndoDoubleCheck
,CASE WHEN SendForValidationButton = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlToBeValidated
,CASE WHEN SendForValidation2Button = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlToBeValidated2
,CASE WHEN SendForValidation3Button = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlToBeValidated3
,CASE WHEN zSubordinate = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzSubordinate
,CASE WHEN zDuplicate = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzDuplicate
,CASE WHEN zSameInstance = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzSameInstance
,CASE WHEN zSubordinate = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzSubordinateTo
,CASE WHEN zDuplicate = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzDuplicateTo
,CASE WHEN zSameInstance = 0 THEN 2 WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzSameInstanceTo

,CASE WHEN zAttribute01 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute01 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute01
,CASE WHEN zAttribute02 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute02 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute02
,CASE WHEN zAttribute03 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute03 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute03
,CASE WHEN zAttribute04 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute04 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute04
,CASE WHEN zAttribute05 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute05 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute05
,CASE WHEN zAttribute06 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute06 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute06
,CASE WHEN zAttribute07 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute07 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute07
,CASE WHEN zAttribute08 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute08 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute08
,CASE WHEN zAttribute09 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute09 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute09
,CASE WHEN zAttribute10 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute10 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute10
,CASE WHEN zAttribute11 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute11 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute11
,CASE WHEN zAttribute12 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute12 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute12
,CASE WHEN zAttribute13 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute13 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute13
,CASE WHEN zAttribute14 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute14 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute14
,CASE WHEN zAttribute15 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute15 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute15
,CASE WHEN zAttribute16 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute16 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute16
,CASE WHEN zAttribute17 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute17 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute17
,CASE WHEN zAttribute18 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute18 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute18
,CASE WHEN zAttribute19 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute19 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute19
,CASE WHEN zAttribute20 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute20 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute20
,CASE WHEN zAttribute21 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute21 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute21
,CASE WHEN zAttribute22 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute22 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute22
,CASE WHEN zAttribute23 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute23 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute23
,CASE WHEN zAttribute24 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute24 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute24
,CASE WHEN zAttribute25 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute25 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute25
,CASE WHEN zAttribute26 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute26 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute26
,CASE WHEN zAttribute27 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute27 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute27
,CASE WHEN zAttribute28 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute28 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute28
,CASE WHEN zAttribute29 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute29 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute29
,CASE WHEN zAttribute30 = 0 OR BBRFlags = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute30 = 1 AND BBRFlags = 1 THEN 1 ELSE 0 END AS boaCtlFlagAttribute30

,CASE WHEN zAttribute01 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute01 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute01
,CASE WHEN zAttribute02 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute02 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute02
,CASE WHEN zAttribute03 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute03 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute03
,CASE WHEN zAttribute04 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute04 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute04
,CASE WHEN zAttribute05 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute05 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute05
,CASE WHEN zAttribute06 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute06 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute06
,CASE WHEN zAttribute07 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute07 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute07
,CASE WHEN zAttribute08 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute08 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute08
,CASE WHEN zAttribute09 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute09 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute09
,CASE WHEN zAttribute10 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute10 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute10
,CASE WHEN zAttribute11 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute11 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute11
,CASE WHEN zAttribute12 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute12 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute12
,CASE WHEN zAttribute13 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute13 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute13
,CASE WHEN zAttribute14 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute14 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute14
,CASE WHEN zAttribute15 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute15 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute15
,CASE WHEN zAttribute16 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute16 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute16
,CASE WHEN zAttribute17 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute17 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute17
,CASE WHEN zAttribute18 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute18 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute18
,CASE WHEN zAttribute19 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute19 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute19
,CASE WHEN zAttribute20 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute20 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute20
,CASE WHEN zAttribute21 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute21 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute21
,CASE WHEN zAttribute22 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute22 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute22
,CASE WHEN zAttribute23 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute23 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute23
,CASE WHEN zAttribute24 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute24 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute24
,CASE WHEN zAttribute25 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute25 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute25
,CASE WHEN zAttribute26 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute26 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute26
,CASE WHEN zAttribute27 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute27 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute27
,CASE WHEN zAttribute28 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute28 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute28
,CASE WHEN zAttribute29 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute29 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute29
,CASE WHEN zAttribute30 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute30 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlAttribute30

,CASE WHEN zAttribute01 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute01 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute01
,CASE WHEN zAttribute02 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute02 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute02
,CASE WHEN zAttribute03 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute03 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute03
,CASE WHEN zAttribute04 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute04 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute04
,CASE WHEN zAttribute05 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute05 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute05
,CASE WHEN zAttribute06 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute06 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute06
,CASE WHEN zAttribute07 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute07 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute07
,CASE WHEN zAttribute08 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute08 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute08
,CASE WHEN zAttribute09 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute09 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute09
,CASE WHEN zAttribute10 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute10 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute10
,CASE WHEN zAttribute11 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute11 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute11
,CASE WHEN zAttribute12 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute12 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute12
,CASE WHEN zAttribute13 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute13 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute13
,CASE WHEN zAttribute14 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute14 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute14
,CASE WHEN zAttribute15 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute15 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute15
,CASE WHEN zAttribute16 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute16 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute16
,CASE WHEN zAttribute17 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute17 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute17
,CASE WHEN zAttribute18 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute18 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute18
,CASE WHEN zAttribute19 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute19 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute19
,CASE WHEN zAttribute20 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute20 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute20
,CASE WHEN zAttribute21 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute21 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute21
,CASE WHEN zAttribute22 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute22 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute22
,CASE WHEN zAttribute23 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute23 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute23
,CASE WHEN zAttribute24 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute24 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute24
,CASE WHEN zAttribute25 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute25 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute25
,CASE WHEN zAttribute26 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute26 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute26
,CASE WHEN zAttribute27 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute27 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute27
,CASE WHEN zAttribute28 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute28 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute28
,CASE WHEN zAttribute29 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute29 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute29
,CASE WHEN zAttribute30 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zAttribute30 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzAttribute30

,CASE WHEN zGroupAttribute01 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zGroupAttribute01 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzGroupAttribute01
,CASE WHEN zGroupAttribute02 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zGroupAttribute02 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzGroupAttribute02
,CASE WHEN zGroupAttribute03 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zGroupAttribute03 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzGroupAttribute03
,CASE WHEN zGroupAttribute04 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zGroupAttribute04 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzGroupAttribute04
,CASE WHEN zGroupAttribute05 = 0 THEN 2 WHEN zFreeze = 1 THEN 0 WHEN zGroupAttribute05 = 1 AND FieldsEditable = 1 THEN 1 ELSE 0 END AS boaCtlzGroupAttribute05


-- JFu 21 Aug 2025 - no need to show when frozen
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER01, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER01
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE01 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE01
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER01, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE01
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER02, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER02
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE02 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE02
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER02, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE02
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER03, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER03
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE03 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE03
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER03, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE03
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER04, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER04
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE04 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE04
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER04, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE04
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER05, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER05
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE05 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE05
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER05, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE05
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER06, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER06
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE06 , '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE06
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER06, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE06
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER07, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER07
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE07	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE07
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER07, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE07
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER08, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER08
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE08	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE08
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER08, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE08
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER09, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER09
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE09	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE09
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER09, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE09
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER10, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER10
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE10	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE10
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER10, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE10
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER11, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER11
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE11	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE11
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER11, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE11
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER12, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER12
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE12	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE12
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER12, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE12
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER13, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER13
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE13	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE13
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER13, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE13
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER14, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER14
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE14	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE14
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER14, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE14
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER15, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER15
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE15	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE15
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER15, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE15
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER16, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER16
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE16	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE16
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER16, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE16
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER17, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER17
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE17	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE17
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER17, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE17
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER18, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER18
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE18	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE18
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER18, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE18
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER19, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER19
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE19	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE19
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER19, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE19
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_NUMBER20, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_NUMBER20
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ISNULL(GROUP_SCORE20	, '') = '' THEN 2 ELSE 0 END AS boaCtlGROUP_SCORE20
,CASE /*WHEN zFreeze = 1 THEN 0*/ WHEN ShowMatchValues = 0 OR ISNULL(GROUP_NUMBER20, '') = '' THEN 2 ELSE 0 END AS boaCtlMATCH_VALUE20


,CASE WHEN zFreeze = 1 THEN 0 WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlSubmitForReview
,CASE WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlzReadyForReview
,CASE WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlzReadyForReviewOn
,CASE WHEN SubmitForReviewButton = 0 THEN 2 ELSE 1 END AS boaCtlReadyForReview
,CASE WHEN AutoConfirmationButton = 0 THEN 2 ELSE 1 END AS boaCtlAutoConfirmedGroups
,CASE WHEN zFreeze = 1 THEN 0 WHEN SplitPoolButton = 0 THEN 2 ELSE 1 END AS boaCtlSplit
,CASE WHEN zFreeze = 1 THEN 0 WHEN SplitPoolButton = 0 THEN 2 ELSE 1 END AS boaCtlSplitPool
,CASE WHEN zFreeze = 1 THEN 0 WHEN SplitPoolButton = 0 THEN 2 ELSE 1 END AS boaCtlAddToSplitPool
/*,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlSplit*/
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlUndoSplit
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlMove
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlAssignToMe
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlConfirm
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlReject
,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlUndoAssignment
--,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzReviewComment
--,CASE WHEN zFreeze = 1 THEN 0 ELSE 1 END AS boaCtlzComments

/*START: Cust / Ven / BP Dedup / Consolidation*/
,CASE WHEN zReviewType IN ('BPCO', 'BPDD') THEN 1 ELSE 2 END AS boaCtlzType
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputCompanyCode is not null THEN 1 ELSE 2 END AS boaCtlCompanyCodeDetails
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputTaxNumbers is not null THEN 1 ELSE 2 END AS boaCtlTaxNumbers
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputPurchNSalesOrg is not null THEN 1 ELSE 2 END AS boaCtlPurchasingSalesOrganizationDetails
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputPartnerFunctions is not null THEN 1 ELSE 2 END AS boaCtlPartnerFunctions
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputBankDetail is not null THEN 1 ELSE 2 END AS boaCtlBankDetails
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputContactPersons is not null THEN 1 ELSE 2 END AS boaCtlContactPersons
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputTelephone is not null THEN 1 ELSE 2 END AS boaCtlTelephone
--Email Address was added on Feb 16 2026 by Sneha 
,CASE WHEN zReviewType IN ('CUST', 'SUPP', 'BPCO', 'BPDD') AND zMatchReviewInputEmailAddress is not null THEN 1 ELSE 2 END AS boaCtlEmailAddress

/*END: Cust / Ven / BP Dedup / Consolidation*/

/*START: BP Dedup*/
,CASE WHEN zReviewType IN ('BPDD') THEN 1 ELSE 2 END AS boaCtlzNumber
,CASE WHEN zReviewType IN ('BPDD') THEN 1 ELSE 2 END AS boaCtlBPRelatedCustomerOrSupplier
/*END: BP Dedup*/

/*START: Material Deduplication*/
/* JFu 31 July 2025 - add condition that input view name has been specified 
   Note: inconsistencies between appendices on xtGMR_Selection table, WebGMRHor/webGMRPcv views and Process Details page
   - table and page have Storage Location that is not in views
   - views have Contract Details, but no column on table or field on page to specify input context
*/
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_General is not null THEN 1 ELSE 2 END AS boaCtlGeneralDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_Description is not null THEN 1 ELSE 2 END AS boaCtlDescriptionsDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_UoM is not null THEN 1 ELSE 2 END AS boaCtlUnitOfMeasureDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_EAN is not null THEN 1 ELSE 2 END AS boaCtlEANDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_Plants is not null THEN 1 ELSE 2 END AS boaCtlPlantDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_StorageLocation is not null THEN 1 ELSE 2 END AS boaCtlStorageLocationDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_Valuation is not null THEN 1 ELSE 2 END AS boaCtlValuationDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_POText is not null THEN 1 ELSE 2 END AS boaCtlPOTextDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_PIR is not null THEN 1 ELSE 2 END AS boaCtlPIRDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_PurchasingSourceList is not null THEN 1 ELSE 2 END AS boaCtlPurchasingSourceListDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_BOMComponent is not null THEN 1 ELSE 2 END AS boaCtlBOMComponentDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_PurchasingDocument is not null THEN 1 ELSE 2 END AS boaCtlPurchaseOrderDetails
,CASE WHEN zReviewType IN ('MATN') THEN 1 ELSE 2 END AS boaCtlContractDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_SalesOrder is not null THEN 1 ELSE 2 END AS boaCtlSalesOrderDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_MaterialToBOMLink is not null THEN 1 ELSE 2 END AS boaCtlMaterialToBOMLinkDetails

,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_RecipeBOMAllocation is not null THEN 1 ELSE 2 END AS boaCtlRecipeBOMAllocationDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_InspectionPlan is not null THEN 1 ELSE 2 END AS boaCtlInspectionPlanDetails

-- JF 9 Sep 2025 New controls for AZ
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_GlobalAttributes is not null THEN 1 ELSE 2 END AS boaCtlGlobalAttributeDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_ClassificationData is not null THEN 1 ELSE 2 END AS boaCtlClassificationDataDetails


-- DM 11 Nov 2025 Additional DMC controls
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_ClassificationDMC IS NOT NULL THEN 1 ELSE 2 END AS boaCtlDMCClassificationDataDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_SourceList IS NOT NULL THEN 1 ELSE 2 END AS boaCtlSourceListDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_QIR IS NOT NULL THEN 1 ELSE 2 END AS boaCtlQIRDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_InspectionLot IS NOT NULL THEN 1 ELSE 2 END AS boaCtlInspectionLotDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_InspectionLot IS NOT NULL THEN 1 ELSE 2 END AS boaCtlQMNotificationDetails
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_Scoring IS NOT NULL THEN 1 ELSE 2 END AS boaCtlMaterialScoring
,CASE WHEN zReviewType IN ('MATN') AND zMatchReviewInputMM_Scoring IS NOT NULL THEN 1 ELSE 2 END AS boaCtlExternalSystems

/*END: Material Deduplication*/

-- JFu 6 Feb 2025 - Hide tax fields for material reports
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlKNAS_LFAS_STCEG
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCEG
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCD1
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCD2
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCD3
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCD4
,CASE WHEN zReviewType IN ('MATN') THEN 2 ELSE 1 END AS boaCtlSTCD5


  FROM   dbo.xtGMR_Selection 
GO
/****** Object:  View [dbo].[webGMRSearchRecordDcv]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRSearchRecordDcv] 
AS 
  SELECT dbo.ztGMR.zSource,
         dbo.ztGMR.Number,
         dbo.ztGMR.zCheckWithinGroup,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR.zSplit = 0 AND ztGMR.zASSOCIATION_GROUP_NUMBER > 0), 0)                                                    AS Groups,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR.zSplit = 1 AND ( ztGMR.zConfirmed = 0 ) AND ( ztGMR.zRejected = 0 ) AND ( ztGMR.zReadyForReview = 0 )), 0) AS SplitPool,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR.zSplit = 1 AND (( ztGMR.zConfirmed = 1 ) OR ( ztGMR.zReadyForReview = 1 ) OR ( ztGMR.zRejected = 1 ))), 0) AS SplitPoolReviewed,
         ISNULL((SELECT 1 AS Expr1 WHERE ISNULL(ztGMR.zASSOCIATION_GROUP_NUMBER, 0) = 0 AND ztGMR.zSplit = 0), 0)                                         AS SingleRecords
  FROM   dbo.ztGMR
  UNION
  SELECT dbo.ztGMR_SingleRecords.zSource,
         dbo.ztGMR_SingleRecords.Number,
         dbo.ztGMR_SingleRecords.zCheckWithinGroup,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR_SingleRecords.zSplit = 0 AND ztGMR_SingleRecords.zASSOCIATION_GROUP_NUMBER > 0), 0)                                                                                AS Groups,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR_SingleRecords.zSplit = 1 AND ( ztGMR_SingleRecords.zConfirmed = 0 ) AND ( ztGMR_SingleRecords.zRejected = 0 ) AND ( ztGMR_SingleRecords.zReadyForReview = 0 )), 0) AS SplitPool,
         ISNULL((SELECT 1 AS Expr1 WHERE ztGMR_SingleRecords.zSplit = 1 AND (( ztGMR_SingleRecords.zConfirmed = 1 ) OR ( ztGMR_SingleRecords.zReadyForReview = 1 ) OR ( ztGMR_SingleRecords.zRejected = 1 ))), 0) AS SplitPoolReviewed,
         ISNULL((SELECT 1 AS Expr1 WHERE ISNULL(ztGMR_SingleRecords.zASSOCIATION_GROUP_NUMBER, 0) = 0 AND ztGMR_SingleRecords.zSplit = 0), 0)                                                                     AS SingleRecords 
  FROM   [WRKMATCHREVIEW].[dbo].ztGMR_SingleRecords 
GO
/****** Object:  View [dbo].[webGMRSearchRecordHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRSearchRecordHor] 
AS 
  SELECT zCheckWithinGroup,
         zSystem,
         zType,
         zSource,
         zID,
         Number,
         zAttribute01,
         zAttribute02,
         zAttribute03,
         zAttribute04,
         zAttribute05,
         zAttribute06,
         zAttribute07,
         zAttribute08,
         zAttribute09,
         zAttribute10,
         zAttribute11,
         zAttribute12,
         zAttribute13,
         zAttribute14,
         zAttribute15,
         zAttribute16,
         zAttribute17,
         zAttribute18,
         zAttribute19,
         zAttribute20,
         zAttribute21,
         zAttribute22,
         zAttribute23,
         zAttribute24,
         zAttribute25,
         zAttribute26,
         zAttribute27,
         zAttribute28,
         zAttribute29,
         zAttribute30,
         ASSOCIATION_GROUP_NUMBER,
         zASSOCIATION_GROUP_NUMBER,
         zSplit,
         'CranSoft.Framework.LoopPlus' AS Groups,
         'CranSoft.Framework.LoopPlus' AS SplitPool,
         'CranSoft.Framework.LoopPlus' AS SingleRecords
  FROM   dbo.ztGMR 
  UNION
    SELECT zCheckWithinGroup,
         zSystem,
         zType,
         zSource,
         zID,
         Number,
         zAttribute01,
         zAttribute02,
         zAttribute03,
         zAttribute04,
         zAttribute05,
         zAttribute06,
         zAttribute07,
         zAttribute08,
         zAttribute09,
         zAttribute10,
         zAttribute11,
         zAttribute12,
         zAttribute13,
         zAttribute14,
         zAttribute15,
         zAttribute16,
         zAttribute17,
         zAttribute18,
         zAttribute19,
         zAttribute20,
         zAttribute21,
         zAttribute22,
         zAttribute23,
         zAttribute24,
         zAttribute25,
         zAttribute26,
         zAttribute27,
         zAttribute28,
         zAttribute29,
         zAttribute30,
         ASSOCIATION_GROUP_NUMBER,
         zASSOCIATION_GROUP_NUMBER,
         zSplit,
         'CranSoft.Framework.LoopPlus' AS Groups,
         'CranSoft.Framework.LoopPlus' AS SplitPool,
         'CranSoft.Framework.LoopPlus' AS SingleRecords
  FROM   dbo.ztGMR_SingleRecords 
GO
/****** Object:  View [dbo].[webGMRSec]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webGMRSec]
AS
  SELECT zCheckWithinGroup, Comment       
  FROM   dbo.xtGMR_Selection 
GO
/****** Object:  View [dbo].[webGMRSubordinateWithLinkedSameInstanceSel]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webGMRSubordinateWithLinkedSameInstanceSel]
AS
/*A Subordinate that has a SameInstance assigned to it.*/

  SELECT distinct  a.zCheckWithinGroup,
		 a.zSource, 
		 a.zType,
         a.zSystem, 
		 a.Number,
		 a.zID
  FROM   dbo.ztGMR a
  INNER JOIN xtGMR_Selection ON a.zCheckWithinGroup = xtGMR_Selection.zCheckWithinGroup
  INNER JOIN ztGMR b ON a.zCheckWithinGroup = b.zCheckWithinGroup 
  AND a.zSource + '_' + a.Number = b.zSameInstanceTo 
  
  WHERE  (a.zSubordinate = 1)
  AND b.zSameInstance = 1
  AND a.zConfirmed = 0
  AND b.zConfirmed = 0
GO
/****** Object:  View [dbo].[webGMRUserGroupList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webGMRUserGroupList] 
AS 
/*The GUIDS are the RoleID in Security Roles*/ 
  SELECT '072cd55f-8317-4783-9c4b-349f6293bcc1' AS UserGroup,
         'GMRUser'                              AS UserGroupName
  UNION
  SELECT '11c91ca8-0695-4d72-ba2b-c8bd4e1df2e7' AS UserGroup,
         'GMRPowerUser'                         AS UserGroupName
  UNION
  SELECT '260f87e4-a161-4a3b-81ab-18905b6f7b22' AS UserGroup,
         'GMRPowerUserConfirm'                  AS UserGroupName
  UNION
  SELECT '3553f744-1fba-49db-bf5e-11157ea0828e' AS UserGroup,
         'GMRPowerUserReject'                   AS UserGroupName
  UNION
  SELECT '65d78951-2181-4df9-bfe9-d1dae7050ada' AS UserGroup,
         'GMRDisplayUser'                       AS UserGroupName 
GO
/****** Object:  View [dbo].[webHierarchyPriorityHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE   VIEW [dbo].[webHierarchyPriorityHor]
AS
SELECT zCheckWithinGroup, zType, Organisation, ReviewerGroup, [GroupPriority], SubGroup, [Priority], zSystem, [Value], [ValueConsolidation], [ValueType], Comment, zActive
FROM ztHierarchyPriority

GO
/****** Object:  View [dbo].[webHomeChildPageVer]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webHomeChildPageVer]
AS
SELECT NULL AS [Select a button at the top to see the group details.]

 



GO
/****** Object:  View [dbo].[webHomePageVer]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webHomePageVer]
AS
SELECT NULL AS [Select a Menu link on the left side.]

GO
/****** Object:  View [dbo].[webMatchReviewGroupHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE view [dbo].[webMatchReviewGroupHor] 
as 
  SELECT 
         GroupName
		 ,zCheckWithinGroup
		 ,GroupDescription
		 ,active
		 ,NULL AS UserList
  from   ztMatchReviewGroup 
GO
/****** Object:  View [dbo].[webMatchReviewUserGroupHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE view [dbo].[webMatchReviewUserGroupHor] 
as 
  SELECT email,
         GroupName,
		 zCheckWithinGroup
  from   ztMatchReviewUserGroup 
GO
/****** Object:  View [dbo].[webMatchReviewUserHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE view [dbo].[webMatchReviewUserHor] 
as 
  SELECT email,
         active,
		 NULL AS RefreshUserList
  from   ztMatchReviewUser 
GO
/****** Object:  View [dbo].[webSQLColumnList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webSQLColumnList]
AS
/* - Trying to import it into SKP 20230425 **** Not sure which columns are taken***
  SELECT *
  FROM Cransoft.dbo.webSQLColumnSys
*/

/*Alternative: new, just pointing to WRKMATCHREVIEW and no other database, but can be added with a union
*/
SELECT  CAST('d50b7c64-f73a-4418-a0db-2e1bd85ed520' AS uniqueidentifier) AS [DataSourceID],
'WRKMATCHREVIEW' AS DataSourceName,
[WRKMATCHREVIEW].sys.objects.name COLLATE database_default AS TableName,
[WRKMATCHREVIEW].sys.columns.name COLLATE database_default AS ColumnName,
[WRKMATCHREVIEW].sys.objects.type AS [xtype],
[WRKMATCHREVIEW].sys.columns.column_id AS ColumnOrder
FROM   [WRKMATCHREVIEW].sys.columns INNER JOIN [WRKMATCHREVIEW].sys.objects ON [WRKMATCHREVIEW].sys.columns.object_id = [WRKMATCHREVIEW].sys.objects.object_id
WHERE  [WRKMATCHREVIEW].sys.objects.type IN ('U', 'V')
UNION
SELECT  CAST('73900339-12E3-413C-AAF7-3081E90E50A1' AS uniqueidentifier) AS [DataSourceID],
'WRKMATCH' AS DataSourceName,
[WRKMATCH].sys.objects.name COLLATE database_default AS TableName,
[WRKMATCH].sys.columns.name COLLATE database_default AS ColumnName,
[WRKMATCH].sys.objects.type AS [xtype],
[WRKMATCH].sys.columns.column_id AS ColumnOrder
FROM   [WRKMATCH].sys.columns INNER JOIN [WRKMATCH].sys.objects ON [WRKMATCH].sys.columns.object_id = [WRKMATCH].sys.objects.object_id
WHERE  [WRKMATCH].sys.objects.type IN ('U', 'V')


GO
/****** Object:  View [dbo].[webSQLDatabaseList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webSQLDatabaseList] 
AS 
/*
SELECT name AS DatabaseName FROM master.sys.databases
*/ 
  SELECT CAST('d50b7c64-f73a-4418-a0db-2e1bd85ed520' AS uniqueidentifier) AS [DataSourceID],
         'WRKMATCHREVIEW'                                                 AS DataSourceName 
UNION
SELECT CAST('73900339-12E3-413C-AAF7-3081E90E50A1' AS uniqueidentifier) AS DataSourceID,
'WRKMATCH' AS DataSoureName
 
GO
/****** Object:  View [dbo].[webSQLTableList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE VIEW [dbo].[webSQLTableList]
AS

/*New view instead of the plugig: just pointing to WRKMATCHREVIEW and no other database, but can be added with a union
*/
SELECT  CAST('d50b7c64-f73a-4418-a0db-2e1bd85ed520' AS uniqueidentifier) AS [DataSourceID],
'WRKMATCHREVIEW' AS DataSourceName,
[WRKMATCHREVIEW].sys.objects.name COLLATE database_default AS TableName,
[WRKMATCHREVIEW].sys.objects.type AS [xtype]
FROM   [WRKMATCHREVIEW].sys.objects
WHERE  [WRKMATCHREVIEW].sys.objects.type IN ('U', 'V')
UNION
SELECT CAST('73900339-12E3-413C-AAF7-3081E90E50A1' AS uniqueidentifier) AS DataSourceID,
'WRKMATCH' AS DataSourceName,
[WRKMATCH].sys.objects.name COLLATE database_default AS TableName,
[WRKMATCH].sys.objects.type AS [xtype]
FROM   [WRKMATCH].sys.objects
WHERE  [WRKMATCH].sys.objects.type IN ('U', 'V')

GO
/****** Object:  View [dbo].[webxtGMR_Reports_ParamHor]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[webxtGMR_Reports_ParamHor]
AS
  SELECT ID,
         Priority,
         ReportName,
         PageIDOfReport,
         AddedBy,
         AddedOn,
         AddedVia,
         ChangedBy,
         ChangedOn,
         ChangedVia,
         BoaStatus
  FROM   dbo.xtGMR_Reports 
GO
/****** Object:  View [dbo].[webxtGMR_SelectionVer]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webxtGMR_SelectionVer]
AS
  SELECT zCheckWithinGroup,
		 DeploymentName,
		 Scenario,
		 LoadCycle,
		 --Deployment,
		 WaveName,
		 zReportRelevant,
		 ConsistencyCheck,
		 XrefPriority,
         Comment,
         NULL AS FlagsParameter,
         zSubordinate,
         zSubordinateToSameSystemSameType,
         zSubordinateToSameSystemDiffType,
         zSubordinateToDiffSystemSameType,
         zSubordinateToDiffSystemDiffType,
         zOneSubordinatePerMaster,
         zLeadSubordinate,
         zDuplicate,
         zDuplicateToSameSystemSameType,
         zDuplicateToSameSystemDiffType,
         zDuplicateToDiffSystemSameType,
         zDuplicateToDiffSystemDiffType,
		 zSameInstance,
         zSameInstanceToSameSystemSameType,
         zSameInstanceToSameSystemDiffType,
         zSameInstanceToDiffSystemSameType,
         zSameInstanceToDiffSystemDiffType,
         NULL AS MatchReviewParameter,
         FieldsEditable,
		 BBRFlags,
         AssignToSomeone,
         DoubleCheckButton,
		 SendForValidationButton,
		 SendForValidation2Button,
		 SendForValidation3Button,
         SubmitForReviewButton,
         AutoConfirmationButton,
		 SplitPoolButton,
		 ShowMatchValues,
         NULL AS HorizontalPages,
         zAttribute01,
		 EditableLengthAttribute01,
         zAttribute02,
		 EditableLengthAttribute02,
         zAttribute03,
		 EditableLengthAttribute03,
         zAttribute04,
		 EditableLengthAttribute04,
         zAttribute05,
		 EditableLengthAttribute05,
         zAttribute06,
		 EditableLengthAttribute06,
         zAttribute07,
		 EditableLengthAttribute07,
         zAttribute08,
		 EditableLengthAttribute08,
         zAttribute09,
		 EditableLengthAttribute09,
         zAttribute10,
		 EditableLengthAttribute10,
         zAttribute11,
		 EditableLengthAttribute11,
         zAttribute12,
		 EditableLengthAttribute12,
         zAttribute13,
		 EditableLengthAttribute13,
         zAttribute14,
		 EditableLengthAttribute14,
         zAttribute15,
		 EditableLengthAttribute15,
         zAttribute16,
		 EditableLengthAttribute16,
         zAttribute17,
		 EditableLengthAttribute17,
         zAttribute18,
		 EditableLengthAttribute18,
         zAttribute19,
		 EditableLengthAttribute19,
         zAttribute20,
		 EditableLengthAttribute20,
		 zAttribute21,
		 EditableLengthAttribute21,
         zAttribute22,
		 EditableLengthAttribute22,
         zAttribute23,
		 EditableLengthAttribute23,
         zAttribute24,
		 EditableLengthAttribute24,
         zAttribute25,
		 EditableLengthAttribute25,
         zAttribute26,
		 EditableLengthAttribute26,
         zAttribute27,
		 EditableLengthAttribute27,
         zAttribute28,
		 EditableLengthAttribute28,
         zAttribute29,
		 EditableLengthAttribute29,
         zAttribute30,
		 EditableLengthAttribute30,
         NULL AS OverviewPages,
         OverviewzAttribute01,
         OverviewzAttribute02,
         OverviewzAttribute03,
         OverviewzAttribute04,
         OverviewzAttribute05,
         OverviewzAttribute06,
         OverviewzAttribute07,
         OverviewzAttribute08,
         OverviewzAttribute09,
         OverviewzAttribute10,
         OverviewzAttribute11,
         OverviewzAttribute12,
         OverviewzAttribute13,
         OverviewzAttribute14,
         OverviewzAttribute15,
         OverviewzAttribute16,
         OverviewzAttribute17,
         OverviewzAttribute18,
         OverviewzAttribute19,
         OverviewzAttribute20,
		 OverviewzAttribute21,
         OverviewzAttribute22,
         OverviewzAttribute23,
         OverviewzAttribute24,
         OverviewzAttribute25,
         OverviewzAttribute26,
         OverviewzAttribute27,
         OverviewzAttribute28,
         OverviewzAttribute29,
         OverviewzAttribute30,
		 NULL AS GroupAttribute,
		 zGroupAttribute01,
		 zGroupAttribute02,
		 zGroupAttribute03,
		 zGroupAttribute04,
		 zGroupAttribute05,
         NULL AS ListAttribute,
         zListAttribute
  FROM   dbo.xtGMR_Selection 
GO
/****** Object:  View [dbo].[webzCheckwithinGroupList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create view [dbo].[webzCheckwithinGroupList]
as
SELECT zCheckWithinGroup, CONCAT(CONVERT(NVARCHAR(50), zCheckWithinGroup), ' - ', Comment) AS FriendlyName FROM xtGMR_Selection
GO
/****** Object:  View [dbo].[webztGMR_Comments_ByRecordDcV]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [dbo].[webztGMR_Comments_ByRecordDcV]
AS
SELECT        ID, CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaAdd,
				  CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaEdit,
				  CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaDelete,
				  CASE WHEN EmailSentOn IS NOT NULL THEN 0 ELSE 1 END AS Comment, 
			      CASE WHEN ztGMR_Comments.[To] IS NULL OR EMailSentOn IS NOT NULL THEN 0 ELSE 1 END AS SendEMail, 
				  CASE WHEN Response IS NULL AND ResponseSentOn IS NULL THEN 1 ELSE 0 END AS Response, 
				  CASE WHEN Response IS NOT NULL THEN 1 ELSE 0 END AS SendResponse
FROM            dbo.ztGMR_Comments
		INNER JOIN
		 dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR_Comments.zCheckWithinGroup


GO
/****** Object:  View [dbo].[webztGMR_Comments_IdentifiedGroupDcV]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_IdentifiedGroupDcV]
AS
SELECT        ID, CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaAdd,
				  CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaEdit,
				  CASE WHEN (dbo.xtGMR_Selection.zFreeze = 1) THEN 2 ELSE 1 END AS boaDelete,
				  CASE WHEN EmailSentOn IS NOT NULL THEN 0 ELSE 1 END AS Comment, 
			      CASE WHEN ztGMR_Comments.[To] IS NULL OR EMailSentOn IS NOT NULL THEN 0 ELSE 1 END AS SendEMail, 
				  CASE WHEN Response IS NULL AND ResponseSentOn IS NULL THEN 1 ELSE 0 END AS Response, 
				  CASE WHEN Response IS NOT NULL THEN 1 ELSE 0 END AS SendResponse
FROM            dbo.ztGMR_Comments
		INNER JOIN
		 dbo.xtGMR_Selection ON xtGMR_Selection.zCheckWithinGroup = ztGMR_Comments.zCheckWithinGroup

GO
/****** Object:  View [dbo].[webztGMR_Comments_TypeList]    Script Date: 6/1/2026 8:32:48 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[webztGMR_Comments_TypeList]
AS
SELECT 'Comment' AS Type
UNION
SELECT 'Question' AS Type

GO
