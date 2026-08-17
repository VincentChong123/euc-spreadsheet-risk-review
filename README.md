# EUC Spreadsheet Uplift - Risk Review

A technical engineering assessment of controls for AI-Driven EUCs, preparing the system for an independent Risk Management review.

## Assessment Flow

```mermaid
flowchart LR
    Contracts["Contracts (Specs)"]
    Devs["Devs (Implementation)"]
    RiskReview["Risk Review"]

    Contracts --> Devs
    Devs --> RiskReview

    click Contracts "./euc-spreadsheet-uplift/specs/README.md" "View Contracts"
    click Devs "./euc-spreadsheet-uplift/README.md" "View Engineering Repository"
    click RiskReview "./EUC_risk_management_report.md" "View Risk Report"
```

## Key Documents

* **[Contracts](./euc-spreadsheet-uplift/specs/README.md)**: Specifications and guardrails for the system.
* **[Devs](https://github.com/VincentChong123/euc-spreadsheet-uplift)**: The underlying Google Sheets UI, API Gateway, and AI Service codebase.
* **[Risk Review](./EUC_risk_management_report.md)**: The technical control matrix detailing execution paths, data lineage, and PII redaction.

---
*Prepared by: Vincent Chong*
