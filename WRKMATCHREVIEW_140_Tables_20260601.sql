USE [WRKMATCHREVIEW]
GO
/****** Object:  Table [dbo].[Association]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Association](
	[AssociationID] [int] IDENTITY(1,1) NOT NULL,
	[AssociationName] [nvarchar](100) NULL,
	[AssociationDescription] [nvarchar](500) NULL,
	[zCheckWithinGroup] [nvarchar](10) NULL,
	[TransitiveClosureJSON] [nvarchar](max) NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
 CONSTRAINT [PK_Association] PRIMARY KEY CLUSTERED 
(
	[AssociationID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AssociationDetail]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AssociationDetail](
	[AssociationID] [int] NOT NULL,
	[AssociationDetailID] [int] IDENTITY(1,1) NOT NULL,
	[MatchPolicyName] [nvarchar](50) NULL,
	[DatabaseName] [nvarchar](50) NULL,
	[MatchOutputTable] [nvarchar](200) NULL,
	[PrimaryKey] [nvarchar](50) NULL,
	[GroupNumber] [nvarchar](50) NULL,
	[GroupScore] [nvarchar](50) NULL,
	[MaxGroupCount] [int] NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
 CONSTRAINT [PK_AssociationDetail] PRIMARY KEY CLUSTERED 
(
	[AssociationID] ASC,
	[AssociationDetailID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[GETAPIRESULTS]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[GETAPIRESULTS](
	[ExtractID] [nvarchar](50) NOT NULL,
	[URL] [nvarchar](100) NOT NULL,
	[URLEXTENSION] [nvarchar](200) NOT NULL,
	[TENANTID] [nvarchar](100) NOT NULL,
	[LastUpdate] [datetime] NULL,
	[TABLENAME] [nvarchar](100) NULL,
	[GETRESULTS] [nvarchar](max) NULL,
	[APIUsername] [varchar](255) NULL,
	[APIPassword] [nvarchar](2559) NULL,
	[APIPassword_BAK] [varbinary](max) NULL,
	[TableOrder] [int] NULL,
	[Active] [bit] NULL,
 CONSTRAINT [PK_GETAPIRESULTS] PRIMARY KEY CLUSTERED 
(
	[ExtractID] ASC,
	[URL] ASC,
	[URLEXTENSION] ASC,
	[TENANTID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[JSON_USERS]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[JSON_USERS](
	[ExtractID] [nvarchar](50) NOT NULL,
	[id] [nvarchar](50) NOT NULL,
	[name] [nvarchar](50) NULL,
	[email] [nvarchar](255) NULL,
	[email_notification] [nvarchar](50) NULL,
	[locale] [nvarchar](50) NULL,
	[opt_in] [nvarchar](50) NULL,
	[active] [nvarchar](50) NULL,
	[version_state] [nvarchar](50) NULL,
	[version] [nvarchar](50) NULL,
 CONSTRAINT [PK_JSON_USERS] PRIMARY KEY CLUSTERED 
(
	[ExtractID] ASC,
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SKP_User]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SKP_User](
	[id] [nvarchar](200) NOT NULL,
	[name] [nvarchar](200) NULL,
	[email] [nvarchar](200) NULL,
	[locale] [nvarchar](100) NULL,
	[active] [bit] NULL,
 CONSTRAINT [PK_SKP_User] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[webClusterWorkflowUserID]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[webClusterWorkflowUserID](
	[zCheckWithinGroup] [int] NOT NULL,
	[Cluster] [int] NOT NULL,
	[Role] [varchar](13) NOT NULL,
	[SecurityRole] [nvarchar](128) NOT NULL,
	[UserID] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_webClusterWorkflowUserID] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[Cluster] ASC,
	[Role] ASC,
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_KeyTable]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_KeyTable](
	[zCheckWithinGroup] [int] NOT NULL,
	[zType] [nvarchar](50) NULL,
	[CurrentzSource] [nvarchar](50) NOT NULL,
	[CurrentNumber] [nvarchar](50) NOT NULL,
	[CurrentzNumber] [nvarchar](50) NULL,
	[CurrentPointingSystem] [nvarchar](50) NOT NULL,
	[zSourceDEV1] [nvarchar](50) NULL,
	[NumberDEV1] [nvarchar](50) NULL,
	[zNumberDEV1] [nvarchar](50) NULL,
	[zSourceQUA1] [nvarchar](50) NULL,
	[NumberQUA1] [nvarchar](50) NULL,
	[zNumberQUA1] [nvarchar](50) NULL,
	[zSourcePRD1] [nvarchar](50) NULL,
	[NumberPRD1] [nvarchar](50) NULL,
	[zNumberPRD1] [nvarchar](50) NULL,
	[zActive] [bit] NULL,
	[ExecutedOn] [smalldatetime] NULL,
	[ExecutedBy] [nvarchar](50) NULL,
	[ExecutedSystemFrom] [nvarchar](50) NULL,
	[ExecutedSystemTo] [nvarchar](50) NULL,
	[ExecutedLastMessage] [nvarchar](200) NULL,
	[LegacyzSourceDEV] [nvarchar](50) NULL,
	[LegacyNumberDEV] [nvarchar](50) NULL,
	[LegacyzNumberDEV] [nvarchar](50) NULL,
	[LegacyzSourceQUA] [nvarchar](50) NULL,
	[LegacyNumberQUA] [nvarchar](50) NULL,
	[LegacyzNumberQUA] [nvarchar](50) NULL,
	[LegacyzSourcePRD] [nvarchar](50) NULL,
	[LegacyNumberPRD] [nvarchar](50) NULL,
	[LegacyzNumberPRD] [nvarchar](50) NULL,
	[TargetzSourceDEV] [nvarchar](50) NULL,
	[TargetNumberDEV] [nvarchar](50) NULL,
	[TargetzNumberDEV] [nvarchar](50) NULL,
	[TargetzSourceQUA] [nvarchar](50) NULL,
	[TargetNumberQUA] [nvarchar](50) NULL,
	[TargetzNumberQUA] [nvarchar](50) NULL,
	[TargetzSourcePRD] [nvarchar](50) NULL,
	[TargetNumberPRD] [nvarchar](50) NULL,
	[TargetzNumberPRD] [nvarchar](50) NULL,
 CONSTRAINT [PK_xtGMR_KeyTable_1] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[CurrentzSource] ASC,
	[CurrentNumber] ASC,
	[CurrentPointingSystem] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_Reports]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_Reports](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Priority] [int] NULL,
	[ReportName] [nvarchar](100) NOT NULL,
	[PageIDOfReport] [nvarchar](50) NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](2) NULL,
 CONSTRAINT [PK_xtGMR_Reports] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_SecurityRoles]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_SecurityRoles](
	[zCheckWithinGroup] [int] NOT NULL,
	[SecurityRoleName] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](100) NULL,
	[zActive] [bit] NULL,
	[SecurityDefinitionValue] [nvarchar](200) NULL,
	[zComment] [nvarchar](200) NULL,
 CONSTRAINT [PK_xtGMR_SecurityRoles] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[SecurityRoleName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_SecurityRolesUser]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_SecurityRolesUser](
	[zCheckWithinGroup] [int] NOT NULL,
	[SecurityRoleName] [nvarchar](100) NOT NULL,
	[UserID] [nvarchar](100) NOT NULL,
	[IsReviewer] [bit] NULL,
	[IsApprover] [bit] NULL,
	[UserEmail] [nvarchar](255) NULL,
 CONSTRAINT [PK_xtGMR_SecurityRolesUser] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[SecurityRoleName] ASC,
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_SecurityRolesUserAssignment]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_SecurityRolesUserAssignment](
	[zCheckWithinGroup] [int] NULL,
	[UserID] [nvarchar](100) NOT NULL,
	[Value] [nvarchar](100) NOT NULL,
	[Add] [bit] NULL,
	[Remove] [bit] NULL,
	[UserEmail] [nvarchar](255) NULL,
 CONSTRAINT [PK_xtGMR_SecurityRolesUserAssignment] PRIMARY KEY CLUSTERED 
(
	[UserID] ASC,
	[Value] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_Selection]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMR_Selection](
	[zCheckWithinGroup] [int] NOT NULL,
	[zMasterSystem] [nvarchar](50) NULL,
	[zViewOnlySystem] [nvarchar](50) NULL,
	[zSystem] [nvarchar](100) NULL,
	[Comment] [nvarchar](200) NULL,
	[zFreeze] [bit] NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zSubordinate] [bit] NULL,
	[zSubordinateToSameSystemSameType] [bit] NULL,
	[zSubordinateToSameSystemDiffType] [bit] NULL,
	[zSubordinateToDiffSystemSameType] [bit] NULL,
	[zSubordinateToDiffSystemDiffType] [bit] NULL,
	[zOneSubordinatePerMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zDuplicateToSameSystemSameType] [bit] NULL,
	[zDuplicateToSameSystemDiffType] [bit] NULL,
	[zDuplicateToDiffSystemSameType] [bit] NULL,
	[zDuplicateToDiffSystemDiffType] [bit] NULL,
	[zSameInstance] [bit] NULL,
	[zSameInstanceToSameSystemSameType] [bit] NULL,
	[zSameInstanceToSameSystemDiffType] [bit] NULL,
	[zSameInstanceToDiffSystemSameType] [bit] NULL,
	[zSameInstanceToDiffSystemDiffType] [bit] NULL,
	[FieldsEditable] [bit] NULL,
	[BBRFlags] [bit] NULL,
	[AssignToSomeone] [bit] NULL,
	[DoubleCheckButton] [bit] NULL,
	[SendForValidationButton] [bit] NULL,
	[SendForValidation2Button] [bit] NULL,
	[SendForValidation3Button] [bit] NULL,
	[SubmitForReviewButton] [bit] NULL,
	[AutoConfirmationButton] [bit] NULL,
	[SplitPoolButton] [bit] NULL,
	[zMatchResultDatabase] [nvarchar](50) NULL,
	[zMatchResultTable] [nvarchar](100) NULL,
	[zMatchReviewInputDatabase] [nvarchar](50) NULL,
	[zMatchReviewInputTable] [nvarchar](100) NULL,
	[zRunProcess] [nvarchar](50) NULL,
	[zComparezCheckWithinGroup] [int] NULL,
	[NewzCheckWithinGroupNeeded] [bit] NULL,
	[zNewzCheckWithinGroup] [int] NULL,
	[AutoConfirmation] [bit] NULL,
	[AutoIdentification] [bit] NULL,
	[zAttribute01] [bit] NULL,
	[zAttribute02] [bit] NULL,
	[zAttribute03] [bit] NULL,
	[zAttribute04] [bit] NULL,
	[zAttribute05] [bit] NULL,
	[zAttribute06] [bit] NULL,
	[zAttribute07] [bit] NULL,
	[zAttribute08] [bit] NULL,
	[zAttribute09] [bit] NULL,
	[zAttribute10] [bit] NULL,
	[zAttribute11] [bit] NULL,
	[zAttribute12] [bit] NULL,
	[zAttribute13] [bit] NULL,
	[zAttribute14] [bit] NULL,
	[zAttribute15] [bit] NULL,
	[zAttribute16] [bit] NULL,
	[zAttribute17] [bit] NULL,
	[zAttribute18] [bit] NULL,
	[zAttribute19] [bit] NULL,
	[zAttribute20] [bit] NULL,
	[zAttribute21] [bit] NULL,
	[zAttribute22] [bit] NULL,
	[zAttribute23] [bit] NULL,
	[zAttribute24] [bit] NULL,
	[zAttribute25] [bit] NULL,
	[zAttribute26] [bit] NULL,
	[zAttribute27] [bit] NULL,
	[zAttribute28] [bit] NULL,
	[zAttribute29] [bit] NULL,
	[zAttribute30] [bit] NULL,
	[OverviewzAttribute01] [bit] NULL,
	[OverviewzAttribute02] [bit] NULL,
	[OverviewzAttribute03] [bit] NULL,
	[OverviewzAttribute04] [bit] NULL,
	[OverviewzAttribute05] [bit] NULL,
	[OverviewzAttribute06] [bit] NULL,
	[OverviewzAttribute07] [bit] NULL,
	[OverviewzAttribute08] [bit] NULL,
	[OverviewzAttribute09] [bit] NULL,
	[OverviewzAttribute10] [bit] NULL,
	[OverviewzAttribute11] [bit] NULL,
	[OverviewzAttribute12] [bit] NULL,
	[OverviewzAttribute13] [bit] NULL,
	[OverviewzAttribute14] [bit] NULL,
	[OverviewzAttribute15] [bit] NULL,
	[OverviewzAttribute16] [bit] NULL,
	[OverviewzAttribute17] [bit] NULL,
	[OverviewzAttribute18] [bit] NULL,
	[OverviewzAttribute19] [bit] NULL,
	[OverviewzAttribute20] [bit] NULL,
	[OverviewzAttribute21] [bit] NULL,
	[OverviewzAttribute22] [bit] NULL,
	[OverviewzAttribute23] [bit] NULL,
	[OverviewzAttribute24] [bit] NULL,
	[OverviewzAttribute25] [bit] NULL,
	[OverviewzAttribute26] [bit] NULL,
	[OverviewzAttribute27] [bit] NULL,
	[OverviewzAttribute28] [bit] NULL,
	[OverviewzAttribute29] [bit] NULL,
	[OverviewzAttribute30] [bit] NULL,
	[zListAttribute] [nvarchar](50) NULL,
	[zInputNumber] [nvarchar](100) NULL,
	[zInputzNumber] [nvarchar](100) NULL,
	[zInputAttribute01] [nvarchar](100) NULL,
	[zInputAttribute02] [nvarchar](100) NULL,
	[zInputAttribute03] [nvarchar](100) NULL,
	[zInputAttribute04] [nvarchar](100) NULL,
	[zInputAttribute05] [nvarchar](100) NULL,
	[zInputAttribute06] [nvarchar](100) NULL,
	[zInputAttribute07] [nvarchar](100) NULL,
	[zInputAttribute08] [nvarchar](100) NULL,
	[zInputAttribute09] [nvarchar](100) NULL,
	[zInputAttribute10] [nvarchar](100) NULL,
	[zInputAttribute11] [nvarchar](100) NULL,
	[zInputAttribute12] [nvarchar](100) NULL,
	[zInputAttribute13] [nvarchar](100) NULL,
	[zInputAttribute14] [nvarchar](100) NULL,
	[zInputAttribute15] [nvarchar](100) NULL,
	[zInputAttribute16] [nvarchar](100) NULL,
	[zInputAttribute17] [nvarchar](100) NULL,
	[zInputAttribute18] [nvarchar](100) NULL,
	[zInputAttribute19] [nvarchar](100) NULL,
	[zInputAttribute20] [nvarchar](100) NULL,
	[zInputAttribute21] [nvarchar](100) NULL,
	[zInputAttribute22] [nvarchar](100) NULL,
	[zInputAttribute23] [nvarchar](100) NULL,
	[zInputAttribute24] [nvarchar](100) NULL,
	[zInputAttribute25] [nvarchar](100) NULL,
	[zInputAttribute26] [nvarchar](100) NULL,
	[zInputAttribute27] [nvarchar](100) NULL,
	[zInputAttribute28] [nvarchar](100) NULL,
	[zInputAttribute29] [nvarchar](100) NULL,
	[zInputAttribute30] [nvarchar](100) NULL,
	[EditableLengthAttribute01] [int] NULL,
	[EditableLengthAttribute02] [int] NULL,
	[EditableLengthAttribute03] [int] NULL,
	[EditableLengthAttribute04] [int] NULL,
	[EditableLengthAttribute05] [int] NULL,
	[EditableLengthAttribute06] [int] NULL,
	[EditableLengthAttribute07] [int] NULL,
	[EditableLengthAttribute08] [int] NULL,
	[EditableLengthAttribute09] [int] NULL,
	[EditableLengthAttribute10] [int] NULL,
	[EditableLengthAttribute11] [int] NULL,
	[EditableLengthAttribute12] [int] NULL,
	[EditableLengthAttribute13] [int] NULL,
	[EditableLengthAttribute14] [int] NULL,
	[EditableLengthAttribute15] [int] NULL,
	[EditableLengthAttribute16] [int] NULL,
	[EditableLengthAttribute17] [int] NULL,
	[EditableLengthAttribute18] [int] NULL,
	[EditableLengthAttribute19] [int] NULL,
	[EditableLengthAttribute20] [int] NULL,
	[EditableLengthAttribute21] [int] NULL,
	[EditableLengthAttribute22] [int] NULL,
	[EditableLengthAttribute23] [int] NULL,
	[EditableLengthAttribute24] [int] NULL,
	[EditableLengthAttribute25] [int] NULL,
	[EditableLengthAttribute26] [int] NULL,
	[EditableLengthAttribute27] [int] NULL,
	[EditableLengthAttribute28] [int] NULL,
	[EditableLengthAttribute29] [int] NULL,
	[EditableLengthAttribute30] [int] NULL,
	[zGroupAttribute01] [bit] NULL,
	[zGroupAttribute02] [bit] NULL,
	[zGroupAttribute03] [bit] NULL,
	[zGroupAttribute04] [bit] NULL,
	[zGroupAttribute05] [bit] NULL,
	[ShowMatchValues] [bit] NULL,
	[GROUP_NUMBER01] [nvarchar](100) NULL,
	[GROUP_SCORE01] [nvarchar](100) NULL,
	[GROUP_NUMBER02] [nvarchar](100) NULL,
	[GROUP_SCORE02] [nvarchar](100) NULL,
	[GROUP_NUMBER03] [nvarchar](100) NULL,
	[GROUP_SCORE03] [nvarchar](100) NULL,
	[GROUP_NUMBER04] [nvarchar](100) NULL,
	[GROUP_SCORE04] [nvarchar](100) NULL,
	[GROUP_NUMBER05] [nvarchar](100) NULL,
	[GROUP_SCORE05] [nvarchar](100) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[zMatchReviewInputBankDetail] [nvarchar](100) NULL,
	[zMatchReviewInputCompanyCode] [nvarchar](100) NULL,
	[zMatchReviewInputPurchNSalesOrg] [nvarchar](100) NULL,
	[zMatchReviewInputPartnerFunctions] [nvarchar](100) NULL,
	[zMatchReviewInputTaxNumbers] [nvarchar](100) NULL,
	[zMatchReviewInputContactPersons] [nvarchar](100) NULL,
	[zMatchReviewInputEmailAddress] [nvarchar](255) NULL,
	[zMatchReviewInputTelephone] [nvarchar](100) NULL,
	[zMatchReviewInputMM_Scoring] [nvarchar](100) NULL,
	[zMatchReviewInputMM_General] [nvarchar](100) NULL,
	[zMatchReviewInputMM_Description] [nvarchar](100) NULL,
	[zMatchReviewInputMM_EAN] [nvarchar](100) NULL,
	[zMatchReviewInputMM_UoM] [nvarchar](100) NULL,
	[zMatchReviewInputMM_Valuation] [nvarchar](100) NULL,
	[zMatchReviewInputMM_Plants] [nvarchar](100) NULL,
	[zMatchReviewInputMM_PIR] [nvarchar](100) NULL,
	[zMatchReviewInputMM_PurchasingDocument] [nvarchar](100) NULL,
	[zMatchReviewInputMM_PurchasingSourceList] [nvarchar](100) NULL,
	[zMatchReviewInputMM_SalesOrder] [nvarchar](100) NULL,
	[zMatchReviewInputMM_BOMComponent] [nvarchar](100) NULL,
	[zMatchReviewInputMM_MaterialToBOMLink] [nvarchar](100) NULL,
	[zMatchReviewInputMM_RecipeBOMAllocation] [nvarchar](100) NULL,
	[zMatchReviewInputMM_POText] [nvarchar](100) NULL,
	[zMatchReviewInputMM_StorageLocation] [nvarchar](100) NULL,
	[zMatchReviewInputMM_GlobalAttributes] [nvarchar](100) NULL,
	[zMatchReviewInputMM_ClassificationData] [nvarchar](100) NULL,
	[zMatchReviewInputMM_ClassificationDMC] [nvarchar](100) NULL,
	[zMatchReviewInputMM_SourceList] [nvarchar](100) NULL,
	[zMatchReviewInputMM_QIR] [nvarchar](100) NULL,
	[zMatchReviewInputMM_InspectionLot] [nvarchar](100) NULL,
	[zMatchReviewInputMM_InspectionPlan] [nvarchar](100) NULL,
	[zMatchReviewInputMM_QMNotification] [nvarchar](100) NULL,
	[zMatchReviewInputMM_Contract] [nvarchar](100) NULL,
	[ExecutionComment] [nvarchar](200) NULL,
	[ExecutedOn] [smalldatetime] NULL,
	[ExecutedBy] [nvarchar](50) NULL,
	[TransitiveClosureJSON] [nvarchar](max) NULL,
	[zHierarchyLevel01Comment] [nvarchar](200) NULL,
	[zHierarchyLevel01Database] [nvarchar](200) NULL,
	[zHierarchyLevel01Table] [nvarchar](200) NULL,
	[zHierarchyLevel02Comment] [nvarchar](200) NULL,
	[zHierarchyLevel02Database] [nvarchar](200) NULL,
	[zHierarchyLevel02Table] [nvarchar](200) NULL,
	[zHierarchyLevel03Comment] [nvarchar](200) NULL,
	[zHierarchyLevel03Database] [nvarchar](200) NULL,
	[zHierarchyLevel03Table] [nvarchar](200) NULL,
	[zHierarchyLevel04Comment] [nvarchar](200) NULL,
	[zHierarchyLevel04Database] [nvarchar](200) NULL,
	[zHierarchyLevel04Table] [nvarchar](200) NULL,
	[zHierarchyLevel05Comment] [nvarchar](200) NULL,
	[zHierarchyLevel05Database] [nvarchar](200) NULL,
	[zHierarchyLevel05Table] [nvarchar](200) NULL,
	[zHierarchyLevel06Comment] [nvarchar](200) NULL,
	[zHierarchyLevel06Database] [nvarchar](200) NULL,
	[zHierarchyLevel06Table] [nvarchar](200) NULL,
	[zHierarchyLevel07Comment] [nvarchar](200) NULL,
	[zHierarchyLevel07Database] [nvarchar](200) NULL,
	[zHierarchyLevel07Table] [nvarchar](200) NULL,
	[zHierarchyLevel08Comment] [nvarchar](200) NULL,
	[zHierarchyLevel08Database] [nvarchar](200) NULL,
	[zHierarchyLevel08Table] [nvarchar](200) NULL,
	[zHierarchyLevel09Comment] [nvarchar](200) NULL,
	[zHierarchyLevel09Database] [nvarchar](200) NULL,
	[zHierarchyLevel09Table] [nvarchar](200) NULL,
	[zHierarchyLevel10Comment] [nvarchar](200) NULL,
	[zHierarchyLevel10Database] [nvarchar](200) NULL,
	[zHierarchyLevel10Table] [nvarchar](200) NULL,
	[Scenario] [nvarchar](100) NULL,
	[LoadCycle] [nvarchar](50) NULL,
	[Deployment] [nvarchar](50) NULL,
	[WfStatus] [int] NULL,
	[ConsistencyCheck] [bit] NULL,
	[Xref] [bit] NULL,
	[XrefPriority] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](2) NULL,
	[DeploymentName] [nvarchar](50) NULL,
	[WaveName] [nvarchar](50) NULL,
	[zReportRelevant] [bit] NULL,
 CONSTRAINT [PK_xtGMR_Selection] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMR_XREF]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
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
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[xtGMRUserControlView]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[xtGMRUserControlView](
	[UserGroup] [uniqueidentifier] NOT NULL,
	[Column] [nvarchar](100) NOT NULL,
	[ControlStatus] [int] NULL,
	[Comment] [nvarchar](200) NULL,
 CONSTRAINT [PK_xtGMRUserControlView] PRIMARY KEY CLUSTERED 
(
	[UserGroup] ASC,
	[Column] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztClusterConfig]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztClusterConfig](
	[zCheckWithinGroup] [int] NOT NULL,
	[Market] [nvarchar](50) NULL,
	[MatchScenario] [nvarchar](50) NULL,
	[Cluster] [int] NOT NULL,
	[ClusterDescription] [nvarchar](100) NULL,
	[ClusterReviewerGroup] [nvarchar](200) NULL,
	[Reviewer] [nvarchar](200) NULL,
	[ReviewerRoleID] [nvarchar](50) NULL,
	[Approver] [nvarchar](200) NULL,
	[ApproverRoleID] [nvarchar](50) NULL,
	[DoubleChecker] [nvarchar](200) NULL,
	[DoubleCheckerRoleID] [nvarchar](50) NULL,
	[Validator] [nvarchar](200) NULL,
	[ValidatorRoleID] [nvarchar](50) NULL,
	[Validator2] [nvarchar](200) NULL,
	[Validator2RoleID] [nvarchar](50) NULL,
	[Validator3] [nvarchar](200) NULL,
	[Validator3RoleID] [nvarchar](50) NULL,
	[PowerUser] [nvarchar](200) NULL,
	[PowerUserRoleID] [nvarchar](50) NULL,
	[Comments] [nvarchar](2000) NULL,
 CONSTRAINT [PK_ztClusterConfig] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[Cluster] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztClusterRecords]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztClusterRecords](
	[Concat] [nvarchar](100) NULL,
	[ReviewerGroup] [nvarchar](50) NOT NULL,
	[Market] [nvarchar](50) NULL,
	[SystemID] [nvarchar](50) NOT NULL,
	[RecordType] [nvarchar](50) NOT NULL,
	[RecordID] [nvarchar](50) NOT NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztClusterRecords] PRIMARY KEY CLUSTERED 
(
	[ReviewerGroup] ASC,
	[SystemID] ASC,
	[RecordType] ASC,
	[RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztDeployment]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztDeployment](
	[DeploymentUNID] [uniqueidentifier] NOT NULL,
	[DeploymentID] [nvarchar](50) NOT NULL,
	[DeploymentName] [nvarchar](50) NOT NULL,
	[FriendlyDeploymentName] [nvarchar](50) NULL,
	[DeploymentStatus] [int] NULL,
	[Cutover] [smalldatetime] NULL,
	[Priority] [int] NULL,
	[WaveName] [nvarchar](50) NULL,
	[Comments] [nvarchar](1000) NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztDeployment_1] PRIMARY KEY CLUSTERED 
(
	[DeploymentUNID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztDeployment_TargetSystem]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztDeployment_TargetSystem](
	[DeploymentID] [nvarchar](50) NOT NULL,
	[LoadCycle] [nvarchar](50) NOT NULL,
	[zReviewType] [nvarchar](50) NOT NULL,
	[TargetSystemID] [nvarchar](6) NULL,
	[Comments] [nvarchar](1000) NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztDeployment_TargetSystem] PRIMARY KEY CLUSTERED 
(
	[DeploymentID] ASC,
	[LoadCycle] ASC,
	[zReviewType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztDeploymentXref]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztDeploymentXref](
	[Priority] [int] NULL,
	[DeploymentID] [nvarchar](50) NOT NULL,
	[DeploymentName] [nvarchar](50) NOT NULL,
	[SourceSystemID] [nvarchar](50) NOT NULL,
	[OrganizationalLevel] [nvarchar](20) NOT NULL,
	[OrganizationValue] [nvarchar](50) NOT NULL,
	[OrgDerivationLevel] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztDeploymentXref] PRIMARY KEY CLUSTERED 
(
	[DeploymentID] ASC,
	[DeploymentName] ASC,
	[SourceSystemID] ASC,
	[OrganizationalLevel] ASC,
	[OrganizationValue] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSameInstance] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zSameInstanceTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[zMoveRecordToGroup] [int] NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[GROUP_NUMBER01] [nvarchar](max) NULL,
	[GROUP_SCORE01] [nvarchar](max) NULL,
	[GROUP_NUMBER02] [nvarchar](max) NULL,
	[GROUP_SCORE02] [nvarchar](max) NULL,
	[GROUP_NUMBER03] [nvarchar](max) NULL,
	[GROUP_SCORE03] [nvarchar](max) NULL,
	[GROUP_NUMBER04] [nvarchar](max) NULL,
	[GROUP_SCORE04] [nvarchar](max) NULL,
	[GROUP_NUMBER05] [nvarchar](max) NULL,
	[GROUP_SCORE05] [nvarchar](max) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zDoubleCheck] [bit] NULL,
	[zSentForValidation] [bit] NULL,
	[zSentForValidationOn] [smalldatetime] NULL,
	[zSentForValidationBy] [nvarchar](50) NULL,
	[zSentForValidation2] [bit] NULL,
	[zSentForValidation2On] [smalldatetime] NULL,
	[zSentForValidation2By] [nvarchar](50) NULL,
	[zSentForValidation3] [bit] NULL,
	[zSentForValidation3On] [smalldatetime] NULL,
	[zSentForValidation3By] [nvarchar](50) NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[Status] [nvarchar](50) NULL,
	[zHierarchyLevel01] [nvarchar](100) NULL,
	[zHierarchyLevel02] [nvarchar](max) NULL,
	[zHierarchyLevel03] [nvarchar](100) NULL,
	[zHierarchyLevel04] [nvarchar](100) NULL,
	[zGroupAttribute01] [nvarchar](80) NULL,
	[zGroupAttribute02] [nvarchar](80) NULL,
	[zGroupAttribute03] [nvarchar](80) NULL,
	[zGroupAttribute04] [nvarchar](80) NULL,
	[zGroupAttribute05] [nvarchar](80) NULL,
	[Cluster] [int] NULL,
	[ClusterReviewer] [nvarchar](50) NULL,
	[ClusterDoubleChecker] [nvarchar](50) NULL,
	[ClusterValidator] [nvarchar](50) NULL,
	[ClusterValidator2] [nvarchar](50) NULL,
	[ClusterValidator3] [nvarchar](50) NULL,
	[ClusterApprover] [nvarchar](50) NULL,
	[ClusterPowerUser] [nvarchar](50) NULL,
	[EarliestDeployment] [nvarchar](50) NULL,
	[IsFutureDeployment] [bit] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR#Audit]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR#Audit](
	[boaAuditID] [int] IDENTITY(1,1) NOT NULL,
	[boaAuditProcessToken] [uniqueidentifier] NULL,
	[boaAuditDateCreated] [datetime2](0) NOT NULL,
	[boaAuditUserID] [nvarchar](256) NULL,
	[boaAuditPageID] [uniqueidentifier] NULL,
	[boaAuditEvent] [nvarchar](50) NULL,
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
 CONSTRAINT [pk_ztGMR#Audit] PRIMARY KEY NONCLUSTERED 
(
	[boaAuditID] ASC,
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR#AuditColumn]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR#AuditColumn](
	[boaAuditID] [int] NOT NULL,
	[boaAuditSequence] [int] IDENTITY(1,1) NOT NULL,
	[boaAuditChange] [bit] NOT NULL,
	[zSource] [nvarchar](50) NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NULL,
	[Number] [nvarchar](50) NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSameInstance] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zSameInstanceTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[zMoveRecordToGroup] [int] NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[GROUP_NUMBER01] [nvarchar](max) NULL,
	[GROUP_SCORE01] [nvarchar](max) NULL,
	[GROUP_NUMBER02] [nvarchar](max) NULL,
	[GROUP_SCORE02] [nvarchar](max) NULL,
	[GROUP_NUMBER03] [nvarchar](max) NULL,
	[GROUP_SCORE03] [nvarchar](max) NULL,
	[GROUP_NUMBER04] [nvarchar](max) NULL,
	[GROUP_SCORE04] [nvarchar](max) NULL,
	[GROUP_NUMBER05] [nvarchar](max) NULL,
	[GROUP_SCORE05] [nvarchar](max) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zDoubleCheck] [bit] NULL,
	[zSentForValidation] [bit] NULL,
	[zSentForValidationOn] [smalldatetime] NULL,
	[zSentForValidationBy] [nvarchar](50) NULL,
	[zSentForValidation2] [bit] NULL,
	[zSentForValidation2On] [smalldatetime] NULL,
	[zSentForValidation2By] [nvarchar](50) NULL,
	[zSentForValidation3] [bit] NULL,
	[zSentForValidation3On] [smalldatetime] NULL,
	[zSentForValidation3By] [nvarchar](50) NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[Status] [nvarchar](50) NULL,
	[zHierarchyLevel01] [nvarchar](100) NULL,
	[zHierarchyLevel02] [nvarchar](max) NULL,
	[zHierarchyLevel03] [nvarchar](100) NULL,
	[zHierarchyLevel04] [nvarchar](100) NULL,
	[zGroupAttribute01] [nvarchar](80) NULL,
	[zGroupAttribute02] [nvarchar](80) NULL,
	[zGroupAttribute03] [nvarchar](80) NULL,
	[zGroupAttribute04] [nvarchar](80) NULL,
	[zGroupAttribute05] [nvarchar](80) NULL,
	[Cluster] [int] NULL,
	[ClusterReviewer] [nvarchar](50) NULL,
	[ClusterDoubleChecker] [nvarchar](50) NULL,
	[ClusterValidator] [nvarchar](50) NULL,
	[ClusterValidator2] [nvarchar](50) NULL,
	[ClusterValidator3] [nvarchar](50) NULL,
	[ClusterApprover] [nvarchar](50) NULL,
	[ClusterPowerUser] [nvarchar](50) NULL,
	[EarliestDeployment] [nvarchar](50) NULL,
	[IsFutureDeployment] [bit] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](50) NULL,
 CONSTRAINT [pk_ztGMR#AuditColumn] PRIMARY KEY NONCLUSTERED 
(
	[boaAuditID] ASC,
	[boaAuditSequence] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR#AuditProcedure]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR#AuditProcedure](
	[boaAuditID] [int] NOT NULL,
	[boaAuditSequence] [int] IDENTITY(1,1) NOT NULL,
	[boaAuditProcedureType] [nvarchar](50) NULL,
	[boaAuditProcedureName] [nvarchar](128) NULL,
 CONSTRAINT [pk_ztGMR#AuditProcedure] PRIMARY KEY NONCLUSTERED 
(
	[boaAuditID] ASC,
	[boaAuditSequence] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_BankDetails]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_BankDetails](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKS] [varchar](50) NOT NULL,
	[KNBK_LFBK_TIBAN_BANKL] [varchar](50) NOT NULL,
	[KNBK_LFBK_TIBAN_BANKN] [varchar](50) NOT NULL,
	[KNBK_LFBK_TIBAN_IBAN] [varchar](50) NOT NULL,
	[KNBK_LFBK_TIBAN_BKONT] [varchar](50) NULL,
 CONSTRAINT [PK_ztGMR_Appendix_BankDetails] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[KNBK_LFBK_TIBAN_BANKS] ASC,
	[KNBK_LFBK_TIBAN_BANKL] ASC,
	[KNBK_LFBK_TIBAN_BANKN] ASC,
	[KNBK_LFBK_TIBAN_IBAN] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_BOMComponent]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_BOMComponent](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[STKO_STLTY] [nvarchar](50) NOT NULL,
	[STKO_STLNR] [nvarchar](50) NOT NULL,
	[STKO_STLAL] [nvarchar](50) NOT NULL,
	[STKO_STKOZ] [nvarchar](50) NOT NULL,
	[STPO_STLNK] [nvarchar](50) NOT NULL,
	[STPO_STPOZ] [nvarchar](50) NOT NULL,
	[STPO_IDNRK] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_BOMComponent] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[STKO_STLTY] ASC,
	[STKO_STLNR] ASC,
	[STKO_STLAL] ASC,
	[STKO_STKOZ] ASC,
	[STPO_STLNK] ASC,
	[STPO_STPOZ] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_CompanyCode]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_CompanyCode](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[KNB1_LFB1_BUKRS] [varchar](50) NOT NULL,
	[KNB1_LFB1_ZUAWA] [varchar](50) NULL,
	[KNB1_LFB1_AKONT] [varchar](50) NULL,
	[KNB1_LFB1_ALTKN] [varchar](50) NULL,
	[KNB1_LFB1_ZTERM] [varchar](50) NULL,
	[KNB1_LFB1_BEGRU] [varchar](50) NULL,
 CONSTRAINT [PK_ztGMR_Appendix_CompanyCode] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[KNB1_LFB1_BUKRS] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 80, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_Description]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_Description](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MAKT_SPRAS] [nvarchar](50) NOT NULL,
	[MAKT_MAKTX] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_Appendix_Description] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MAKT_SPRAS] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_EAN]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_EAN](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[WEKGR] [nvarchar](50) NULL,
	[zWEKGR] [nvarchar](50) NULL,
	[MEAN_MEINH] [nvarchar](50) NOT NULL,
	[MEAN_EAN11] [nvarchar](50) NULL,
	[MEAN_LFNUM] [nvarchar](50) NOT NULL,
	[MEAN_EANTP] [nvarchar](50) NULL,
	[MEAN_HPEAN] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_EANAppendix_1] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MEAN_MEINH] ASC,
	[MEAN_LFNUM] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_MatchValue]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_MatchValue](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[PrimaryKey] [nvarchar](50) NULL,
	[GROUP_NUMBER01] [nvarchar](100) NULL,
	[MATCH_VALUE01] [nvarchar](150) NULL,
	[GROUP_NUMBER02] [nvarchar](100) NULL,
	[MATCH_VALUE02] [nvarchar](150) NULL,
	[GROUP_NUMBER03] [nvarchar](100) NULL,
	[MATCH_VALUE03] [nvarchar](150) NULL,
	[GROUP_NUMBER04] [nvarchar](100) NULL,
	[MATCH_VALUE04] [nvarchar](150) NULL,
	[GROUP_NUMBER05] [nvarchar](100) NULL,
	[MATCH_VALUE05] [nvarchar](150) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[MATCH_VALUE06] [nvarchar](150) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[MATCH_VALUE07] [nvarchar](150) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[MATCH_VALUE08] [nvarchar](150) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[MATCH_VALUE09] [nvarchar](150) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[MATCH_VALUE10] [nvarchar](150) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[MATCH_VALUE11] [nvarchar](150) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[MATCH_VALUE12] [nvarchar](150) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[MATCH_VALUE13] [nvarchar](150) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[MATCH_VALUE14] [nvarchar](150) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[MATCH_VALUE15] [nvarchar](150) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[MATCH_VALUE16] [nvarchar](150) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[MATCH_VALUE17] [nvarchar](150) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[MATCH_VALUE18] [nvarchar](150) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[MATCH_VALUE19] [nvarchar](150) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[MATCH_VALUE20] [nvarchar](150) NULL,
 CONSTRAINT [PK_ztGMR_Appendix_MatchValue] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_MaterialToBOMLink]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_MaterialToBOMLink](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MAST_WERKS] [nvarchar](50) NOT NULL,
	[MAST_STLAN] [nvarchar](50) NOT NULL,
	[MAST_STLNR] [nvarchar](50) NOT NULL,
	[MAST_STLAL] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_MaterialToBOMLink] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MAST_WERKS] ASC,
	[MAST_STLAN] ASC,
	[MAST_STLNR] ASC,
	[MAST_STLAL] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_PIR]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_PIR](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[EINA_INFNR] [nvarchar](50) NOT NULL,
	[EINA_MATKL] [nvarchar](50) NOT NULL,
	[EINE_EKORG] [nvarchar](50) NOT NULL,
	[EINE_ESOKZ] [nvarchar](50) NOT NULL,
	[EINE_WERKS] [nvarchar](50) NOT NULL,
	[EINA_LIFNR] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_PIR] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[EINA_INFNR] ASC,
	[EINE_EKORG] ASC,
	[EINE_ESOKZ] ASC,
	[EINE_WERKS] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_Plants]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_Plants](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MARC_WERKS] [nvarchar](50) NOT NULL,
	[MARC_EKGRP] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_PlantsAppendix] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MARC_WERKS] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_POText]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_POText](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zCategory] [nvarchar](50) NOT NULL,
	[MAKT_SPRAS] [nvarchar](50) NOT NULL,
	[MAKT_MAKTX] [nvarchar](50) NOT NULL,
	[POText] [nvarchar](200) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_POText] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MAKT_SPRAS] ASC,
	[POText] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_PurchasingDocument]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_PurchasingDocument](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[EKKO_EBELN] [nvarchar](50) NOT NULL,
	[EKKO_BUKRS] [nvarchar](50) NOT NULL,
	[EKKO_BSTYP] [nvarchar](50) NOT NULL,
	[EKPO_WERKS] [nvarchar](50) NOT NULL,
	[EKPO_EBELP] [nvarchar](50) NOT NULL,
	[EKPO_MATNR] [nvarchar](50) NOT NULL,
	[EKPO_MENGE] [nvarchar](50) NOT NULL,
	[EKPO_MEINS] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_PurchasingDocument] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[EKKO_EBELN] ASC,
	[EKPO_EBELP] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_PurchasingSourceList]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_PurchasingSourceList](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[EORD_WERKS] [nvarchar](50) NOT NULL,
	[EORD_ZEORD] [nvarchar](50) NOT NULL,
	[EORD_LIFNR] [nvarchar](50) NOT NULL,
	[EORD_FLIFN] [nvarchar](50) NOT NULL,
	[EORD_EKORG] [nvarchar](50) NOT NULL,
	[EORD_VRTYP] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_PurchasingSourceList] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[EORD_WERKS] ASC,
	[EORD_ZEORD] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_PurchNSalesOrg]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_PurchNSalesOrg](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[KNVV_LFM1_VKORG_EKORG] [varchar](50) NULL,
	[KNVV_LFM1_VTWEG] [varchar](50) NULL,
	[KNVV_LFM1_SPART] [varchar](50) NULL,
	[KNVV_LFM1_KDGRP_EKGRP] [varchar](50) NULL,
	[KNVV_LFM1_VWERK] [varchar](50) NULL,
	[KNVV_LFM1_KTGRD] [varchar](50) NULL,
	[KNVV_LFM1_WAERS] [varchar](50) NULL,
	[KNVV_LFM1_ZTERM] [varchar](50) NULL,
	[KNVV_LFM1_INCO1] [varchar](50) NULL,
	[KNVV_LFM1_INCO2] [varchar](50) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_SalesOrder]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_SalesOrder](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[VBAK_VBELN] [nvarchar](50) NOT NULL,
	[VBAP_POSNR] [nvarchar](50) NOT NULL,
	[VBAP_MATNR] [nvarchar](50) NOT NULL,
	[VBAP_WERKS] [nvarchar](50) NOT NULL,
	[VBAP_ZMENG] [nvarchar](50) NOT NULL,
	[VBAP_ZIEME] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_SalesOrder] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[VBAK_VBELN] ASC,
	[VBAP_POSNR] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_StorageLocation]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_StorageLocation](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MARD_WERKS] [nvarchar](50) NOT NULL,
	[MARD_LGORT] [nvarchar](50) NOT NULL,
	[MARD_PSTAT] [nvarchar](50) NOT NULL,
	[MARD_LVORM] [nvarchar](50) NOT NULL,
	[MARD_LFGJA] [nvarchar](50) NOT NULL,
	[MARD_LFMON] [nvarchar](50) NOT NULL,
	[MARD_LGPBE] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_StorageLocation] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MARD_WERKS] ASC,
	[MARD_LGORT] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_TaxNumbers]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_TaxNumbers](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[LAND1] [varchar](50) NULL,
	[STCEG] [nvarchar](50) NULL,
	[STCD1] [nvarchar](50) NULL,
	[STCD2] [nvarchar](50) NULL,
	[STCD3] [nvarchar](50) NULL,
	[STCD4] [nvarchar](50) NULL,
	[STCD5] [nvarchar](50) NULL,
	[KNAS_LFAS_STCEG] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_Appendix_TaxNumbers] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_UoM]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_UoM](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MEAN_MEINH] [nvarchar](50) NOT NULL,
	[MARA_BRGEW] [decimal](13, 3) NULL,
	[MARA_NTGEW] [decimal](13, 3) NULL,
	[MARA_LAENG] [decimal](13, 3) NULL,
	[MARA_BREIT] [decimal](13, 3) NULL,
	[MARA_HOEHE] [decimal](13, 3) NULL,
	[MARM_BRGEW] [decimal](13, 3) NULL,
	[MARM_LAENG] [decimal](13, 3) NULL,
	[MARM_HOEHE] [decimal](13, 3) NULL,
	[MARM_BREIT] [decimal](13, 3) NULL,
 CONSTRAINT [PK_ztGMR_UoMAppendix] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MEAN_MEINH] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Appendix_Valuation]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Appendix_Valuation](
	[zSource] [nvarchar](50) NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [varchar](30) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[MBEW_BWKEY] [nvarchar](50) NOT NULL,
	[MBEW_BWTAR] [nvarchar](50) NOT NULL,
	[MBEW_LBKUM] [nvarchar](50) NOT NULL,
	[MBEW_SALK3] [nvarchar](50) NOT NULL,
	[MBEW_VPRSV] [nvarchar](50) NOT NULL,
	[MBEW_VERPR] [nvarchar](50) NOT NULL,
	[MBEW_PEINH] [nvarchar](50) NOT NULL,
	[MBEW_BKLAS] [nvarchar](50) NOT NULL,
 CONSTRAINT [PK_ztGMR_Appendix_Valuation] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC,
	[MBEW_BWKEY] ASC,
	[MBEW_BWTAR] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_ASSOCIATION_GROUP_NUMBER]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_ASSOCIATION_GROUP_NUMBER](
	[zCheckWithinGroup] [int] NOT NULL,
	[zASSOCIATION_GROUP_NUMBER] [int] NOT NULL,
	[Count] [int] NULL,
	[CountBP] [int] NULL,
	[CountSupplier] [int] NULL,
	[CountCustomer] [int] NULL,
	[CountBP_ViewOnly] [int] NULL,
	[Cluster] [int] NULL,
	[ClusterReviewerUserID] [nvarchar](max) NULL,
	[ClusterDoubleCheckerUserID] [nvarchar](max) NULL,
	[ClusterValidatorUserID] [nvarchar](max) NULL,
	[ClusterValidator2UserID] [nvarchar](max) NULL,
	[ClusterValidator3UserID] [nvarchar](max) NULL,
	[ClusterApproverUserID] [nvarchar](max) NULL,
	[ClusterPowerUserUserID] [nvarchar](max) NULL,
	[ClusterAdminUserID] [nvarchar](max) NULL,
	[GroupPriority] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_ASSOCIATION_GROUP_NUMBERCount] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zASSOCIATION_GROUP_NUMBER] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_BackupTables]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_BackupTables](
	[TableName] [nvarchar](100) NOT NULL,
	[WhereClause] [nvarchar](200) NULL,
	[LoadCycle] [nvarchar](50) NULL,
	[Deployment] [nvarchar](50) NULL,
	[FileDescription] [nvarchar](50) NULL,
	[zArchive] [bit] NULL,
	[Comments] [nvarchar](2000) NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](2) NULL,
 CONSTRAINT [PK_ztGMR_BackupList] PRIMARY KEY CLUSTERED 
(
	[TableName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Comments]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Comments](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[zSource] [nvarchar](50) NULL,
	[Number] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NULL,
	[ASSOCIATION_GROUP_NUMBER] [nvarchar](50) NULL,
	[zASSOCIATION_GROUP_NUMBER] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[Type] [nvarchar](50) NULL,
	[To] [nvarchar](100) NULL,
	[CC] [nvarchar](100) NULL,
	[BCC] [nvarchar](100) NULL,
	[Subject] [nvarchar](500) NULL,
	[Comment] [nvarchar](max) NULL,
	[Body] [nvarchar](max) NULL,
	[Email_Attachment] [nvarchar](1000) NULL,
	[Group] [nvarchar](1000) NULL,
	[Completed] [bit] NULL,
	[Response] [nvarchar](max) NULL,
	[ResponseBody] [nvarchar](max) NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[EMailSentOn] [smalldatetime] NULL,
	[ResponseSentOn] [smalldatetime] NULL,
	[boaStatus] [nvarchar](2) NULL,
 CONSTRAINT [PK_ztGMR_Comments] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_DownloadPage]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_DownloadPage](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[zASSOCIATION_GROUP_NUMBER] [int] NULL,
	[GROUP_NUMBER01] [nvarchar](1000) NULL,
	[GROUP_SCORE01] [nvarchar](100) NULL,
	[GROUP_NUMBER02] [nvarchar](1000) NULL,
	[GROUP_SCORE02] [nvarchar](100) NULL,
	[GROUP_NUMBER03] [nvarchar](1000) NULL,
	[GROUP_SCORE03] [nvarchar](100) NULL,
	[GROUP_NUMBER04] [nvarchar](1000) NULL,
	[GROUP_SCORE04] [nvarchar](100) NULL,
	[GROUP_NUMBER05] [nvarchar](1000) NULL,
	[GROUP_SCORE05] [nvarchar](100) NULL,
	[GROUP_NUMBER06] [nvarchar](1000) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[Status] [nvarchar](50) NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](50) NULL,
	[STCEG] [nvarchar](50) NULL,
	[STCD1] [nvarchar](50) NULL,
	[STCD2] [nvarchar](50) NULL,
	[STCD3] [nvarchar](50) NULL,
	[STCD4] [nvarchar](50) NULL,
	[STCD5] [nvarchar](50) NULL,
	[KNB1_LFB1_BUKRS1] [varchar](50) NULL,
	[KNB1_LFB1_ZUAWA1] [varchar](50) NULL,
	[KNB1_LFB1_AKONT1] [varchar](50) NULL,
	[KNB1_LFB1_ALTKN1] [varchar](50) NULL,
	[KNB1_LFB1_ZTERM1] [varchar](50) NULL,
	[KNB1_LFB1_BEGRU1] [varchar](50) NULL,
	[KNB1_LFB1_BUKRS2] [varchar](50) NULL,
	[KNB1_LFB1_ZUAWA2] [varchar](50) NULL,
	[KNB1_LFB1_AKONT2] [varchar](50) NULL,
	[KNB1_LFB1_ALTKN2] [varchar](50) NULL,
	[KNB1_LFB1_ZTERM2] [varchar](50) NULL,
	[KNB1_LFB1_BEGRU2] [varchar](50) NULL,
	[KNB1_LFB1_BUKRS3] [varchar](50) NULL,
	[KNB1_LFB1_ZUAWA3] [varchar](50) NULL,
	[KNB1_LFB1_AKONT3] [varchar](50) NULL,
	[KNB1_LFB1_ALTKN3] [varchar](50) NULL,
	[KNB1_LFB1_ZTERM3] [varchar](50) NULL,
	[KNB1_LFB1_BEGRU3] [varchar](50) NULL,
	[KNVV_LFM1_VKORG_EKORG1] [varchar](50) NULL,
	[KNVV_LFM1_VTWEG1] [varchar](50) NULL,
	[KNVV_LFM1_SPART1] [varchar](50) NULL,
	[KNVV_LFM1_KDGRP_EKGRP1] [varchar](50) NULL,
	[KNVV_LFM1_VWERK1] [varchar](50) NULL,
	[KNVV_LFM1_KTGRD1] [varchar](50) NULL,
	[KNVV_LFM1_WAERS1] [varchar](50) NULL,
	[KNVV_LFM1_ZTERM1] [varchar](50) NULL,
	[KNVV_LFM1_INCO11] [varchar](50) NULL,
	[KNVV_LFM1_INCO21] [varchar](50) NULL,
	[KNVV_LFM1_VKORG_EKORG2] [varchar](50) NULL,
	[KNVV_LFM1_VTWEG2] [varchar](50) NULL,
	[KNVV_LFM1_SPART2] [varchar](50) NULL,
	[KNVV_LFM1_KDGRP_EKGRP2] [varchar](50) NULL,
	[KNVV_LFM1_VWERK2] [varchar](50) NULL,
	[KNVV_LFM1_KTGRD2] [varchar](50) NULL,
	[KNVV_LFM1_WAERS2] [varchar](50) NULL,
	[KNVV_LFM1_ZTERM2] [varchar](50) NULL,
	[KNVV_LFM1_INCO12] [varchar](50) NULL,
	[KNVV_LFM1_INCO22] [varchar](50) NULL,
	[KNVV_LFM1_VKORG_EKORG3] [varchar](50) NULL,
	[KNVV_LFM1_VTWEG3] [varchar](50) NULL,
	[KNVV_LFM1_SPART3] [varchar](50) NULL,
	[KNVV_LFM1_KDGRP_EKGRP3] [varchar](50) NULL,
	[KNVV_LFM1_VWERK3] [varchar](50) NULL,
	[KNVV_LFM1_KTGRD3] [varchar](50) NULL,
	[KNVV_LFM1_WAERS3] [varchar](50) NULL,
	[KNVV_LFM1_ZTERM3] [varchar](50) NULL,
	[KNVV_LFM1_INCO13] [varchar](50) NULL,
	[KNVV_LFM1_INCO23] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKS1] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKL1] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKN1] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_IBAN1] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BKONT1] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKS2] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKL2] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKN2] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_IBAN2] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BKONT2] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKS3] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKL3] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BANKN3] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_IBAN3] [varchar](50) NULL,
	[KNBK_LFBK_TIBAN_BKONT3] [varchar](50) NULL,
	[DownloadParts] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_DownloadPage] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Metrics]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Metrics](
	[InsertDate] [date] NOT NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[zSystem] [nvarchar](50) NOT NULL,
	[zType] [nvarchar](50) NOT NULL,
	[zReviewType] [nvarchar](50) NOT NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NOT NULL,
	[RecordsInGroups] [int] NULL,
	[RecordsInOpenGroups] [int] NULL,
	[RecordsInAssignedGroups] [int] NULL,
	[SelectedMasters] [int] NULL,
	[SelectedSubordinates] [int] NULL,
	[SelectedDuplicates] [int] NULL,
	[RecordsInReadyForReviewGroups] [int] NULL,
	[ReadyForReviewMasters] [int] NULL,
	[ReadyForReviewSubordinates] [int] NULL,
	[ReadyForReviewDuplicates] [int] NULL,
	[RecordsInRejectedGroups] [int] NULL,
	[RecordsInConfirmedGroups] [int] NULL,
	[ConfirmedMasters] [int] NULL,
	[ConfirmedSubordinates] [int] NULL,
	[ConfirmedDuplicates] [int] NULL,
	[RecordsInAutoConfirmedGroups] [int] NULL,
	[AutoConfirmedMasters] [int] NULL,
	[AutoConfirmedSubordinates] [int] NULL,
	[AutoConfirmedDuplicates] [int] NULL,
	[RecordsInSplitPool] [int] NULL,
	[SingleRecords] [int] NULL,
	[IdentifiedGroupsRecords] [int] NULL,
 CONSTRAINT [PK_ztGMR_Metrics] PRIMARY KEY CLUSTERED 
(
	[InsertDate] ASC,
	[zCheckWithinGroup] ASC,
	[zSystem] ASC,
	[zType] ASC,
	[zReviewType] ASC,
	[ASSOCIATION_GROUP_RANK] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Report_Delta_GoneRecords]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Report_Delta_GoneRecords](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[zDoubleCheck] [bit] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[DeltaInsertionDate] [smalldatetime] NULL,
 CONSTRAINT [PK_ztGMR_Report_Delta_GoneRecords] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_Report_Delta_NewRecords]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_Report_Delta_NewRecords](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[zDoubleCheck] [bit] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[DeltaInsertionDate] [smalldatetime] NULL,
 CONSTRAINT [PK_ztGMR_Report_Delta_NewRecords] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_SingleRecords]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_SingleRecords](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[zMaster] [bit] NULL,
	[zLeadSubordinate] [bit] NULL,
	[zSubordinate] [bit] NULL,
	[zDuplicate] [bit] NULL,
	[zSameInstance] [bit] NULL,
	[zSubordinateTo] [nvarchar](50) NULL,
	[zDuplicateTo] [nvarchar](50) NULL,
	[zSameInstanceTo] [nvarchar](50) NULL,
	[zID] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[zMoveRecordToGroup] [int] NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_RANK] [nvarchar](2) NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[GROUP_NUMBER01] [nvarchar](max) NULL,
	[GROUP_SCORE01] [nvarchar](max) NULL,
	[GROUP_NUMBER02] [nvarchar](max) NULL,
	[GROUP_SCORE02] [nvarchar](max) NULL,
	[GROUP_NUMBER03] [nvarchar](max) NULL,
	[GROUP_SCORE03] [nvarchar](max) NULL,
	[GROUP_NUMBER04] [nvarchar](max) NULL,
	[GROUP_SCORE04] [nvarchar](max) NULL,
	[GROUP_NUMBER05] [nvarchar](max) NULL,
	[GROUP_SCORE05] [nvarchar](max) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[zAssignedTo] [nvarchar](50) NULL,
	[zAssignedToOn] [smalldatetime] NULL,
	[zDoubleCheck] [bit] NULL,
	[zSentForValidation] [bit] NULL,
	[zSentForValidationOn] [smalldatetime] NULL,
	[zSentForValidationBy] [nvarchar](50) NULL,
	[zSentForValidation2] [bit] NULL,
	[zSentForValidation2On] [smalldatetime] NULL,
	[zSentForValidation2By] [nvarchar](50) NULL,
	[zSentForValidation3] [bit] NULL,
	[zSentForValidation3On] [smalldatetime] NULL,
	[zSentForValidation3By] [nvarchar](50) NULL,
	[zReadyForReview] [bit] NULL,
	[zReadyForReviewOn] [smalldatetime] NULL,
	[zConfirmed] [bit] NULL,
	[zConfirmedOn] [smalldatetime] NULL,
	[zConfirmedBy] [nvarchar](50) NULL,
	[zRejected] [bit] NULL,
	[zRejectedOn] [smalldatetime] NULL,
	[zRejectedBy] [nvarchar](50) NULL,
	[zSplit] [bit] NULL,
	[Status] [nvarchar](50) NULL,
	[zHierarchyLevel01] [nvarchar](100) NULL,
	[zHierarchyLevel02] [nvarchar](max) NULL,
	[zHierarchyLevel03] [nvarchar](100) NULL,
	[zHierarchyLevel04] [nvarchar](100) NULL,
	[zGroupAttribute01] [nvarchar](80) NULL,
	[zGroupAttribute02] [nvarchar](80) NULL,
	[zGroupAttribute03] [nvarchar](80) NULL,
	[zGroupAttribute04] [nvarchar](80) NULL,
	[zGroupAttribute05] [nvarchar](80) NULL,
	[Cluster] [int] NULL,
	[ClusterReviewer] [nvarchar](50) NULL,
	[ClusterDoubleChecker] [nvarchar](50) NULL,
	[ClusterValidator] [nvarchar](50) NULL,
	[ClusterValidator2] [nvarchar](50) NULL,
	[ClusterValidator3] [nvarchar](50) NULL,
	[ClusterApprover] [nvarchar](50) NULL,
	[ClusterPowerUser] [nvarchar](50) NULL,
	[EarliestDeployment] [nvarchar](50) NULL,
	[IsFutureDeployment] [bit] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
	[ChangedVia] [nvarchar](50) NULL,
	[boaStatus] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztGMR_SingleRecords] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_zGroupAttribute01]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_zGroupAttribute01](
	[zCheckWithinGroup] [int] NOT NULL,
	[zGroupAttribute01] [nvarchar](80) NOT NULL,
	[zDescription] [nvarchar](200) NULL,
 CONSTRAINT [PK_ztGMR_zGroupAttribute01] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zGroupAttribute01] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_zGroupAttribute02]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_zGroupAttribute02](
	[zCheckWithinGroup] [int] NOT NULL,
	[zGroupAttribute02] [nvarchar](80) NOT NULL,
	[zDescription] [nvarchar](200) NULL,
 CONSTRAINT [PK_ztGMR_zGroupAttribute02] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zGroupAttribute02] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_zGroupAttribute03]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_zGroupAttribute03](
	[zCheckWithinGroup] [int] NOT NULL,
	[zGroupAttribute03] [nvarchar](80) NOT NULL,
	[zDescription] [nvarchar](200) NULL,
 CONSTRAINT [PK_ztGMR_zGroupAttribute03] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zGroupAttribute03] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_zGroupAttribute04]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_zGroupAttribute04](
	[zCheckWithinGroup] [int] NOT NULL,
	[zGroupAttribute04] [nvarchar](80) NOT NULL,
	[zDescription] [nvarchar](200) NULL,
 CONSTRAINT [PK_ztGMR_zGroupAttribute04] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zGroupAttribute04] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztGMR_zGroupAttribute05]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztGMR_zGroupAttribute05](
	[zCheckWithinGroup] [int] NOT NULL,
	[zGroupAttribute05] [nvarchar](80) NOT NULL,
	[zDescription] [nvarchar](200) NULL,
 CONSTRAINT [PK_ztGMR_zGroupAttribute05] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[zGroupAttribute05] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztHierarchyPriority]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztHierarchyPriority](
	[zCheckWithinGroup] [int] NOT NULL,
	[GroupPriority] [int] NULL,
	[Priority] [int] NOT NULL,
	[zType] [nvarchar](50) NULL,
	[Organisation] [nvarchar](50) NULL,
	[ReviewerGroup] [nvarchar](50) NULL,
	[SubGroup] [nvarchar](50) NULL,
	[zSystem] [nvarchar](50) NULL,
	[Value] [nvarchar](50) NOT NULL,
	[ValueConsolidation] [nvarchar](100) NOT NULL,
	[ValueType] [nvarchar](50) NOT NULL,
	[Comment] [nvarchar](2000) NULL,
	[zActive] [bit] NULL,
 CONSTRAINT [PK_ztHierarchyPriority] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[Priority] ASC,
	[Value] ASC,
	[ValueConsolidation] ASC,
	[ValueType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztMatchResult]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztMatchResult](
	[zSource] [nvarchar](50) NOT NULL,
	[zSystem] [nvarchar](50) NULL,
	[zType] [nvarchar](50) NULL,
	[zReviewType] [nvarchar](50) NULL,
	[zCheckWithinGroup] [int] NOT NULL,
	[Number] [nvarchar](50) NOT NULL,
	[zNumber] [nvarchar](50) NULL,
	[FlagAttribute01] [bit] NULL,
	[Attribute01] [nvarchar](80) NULL,
	[zAttribute01] [nvarchar](80) NULL,
	[FlagAttribute02] [bit] NULL,
	[Attribute02] [nvarchar](80) NULL,
	[zAttribute02] [nvarchar](80) NULL,
	[FlagAttribute03] [bit] NULL,
	[Attribute03] [nvarchar](80) NULL,
	[zAttribute03] [nvarchar](80) NULL,
	[FlagAttribute04] [bit] NULL,
	[Attribute04] [nvarchar](80) NULL,
	[zAttribute04] [nvarchar](80) NULL,
	[FlagAttribute05] [bit] NULL,
	[Attribute05] [nvarchar](80) NULL,
	[zAttribute05] [nvarchar](80) NULL,
	[FlagAttribute06] [bit] NULL,
	[Attribute06] [nvarchar](80) NULL,
	[zAttribute06] [nvarchar](80) NULL,
	[FlagAttribute07] [bit] NULL,
	[Attribute07] [nvarchar](80) NULL,
	[zAttribute07] [nvarchar](80) NULL,
	[FlagAttribute08] [bit] NULL,
	[Attribute08] [nvarchar](80) NULL,
	[zAttribute08] [nvarchar](80) NULL,
	[FlagAttribute09] [bit] NULL,
	[Attribute09] [nvarchar](80) NULL,
	[zAttribute09] [nvarchar](80) NULL,
	[FlagAttribute10] [bit] NULL,
	[Attribute10] [nvarchar](80) NULL,
	[zAttribute10] [nvarchar](80) NULL,
	[FlagAttribute11] [bit] NULL,
	[Attribute11] [nvarchar](80) NULL,
	[zAttribute11] [nvarchar](80) NULL,
	[FlagAttribute12] [bit] NULL,
	[Attribute12] [nvarchar](80) NULL,
	[zAttribute12] [nvarchar](80) NULL,
	[FlagAttribute13] [bit] NULL,
	[Attribute13] [nvarchar](80) NULL,
	[zAttribute13] [nvarchar](80) NULL,
	[FlagAttribute14] [bit] NULL,
	[Attribute14] [nvarchar](80) NULL,
	[zAttribute14] [nvarchar](80) NULL,
	[FlagAttribute15] [bit] NULL,
	[Attribute15] [nvarchar](80) NULL,
	[zAttribute15] [nvarchar](80) NULL,
	[FlagAttribute16] [bit] NULL,
	[Attribute16] [nvarchar](80) NULL,
	[zAttribute16] [nvarchar](80) NULL,
	[FlagAttribute17] [bit] NULL,
	[Attribute17] [nvarchar](80) NULL,
	[zAttribute17] [nvarchar](80) NULL,
	[FlagAttribute18] [bit] NULL,
	[Attribute18] [nvarchar](80) NULL,
	[zAttribute18] [nvarchar](80) NULL,
	[FlagAttribute19] [bit] NULL,
	[Attribute19] [nvarchar](80) NULL,
	[zAttribute19] [nvarchar](80) NULL,
	[FlagAttribute20] [bit] NULL,
	[Attribute20] [nvarchar](80) NULL,
	[zAttribute20] [nvarchar](80) NULL,
	[FlagAttribute21] [bit] NULL,
	[Attribute21] [nvarchar](80) NULL,
	[zAttribute21] [nvarchar](80) NULL,
	[FlagAttribute22] [bit] NULL,
	[Attribute22] [nvarchar](80) NULL,
	[zAttribute22] [nvarchar](80) NULL,
	[FlagAttribute23] [bit] NULL,
	[Attribute23] [nvarchar](80) NULL,
	[zAttribute23] [nvarchar](80) NULL,
	[FlagAttribute24] [bit] NULL,
	[Attribute24] [nvarchar](80) NULL,
	[zAttribute24] [nvarchar](80) NULL,
	[FlagAttribute25] [bit] NULL,
	[Attribute25] [nvarchar](80) NULL,
	[zAttribute25] [nvarchar](80) NULL,
	[FlagAttribute26] [bit] NULL,
	[Attribute26] [nvarchar](80) NULL,
	[zAttribute26] [nvarchar](80) NULL,
	[FlagAttribute27] [bit] NULL,
	[Attribute27] [nvarchar](80) NULL,
	[zAttribute27] [nvarchar](80) NULL,
	[FlagAttribute28] [bit] NULL,
	[Attribute28] [nvarchar](80) NULL,
	[zAttribute28] [nvarchar](80) NULL,
	[FlagAttribute29] [bit] NULL,
	[Attribute29] [nvarchar](80) NULL,
	[zAttribute29] [nvarchar](80) NULL,
	[FlagAttribute30] [bit] NULL,
	[Attribute30] [nvarchar](80) NULL,
	[zAttribute30] [nvarchar](80) NULL,
	[ASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ZASSOCIATION_GROUP_NUMBER] [int] NULL,
	[ASSOCIATION_GROUP_SCORE] [nvarchar](100) NULL,
	[GROUP_NUMBER01] [nvarchar](100) NULL,
	[GROUP_SCORE01] [nvarchar](100) NULL,
	[GROUP_NUMBER02] [nvarchar](100) NULL,
	[GROUP_SCORE02] [nvarchar](100) NULL,
	[GROUP_NUMBER03] [nvarchar](100) NULL,
	[GROUP_SCORE03] [nvarchar](100) NULL,
	[GROUP_NUMBER04] [nvarchar](100) NULL,
	[GROUP_SCORE04] [nvarchar](100) NULL,
	[GROUP_NUMBER05] [nvarchar](100) NULL,
	[GROUP_SCORE05] [nvarchar](100) NULL,
	[GROUP_NUMBER06] [nvarchar](100) NULL,
	[GROUP_SCORE06] [nvarchar](100) NULL,
	[GROUP_NUMBER07] [nvarchar](100) NULL,
	[GROUP_SCORE07] [nvarchar](100) NULL,
	[GROUP_NUMBER08] [nvarchar](100) NULL,
	[GROUP_SCORE08] [nvarchar](100) NULL,
	[GROUP_NUMBER09] [nvarchar](100) NULL,
	[GROUP_SCORE09] [nvarchar](100) NULL,
	[GROUP_NUMBER10] [nvarchar](100) NULL,
	[GROUP_SCORE10] [nvarchar](100) NULL,
	[GROUP_NUMBER11] [nvarchar](100) NULL,
	[GROUP_SCORE11] [nvarchar](100) NULL,
	[GROUP_NUMBER12] [nvarchar](100) NULL,
	[GROUP_SCORE12] [nvarchar](100) NULL,
	[GROUP_NUMBER13] [nvarchar](100) NULL,
	[GROUP_SCORE13] [nvarchar](100) NULL,
	[GROUP_NUMBER14] [nvarchar](100) NULL,
	[GROUP_SCORE14] [nvarchar](100) NULL,
	[GROUP_NUMBER15] [nvarchar](100) NULL,
	[GROUP_SCORE15] [nvarchar](100) NULL,
	[GROUP_NUMBER16] [nvarchar](100) NULL,
	[GROUP_SCORE16] [nvarchar](100) NULL,
	[GROUP_NUMBER17] [nvarchar](100) NULL,
	[GROUP_SCORE17] [nvarchar](100) NULL,
	[GROUP_NUMBER18] [nvarchar](100) NULL,
	[GROUP_SCORE18] [nvarchar](100) NULL,
	[GROUP_NUMBER19] [nvarchar](100) NULL,
	[GROUP_SCORE19] [nvarchar](100) NULL,
	[GROUP_NUMBER20] [nvarchar](100) NULL,
	[GROUP_SCORE20] [nvarchar](100) NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[AddedVia] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztMatchResult] PRIMARY KEY CLUSTERED 
(
	[zSource] ASC,
	[zCheckWithinGroup] ASC,
	[Number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztMatchReviewGroup]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztMatchReviewGroup](
	[zCheckWithinGroup] [nvarchar](10) NOT NULL,
	[GroupName] [nvarchar](100) NOT NULL,
	[GroupDescription] [nvarchar](100) NOT NULL,
	[active] [bit] NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
 CONSTRAINT [PK_ztMatchReviewGroup] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[GroupName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztMatchReviewUser]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztMatchReviewUser](
	[email] [nvarchar](255) NOT NULL,
	[active] [nvarchar](50) NULL,
 CONSTRAINT [PK_ztMatchReviewUser] PRIMARY KEY CLUSTERED 
(
	[email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ztMatchReviewUserGroup]    Script Date: 6/1/2026 8:38:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ztMatchReviewUserGroup](
	[zCheckWithinGroup] [nvarchar](10) NOT NULL,
	[email] [nvarchar](255) NOT NULL,
	[GroupName] [nvarchar](100) NOT NULL,
	[boaStatus] [int] NULL,
	[AddedBy] [nvarchar](50) NULL,
	[AddedOn] [smalldatetime] NULL,
	[ChangedBy] [nvarchar](50) NULL,
	[ChangedOn] [smalldatetime] NULL,
 CONSTRAINT [PK_ztMatchReviewUserGroup_1] PRIMARY KEY CLUSTERED 
(
	[zCheckWithinGroup] ASC,
	[email] ASC,
	[GroupName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[GETAPIRESULTS] ADD  CONSTRAINT [DF_GETAPIRESULTS_LastUpdate]  DEFAULT (getdate()) FOR [LastUpdate]
GO
ALTER TABLE [dbo].[GETAPIRESULTS] ADD  CONSTRAINT [DF_GETAPIRESULTS_Active]  DEFAULT ((1)) FOR [Active]
GO
ALTER TABLE [dbo].[xtGMR_KeyTable] ADD  CONSTRAINT [DF_xtGMR_KeyTable_zActive]  DEFAULT ((1)) FOR [zActive]
GO
ALTER TABLE [dbo].[xtGMR_SecurityRoles] ADD  CONSTRAINT [DF_xtGMR_SecurityRoles_zActive]  DEFAULT ((1)) FOR [zActive]
GO
ALTER TABLE [dbo].[xtGMR_SecurityRolesUser] ADD  CONSTRAINT [DF_xtGMR_SecurityRolesUser_IsReviewer]  DEFAULT ((1)) FOR [IsReviewer]
GO
ALTER TABLE [dbo].[xtGMR_SecurityRolesUser] ADD  CONSTRAINT [DF_xtGMR_SecurityRolesUser_IsApprover]  DEFAULT ((0)) FOR [IsApprover]
GO
ALTER TABLE [dbo].[xtGMR_Selection] ADD  CONSTRAINT [DF_xtGMR_Selection_]  DEFAULT ((1)) FOR [zReportRelevant]
GO
ALTER TABLE [dbo].[ztDeployment] ADD  CONSTRAINT [DF_ztDeployment_DeploymentUNID]  DEFAULT (newid()) FOR [DeploymentUNID]
GO
ALTER TABLE [dbo].[ztDeployment] ADD  CONSTRAINT [DF_ztDeployment_DeploymentStatus]  DEFAULT ((0)) FOR [DeploymentStatus]
GO
ALTER TABLE [dbo].[ztGMR_BackupTables] ADD  CONSTRAINT [DF_ztGMR_BackupTables_zArchive]  DEFAULT ((0)) FOR [zArchive]
GO
ALTER TABLE [dbo].[ztGMR_Comments] ADD  CONSTRAINT [DF_ztGMR_GroupCommentEmail_Completed]  DEFAULT ((0)) FOR [Completed]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute01]  DEFAULT ((0)) FOR [FlagAttribute01]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute02]  DEFAULT ((0)) FOR [FlagAttribute02]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute03]  DEFAULT ((0)) FOR [FlagAttribute03]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute04]  DEFAULT ((0)) FOR [FlagAttribute04]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute05]  DEFAULT ((0)) FOR [FlagAttribute05]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute06]  DEFAULT ((0)) FOR [FlagAttribute06]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute07]  DEFAULT ((0)) FOR [FlagAttribute07]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute08]  DEFAULT ((0)) FOR [FlagAttribute08]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute09]  DEFAULT ((0)) FOR [FlagAttribute09]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute10]  DEFAULT ((0)) FOR [FlagAttribute10]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute11]  DEFAULT ((0)) FOR [FlagAttribute11]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute12]  DEFAULT ((0)) FOR [FlagAttribute12]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute13]  DEFAULT ((0)) FOR [FlagAttribute13]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute14]  DEFAULT ((0)) FOR [FlagAttribute14]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute15]  DEFAULT ((0)) FOR [FlagAttribute15]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute16]  DEFAULT ((0)) FOR [FlagAttribute16]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute17]  DEFAULT ((0)) FOR [FlagAttribute17]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute18]  DEFAULT ((0)) FOR [FlagAttribute18]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute19]  DEFAULT ((0)) FOR [FlagAttribute19]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute20]  DEFAULT ((0)) FOR [FlagAttribute20]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute21]  DEFAULT ((0)) FOR [FlagAttribute21]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute22]  DEFAULT ((0)) FOR [FlagAttribute22]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute23]  DEFAULT ((0)) FOR [FlagAttribute23]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute24]  DEFAULT ((0)) FOR [FlagAttribute24]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute25]  DEFAULT ((0)) FOR [FlagAttribute25]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute26]  DEFAULT ((0)) FOR [FlagAttribute26]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute27]  DEFAULT ((0)) FOR [FlagAttribute27]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute28]  DEFAULT ((0)) FOR [FlagAttribute28]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute29]  DEFAULT ((0)) FOR [FlagAttribute29]
GO
ALTER TABLE [dbo].[ztGMR_Report_Delta_NewRecords] ADD  CONSTRAINT [DF_ztGMR_Report_Delta_NewRecords_FlagAttribute30]  DEFAULT ((0)) FOR [FlagAttribute30]
GO
ALTER TABLE [dbo].[ztHierarchyPriority] ADD  CONSTRAINT [DF_ztHierarchyPriority_zActive]  DEFAULT ((1)) FOR [zActive]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute01]  DEFAULT ((0)) FOR [FlagAttribute01]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute02]  DEFAULT ((0)) FOR [FlagAttribute02]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute03]  DEFAULT ((0)) FOR [FlagAttribute03]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute04]  DEFAULT ((0)) FOR [FlagAttribute04]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute05]  DEFAULT ((0)) FOR [FlagAttribute05]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute06]  DEFAULT ((0)) FOR [FlagAttribute06]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute07]  DEFAULT ((0)) FOR [FlagAttribute07]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute08]  DEFAULT ((0)) FOR [FlagAttribute08]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute09]  DEFAULT ((0)) FOR [FlagAttribute09]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute10]  DEFAULT ((0)) FOR [FlagAttribute10]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute11]  DEFAULT ((0)) FOR [FlagAttribute11]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute12]  DEFAULT ((0)) FOR [FlagAttribute12]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute13]  DEFAULT ((0)) FOR [FlagAttribute13]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute14]  DEFAULT ((0)) FOR [FlagAttribute14]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute15]  DEFAULT ((0)) FOR [FlagAttribute15]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute16]  DEFAULT ((0)) FOR [FlagAttribute16]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute17]  DEFAULT ((0)) FOR [FlagAttribute17]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute18]  DEFAULT ((0)) FOR [FlagAttribute18]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute19]  DEFAULT ((0)) FOR [FlagAttribute19]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute20]  DEFAULT ((0)) FOR [FlagAttribute20]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute21]  DEFAULT ((0)) FOR [FlagAttribute21]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute22]  DEFAULT ((0)) FOR [FlagAttribute22]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute23]  DEFAULT ((0)) FOR [FlagAttribute23]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute24]  DEFAULT ((0)) FOR [FlagAttribute24]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute25]  DEFAULT ((0)) FOR [FlagAttribute25]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute26]  DEFAULT ((0)) FOR [FlagAttribute26]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute27]  DEFAULT ((0)) FOR [FlagAttribute27]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute28]  DEFAULT ((0)) FOR [FlagAttribute28]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute29]  DEFAULT ((0)) FOR [FlagAttribute29]
GO
ALTER TABLE [dbo].[ztMatchResult] ADD  CONSTRAINT [DF_ztMatchResult_FlagAttribute30]  DEFAULT ((0)) FOR [FlagAttribute30]
GO
ALTER TABLE [dbo].[ztMatchReviewGroup] ADD  CONSTRAINT [DF_ztMatchReviewGroup_active]  DEFAULT ((1)) FOR [active]
GO
ALTER TABLE [dbo].[xtGMR_SecurityRoles]  WITH CHECK ADD  CONSTRAINT [FK_xtGMR_SecurityRoles_xtGMR_SecurityRoles] FOREIGN KEY([zCheckWithinGroup], [SecurityRoleName])
REFERENCES [dbo].[xtGMR_SecurityRoles] ([zCheckWithinGroup], [SecurityRoleName])
GO
ALTER TABLE [dbo].[xtGMR_SecurityRoles] CHECK CONSTRAINT [FK_xtGMR_SecurityRoles_xtGMR_SecurityRoles]
GO
ALTER TABLE [dbo].[xtGMR_SecurityRolesUser]  WITH CHECK ADD  CONSTRAINT [FK_xtGMR_SecurityRolesUser_xtGMR_SecurityRoles] FOREIGN KEY([zCheckWithinGroup], [SecurityRoleName])
REFERENCES [dbo].[xtGMR_SecurityRoles] ([zCheckWithinGroup], [SecurityRoleName])
ON UPDATE CASCADE
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[xtGMR_SecurityRolesUser] CHECK CONSTRAINT [FK_xtGMR_SecurityRolesUser_xtGMR_SecurityRoles]
GO
ALTER TABLE [dbo].[ztMatchReviewUserGroup]  WITH CHECK ADD  CONSTRAINT [FK_ztMatchReviewUserGroup_ztMatchReviewGroup] FOREIGN KEY([zCheckWithinGroup], [GroupName])
REFERENCES [dbo].[ztMatchReviewGroup] ([zCheckWithinGroup], [GroupName])
GO
ALTER TABLE [dbo].[ztMatchReviewUserGroup] CHECK CONSTRAINT [FK_ztMatchReviewUserGroup_ztMatchReviewGroup]
GO
