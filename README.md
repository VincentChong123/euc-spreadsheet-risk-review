# EUC Spreadsheet Uplift - 1LoD Technical Control Assessment

> **Data Governance & Control Framework for AI-Driven EUCs**

This document assesses the technical controls implemented in this PoC from a 1LoD engineering perspective. The goal is to prepare the system for independent challenge and governance review by a 2LoD Risk Management function.

It evaluates the engineering implementation of a "Governed AI Assistant" against standard End-User Computing (EUC) risk controls (PII egress, data lineage, and schema drift).

## Architecture & Separation of Duties (SoD)

To facilitate strict Separation of Duties (SoD) between Engineering and Risk Management:
1. **The 1LoD Assessment (This Repo):** Contains the technical control matrices and self-assessments detailing how the engineering solution addresses risk requirements.
2. **The Engineering Implementation (The Submodule):** Contains the actual API gateway and AI service code.

The engineering codebase is linked here as a **Git Submodule** (`euc-spreadsheet-uplift/`). This ensures that the technical assessment is locked to a specific, immutable version of the engineering code, providing clear evidence for a subsequent 2LoD independent challenge.

## Key Documents

*   📋 **[EUC 1LoD Technical Control Matrix](EUC_risk_management_report.md)** — The primary 1LoD self-assessment document detailing the control status of data schemas, AI guardrails, PII redaction, and execution paths. Contains direct line-of-code evidence mapping for 2LoD review.
*   📁 **`euc-spreadsheet-uplift/`** — The engineering submodule containing the underlying Google Sheets UI, API Gateway, and AI Service.

[Version being reviewed][git_tagged_ver] [Commit hash][git_tagged_ver_hash]

[github url][git_tagged_ver_url]

---
*Prepared by: Vincent Chong*

[pinned-version]: https://github.com/VincentChong123/euc-spreadsheet-uplift/tree/b9fdc90d0432fe09c1a0cbb8f0fd2bc6e54abaee

[git_tagged_ver]: v1.2.1

[git_tagged_ver_hash]: b9fdc90

[git_tagged_ver_url]: https://github.com/VincentChong123/euc-spreadsheet-uplift/tree/b9fdc90d0432fe09c1a0cbb8f0fd2bc6e54abaee
