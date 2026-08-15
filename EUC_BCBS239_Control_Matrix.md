# EUC Risk Assessment & BCBS 239 Alignment Matrix

> *Illustrative draft. This is a self-review of a personal proof-of-concept. The controls were originally built from engineering instinct (immutability, provenance, bounded change). Any BCBS 239 readiness mapping is an AI-generated draft made after the build and is currently under review (temporarily removed from this document). It is not an official second-line audit.*

## Review Metadata (System of Record)

| Field | Detail |
|:---|:---|
| **EUC / Code Repo** | `euc-ai-governance` |
| **Code Hash Reviewed** | `23d661c55db5b368cd6bf64c17c5d4a58717f1f4` (or Tag: `v1.0.1`) |
| **Schema Version Reviewed** | `v2` (per `ba_business_schema.csv`) |
| **1LoD (First Line - Owner)** | Vincent Chong |
| **2LoD (Second Line - Reviewer)** | AGY (Antigravity AI Agent) |
| **2LoD Model Used** | Gemini 3.1 Pro (Low) |
| **2LoD Prompt Used** | *"from interviewer's perspective, what's the EUC identification/governance checklist according to data governance regulation..."* |
| **Date of Review** | August 15, 2026 |

---

**Project:** `doc-micro-access-ctr` (Governed AI Assistant)
**Purpose:** Consolidated governance checklist evaluating EUC controls, AI boundaries, and BCBS 239 readiness based on empirical artifacts, code lineage, and schema versioning.

## Status Definitions

| Symbol | Status | Details |
|:---:|:---|:---|
| 〇 | **Confirmed (Pass)** | Feature implemented, supported by explicit code artifacts, schema versioning, or function lineage. |
| ✕ | **Failed (Gap)** | Known control gap explicitly identified in the current architecture. |
| - | **TBC (To Be Confirmed)** | Control effectiveness requires further testing or business process alignment (Not fully proven by code alone). |

---

### Control Matrix

| # | BCBS 239 / EUC Principle | Control Objective | Check Result | Artifact / Lineage Proof (Code & Schema) | Residual Risk / Next Steps |
|:---|:---|:---|:---|:---|:---|
| **1** | **Data Architecture & Schema**<br>*(BCBS 239 PR 1 & 2)* | Ensure a single source of truth for data structures between EUC and backend. | 〇 **Confirmed** | **Schema Version:** `specs/ba_business_schema.csv` (v1→v2 evolution tracked).<br>**Artifact:** `specs/google-sheets-api-gateway-contract.yaml`<br>**Lineage Proof:** [`apps/google-sheets-ui/sync_spec_yaml_note_schema.py.generate_js_from_yaml()[8]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/google-sheets-ui/sync_spec_yaml_note_schema.py#L8) | *Low.* Scheme changes require developer deployment. |
| **2** | **Data Lineage & Provenance**<br>*(BCBS 239 PR 2 & 7)* | AI outputs must be traceable back to the specific run, prompt, and attempt. | 〇 **Confirmed** | **Schema:** `specs/prompt-records-schema.yaml`<br>**Lineage Proof:** [`apps/ai_service/app/request_context.py.bind_request()[22]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/ai_service/app/request_context.py#L22) enforces `request_id → run_id → attempt` provenance.<br>**Func Graph:** [`apps/google-sheets-ui/plugin_hitl_ai.js.processHitlAiBatch()[124]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/google-sheets-ui/plugin_hitl_ai.js#L124) → API Gateway → AI Service. | *Medium.* Attribution currently relies on app logs; needs cryptographic signing for full non-repudiation. |
| **3** | **PII Egress & Security**<br>*(EUC Privacy & Data Protection)* | Prevent sensitive data from leaking from the EUC grid to external LLMs. | **TBC** | **Artifact:** `specs/ba_pii_rules_spec.csv`<br>**Func Graph:** [`apps/api_gateway/middleware/egressPiiGuardrail.mjs.egressPiiGuardrail()[61]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/api_gateway/middleware/egressPiiGuardrail.mjs#L61) intercepts payload before LLM execution. | *Medium/High.* First-line regex redaction works for structured data but fails open on parse errors. Needs DLP/NER for free-text. |
| **4** | **Model Guardrails (AI Governance)**<br>*(Model Risk Management)* | Prevent AI hallucinations or out-of-bounds actions. | 〇 **Confirmed** | **Schema:** `specs/guardrail.yaml`<br>**Lineage Proof:** [`apps/ai_service/app/guardrails.py.check_output()[31]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/ai_service/app/guardrails.py#L31) intercepts and validates boundaries before returning to the EUC. | *Low.* Output boundaries strictly typed. |
| **5** | **Error Governance & Integrity**<br>*(BCBS 239 PR 3)* | Standardize exception handling; prevent EUCs from swallowing errors. | 〇 **Confirmed** | **Schema:** `specs/error_codes.yaml`<br>**Artifact:** [`specs/validate_error_codes.py.load_spec()[20]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/specs/validate_error_codes.py#L20)<br>**Lineage Proof:** Downstream systems receive standardized `__ERROR_*__` keys. | *Low.* Exception handling is normalized. |
| **6** | **Execution & Access Control**<br>*(Human-in-the-Loop, EUC Security)* | Ensure AI operations require explicit human oversight and authentication. | ✕ **Failed** | **Artifact:** [`apps/google-sheets-ui/plugin_hitl_ai.js.doPost()[411]`](https://github.com/VincentChong123/euc-ai-governance/blob/main/apps/google-sheets-ui/plugin_hitl_ai.js#L411)<br>**Func Graph (Failure):** The `doPost(e)` path executes without payload authentication, creating an autonomous write path. | *High.* Must retire or gate the programmatic path with API keys / mTLS to guarantee human-in-the-loop. |
| **7** | **Data Ownership & Accountability**<br>*(BCBS 239 PR 1)* | Define clear ownership boundaries between business users (EUC) and IT (Backend). | **TBC** | *N/A (Business Process)* - The architecture supports separation, but policies must dictate who owns the AI prompt vs. the gateway logic. | *Medium.* Requires organizational alignment and formal RACI matrix documentation. |
