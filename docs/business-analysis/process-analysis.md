# Process Analysis | PA-001 | v1.0
**As-Is is hypothetical; To-Be combines implemented components and planned improvements.**

## As-Is: manual reporting
```mermaid
flowchart TD
 A[Analyst downloads JSON] --> B[Manually prepares dataset]
 B --> C[Checks data]
 C --> D[Builds or updates report]
 D --> E[Stakeholder reviews report]
```
Pain points: repeated preparation, inconsistent transformations, delays, limited processing history. Actual baseline timings are not available.

## To-Be: automated ingestion and controlled reporting
```mermaid
flowchart TD
 A[Scheduled Python job] --> B[Download and parse JSON]
 B --> C{Match ID and hash changed?}
 C -->|New or changed| D[Load MariaDB]
 C -->|Unchanged| E[Skip]
 D --> F[SQL validation]
 E --> F
 F --> G[Manual Power BI refresh]
 G --> H[Stakeholder reviews report]
 A -.-> I[Planned run history and failure monitoring]
 D -.-> I
```

## Gap analysis
| Area | As-Is assumption | To-Be capability | Status |
|---|---|---|---|
| Extraction | Manual | Scheduled Python | Implemented per project history |
| Reprocessing | Repeated full preparation | Hash-based change detection | Implemented; changed-file test pending |
| Storage | Fragmented files | Relational database | Implemented |
| Validation | Ad hoc | SQL integrity and reconciliation | In progress |
| Monitoring | Limited | Timestamped history and missed-run checks | Pending enhancement |
| Reporting | Manual preparation | Power BI Import with controlled refresh | In progress |

The process still requires database availability and manual report refresh. Automated report refresh is out of scope for v1.0. Validate process improvements with the charter success criteria before claiming benefits.
