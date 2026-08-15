# EUC Spreadsheet Risk Review (2LoD)

> **Data Governance & Control Framework for AI-Driven EUCs**

This repository serves as the **Second Line of Defense (2LoD)** governance layer for auditing AI-enabled spreadsheet operations. It evaluates the engineering implementation of a "Governed AI Assistant" against **BCBS 239** principles and standard End-User Computing (EUC) risk controls (PII egress, data lineage, and schema drift).

## Why this Architecture? (Separation of Duties)

To enforce strict Separation of Duties (SoD) between Engineering and Risk Management:
1. **The 2LoD Governance Repo (This Repo):** Contains the audit matrices, risk assessments, and policies.
2. **The 1LoD Engineering Repo (The Submodule):** Contains the actual API gateway and AI service code. 

The engineering codebase is linked here as a **Git Submodule** (`euc-spreadsheet-uplift/`). This ensures that risk reviews are cryptographically locked to a specific, immutable version of the engineering code without forcing risk officers to commit paperwork into the production codebase.

## Key Documents

*   📋 **[EUC & BCBS 239 Control Matrix](EUC_BCBS239_Control_Matrix.md)** — The primary audit document detailing the control status of data schemas, AI guardrails, PII redaction, and execution paths. Contains direct line-of-code evidence mapping.
*   📁 **`euc-spreadsheet-uplift/`** — The engineering submodule containing the underlying Google Sheets UI, API Gateway, and AI Service being audited.

---
*Prepared by: Vincent Chong*
