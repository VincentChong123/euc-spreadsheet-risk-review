# EUC Spreadsheet Uplift - 1LoD Technical Control Assessment

> **Data Governance & Control Framework for AI-Driven EUCs**

This document assesses the technical controls implemented in this PoC from a 1LoD engineering perspective. The goal is to prepare the system for independent challenge and governance review by a 2LoD Risk Management function.

It evaluates the engineering implementation of a "Governed AI Assistant" against **BCBS 239** principles and standard End-User Computing (EUC) risk controls (PII egress, data lineage, and schema drift).

## Architecture & Separation of Duties (SoD)

To facilitate strict Separation of Duties (SoD) between Engineering and Risk Management:
1. **The 1LoD Assessment (This Repo):** Contains the technical control matrices and self-assessments detailing how the engineering solution addresses risk requirements.
2. **The Engineering Implementation (The Submodule):** Contains the actual API gateway and AI service code.

The engineering codebase is linked here as a **Git Submodule** (`euc-spreadsheet-uplift/`). This ensures that the technical assessment is locked to a specific, immutable version of the engineering code, providing clear evidence for a subsequent 2LoD independent challenge.

## Key Documents

*   📋 **[EUC & BCBS 239 1LoD Technical Control Matrix](EUC_BCBS239_Control_Matrix.md)** — The primary 1LoD self-assessment document detailing the control status of data schemas, AI guardrails, PII redaction, and execution paths. Contains direct line-of-code evidence mapping for 2LoD review.
*   📁 **`euc-spreadsheet-uplift/`** — The engineering submodule containing the underlying Google Sheets UI, API Gateway, and AI Service.

---
*Prepared by: Vincent Chong*
