This guide explains how to install the General Match Review (GMR) WebApp in Syniti Knowledge Platform (SKP Construct).

🗄️ SQL Setup
Run the following scripts in the correct order:
WRKMATCHREVIEW_000_clrEnablement_Assemblies_Aggregates_20251105
WRKMATCHREVIEW_110_Database
WRKMATCHREVIEW_140_Tables_20251105
WRKMATCHREVIEW_165_Functions_20251105
``
IMPORTANT STEP 
Before running the Views script, ensure:

✅ Replace all SAP database references with your local SAP databases
✅ Validate schema names and connections

Then continue with:
WRKMATCHREVIEW_170_Views_20251105
WRKMATCHREVIEW_180_StoredProcedures_20251105
WRKMATCHREVIEW_200_Data_20251105

SKP Configuration
1. Systems
Navigate to:
Catalog > Systems > Migration Working Server > Connections


Create Datastores and Connections
Ensure SQL Server connection is configured correctly
Verify visibility under:

Home > Admin > Connections
2. ADM Data Sources
Go to:
Syniti Construct > System Administration > Data Sources


Add new Data Source via Excel Integration: 300_GMR_Data_Sources
Configure:

Name: WRKMATCHREVIEW
Type: Syniti Connector
Connection: WRKMATCHREVIEW
Timeouts:

Connection: 100
Command: 900



✅ Validate and test connection

3. WebApps
Syniti Construct > System Administration > WebApps


Import via Excel: 310_GMR_WebApps
Validate
❌ Remove auto-created page:
MatchReview – Static


4. Groups

Remove auto-created groups
Load via Excel: 312_GMR_Groups

5. Menus

Remove WebApp switchboard menu
Load via Excel: 320_GMR_Menu


6. WebApps Catalog

Load via Excel: 321_GMR_WebApp_Catalogs


7. Catalogs

Load via Excel: 322_GMR_Catalogs


8. Catalog Phrases

Load via Excel: 323_GMR_Catalog_Phrases

9. Pages
📌 Important Notes:

All tables, views, and stored procedures must already exist
Unsupported:

Service Page Type (Metrics Xref)
Chart Page Type

Syniti Construct > System Administration > Pages

Import via Excel: 335_GMR_Pages

🔐 Security & Users

Managed via Match Review Content Group
Users maintained via API (Match Review User)
X020_ContentAll requires Batch Group assignments


📄 Additional Excel Integrations

| Component        | File                              |
| ---------------- | --------------------------------- |
| Page Columns     | 340\_GMR\_Page\_Columns           |
| Menu Links       | 350\_GMR\_Menu\_Links             |
| Group Pages      | 365\_GMR\_Group\_Pages            |
| Business Events  | 370\_GMR\_Page\_Events            |
| Validation Rules | 375\_GMR\_Page\_Validation\_Rules |
| Business Rules   | 380\_GMR\_Page\_Business\_Rules   |

🧭 Site Menu
Manually configure:

Page ID: MatchReview Homepage
Label: Match Review


🔑 Security Roles
Create manually:

X010_GMRAdmin
X010_GMRApprover
X010_GMRConstructPages
X010_GMRUser
X010_GMRPowerUser
X010_GMRPowerUserConfirm
X010_GMRPowerUserReject


🔗 Role to WebApp Group Mapping (Manual)
| Role                      | Group               |
| ------------------------- | ------------------- |
| X010\_GMRAdmin            | GMRAdmin            |
| X010\_GMRApprover         | GMRApprover         |
| X010\_GMRConstructPages   | GMRConstructPages   |
| X010\_GMRUser             | GMRUser             |
| X010\_GMRPowerUser        | GMRPowerUser        |
| X010\_GMRPowerUserConfirm | GMRPowerUserConfirm |
| X010\_GMRPowerUserReject  | GMRPowerUserReject  |


🔄 Orchestrate Workflows (Manual)
Required for Service Pages
Create workflows manually in Orchestrate

📊 Workflow: Xref & Metrics
Task 1: XREF
SQL
EXECUTE WRKMATCHREVIEW.dbo.webGMR_XREF``

Recreates xtGMR_XREF daily

Task 2: Metrics
SQL
EXECUTE WRKMATCHREVIEW.dbo.webGMR_MetricsIns

Inserts into ztGMR_Metrics

🕒 Schedule: Daily (night)

▶️ Initial Insert Workflow
Name:
GMR - MatchReview - Parameter - Process - Execute Initial Insert
SQL:
EXECUTE WRKMATCHREVIEW.dbo.webGMR_Selection_InitialRun :zCheckWithinGroup, :boaUserEmail

🔁 Delta Insert Workflow
Name:
GMR - MatchReview - Parameter - Process - Execute Delta Insert
SQL:
EXECUTE WRKMATCHREVIEW.dbo.webGMR_Selection_DeltaRun :zCheckWithinGroup, :boaUserEmail

👤 SKP User Extraction
SQL:
EXEC webKnowledgeTierExtract_GETAPIRESULTS_GETRESULTS_TABLENAME_Upd :TableName, :ExtractID
Stores users in WRKMATCHREVIEW.dbo.JSON_USERS



✅ Completion Checklist

 SQL scripts executed in order
 SAP DB references updated ✅
 Connection validated
 Data sources configured
 WebApp + Pages deployed
 Workflows created and scheduled
 Security roles configured
