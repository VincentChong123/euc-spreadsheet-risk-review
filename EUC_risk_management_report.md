# EUC Governance Self-Review: "Governed AI Assistant" (doc-micro-access-ctr)

**From:** Self-review draft
**Date:** July 30, 2026
**Subject:** Governance self-review of the `doc-micro-access-ctr` proof-of-concept (EUC control-pattern uplift)

> *Illustrative draft. This is a self-review of a personal proof-of-concept. The controls were originally built from engineering instinct (immutability, provenance, bounded change). It is not an official second-line audit.*

---

## Executive Summary (1-Minute Read)

The `doc-micro-access-ctr` proof-of-concept lets financial users delegate tasks from Google Sheets to a governed microservice backend, with the prompt authored in the cell note and every run written to an append-only audit record. It is a **control-pattern uplift** approach to EUC risk: keep the familiar grid, move the risk surface behind a governed gateway, and keep the records migration-ready.



---

## 1. Identifying the EUC
The project identifies Google Sheets as the critical EUC frontend. Rather than migrating users to an unfamiliar platform (which often triggers resistance and shadow IT), it keeps the spreadsheet as the UI and shifts processing to a governed backend, bridging informal EUCs and governed IT.

## 2. Assessing the EUC Risk
Standard EUCs carry manual-error risk, poor data lineage, and weak auditability. The design mitigates these:
*   **API gateway:** a chokepoint for PII-egress control and audit trails.
*   **AI service:** typed request/response validation with output guardrails (refusal / length checks).
*   **Document service:** finalization is human-initiated, and each record carries a reference to native revision history for provenance.
*   **Bounded change by design:** the model produces content, not actions; write-scope and context selection are enforced in code rather than trusted to the model, so change and exposure stay bounded.

## 3. Governing the EUC — control-pattern uplift
This proof-of-concept demonstrates EUC **control-pattern uplift** via AI-driven transformation: it moves heavy processing to a governed backend and enforces error governance, while keeping the familiar grid for end users. It is a complement to migration, not a substitute: for critical, stable processes, migration to a robust IT solution remains the right endpoint, and because the governed records live in the backend, this design keeps that migration path open.

## 4. Known limitations & next controls
This is a proof-of-concept; its controls are first-line, with hardening planned. Stated plainly so the gaps are owned, not hidden:

*   **Execution path (ungated `doPost` write):** the PoC exposes both a human-triggered and a programmatic execution path to the *same* cell-write logic. The interactive path (`onGuiIconClick` → `processHitlAiBatch`) runs container-bound **as the active user**, so its writes obey that user's own Workspace cell/sheet protection. The programmatic path — the Apps Script `doPost(e)` web-app endpoint in `apps/google-sheets-ui/plugin_hitl_ai.js` — routes to the identical `processHitlAiBatch` write path and performs **no authentication on the payload** (it validates only that `sheet`/`range` are present). This endpoint was **actually deployed** as an Apps Script web app (a live `/exec` URL existed under its associated GCP project), with its downstream calls routed to the locally-hosted API gateway over the ngrok tunnel (see *Gateway exposure* below). So this was a **live, unauthenticated write path**, not a latent one — the ungoverned-AI-output risk this PoC is about, on the one path where human-in-the-loop is *intended* but not *enforced*. The residual blast radius depends on the deployment's access and execute-as settings (who may invoke it, and whose identity the writes run as), which should be recorded explicitly. Planned: retire or gate the programmatic path (caller authentication + human confirmation) so human-in-the-loop is a guaranteed property with no autonomous trigger.
*   **Gateway exposure:** the reference deployment fronts the API gateway over a public dev tunnel with no service-level authentication — a development convenience, not a production posture. The gateway enforces PII-egress and audit controls, but does not yet authenticate its callers, so those controls sit on an open boundary. Planned: caller authentication at the gateway (API key / mTLS) plus network egress restriction, so the chokepoint controls sit behind an authenticated perimeter.
*   **PII egress:** first-line regex on structured identifiers; fails open on a parse error. Planned: free-text DLP / NER and fail-closed handling.
*   **Attribution:** reference-based — the export stamps a Drive revision ID + timestamp that resolves to native revision history; the finalizer's identity is captured in an application log, not the artifact. Planned: propagate the finalizing user into an append-only sign-off record and verify identity at the service (not trust the gateway assertion).
*   **Records:** append-only and attributed, not signed or hashed. Planned: tamper-evidence (signing / hashing) if a DPO assessment requires it.


## 5. Control Matrix (Artifact & Lineage Proofs)

### Status Definitions

| Symbol | Status | Details |
|:---:|:---|:---|
| 〇 | **Confirmed (Pass)** | Feature implemented, supported by explicit code artifacts, schema versioning, or function lineage. |
| ✕ | **Failed (Gap)** | Known control gap explicitly identified in the current architecture. |
| - | **TBC (To Be Confirmed)** | Control effectiveness requires further testing or business process alignment (Not fully proven by code alone). |

### Control Matrix

| # | EUC Principle | Control Objective | Check Result | Artifact / Lineage Proof (Code & Schema) | Residual Risk / Next Steps |
|:---|:---|:---|:---|:---|:---|
| **1** | **Data Architecture & Schema** | Ensure a single source of truth for data structures between EUC and backend. | 〇 | **Schema Version:** `specs/ba_business_schema.csv` (v1→v3 evolution tracked).<br>**Artifact:** `specs/google-sheets-api-gateway-contract.yaml`<br>**Lineage Proof:** [`apps/google-sheets-ui/sync_spec_yaml_note_schema.py.generate_js_from_yaml()[8]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/google-sheets-ui/sync_spec_yaml_note_schema.py#L8) | *Low.* Scheme changes require developer deployment. |
| **2** | **Data Lineage & Provenance** | AI outputs must be traceable back to the specific run, prompt, and attempt. | 〇 | **Schema:** `specs/prompt-records-schema.yaml`<br>**Lineage Proof:** [`apps/ai_service/app/request_context.py.bind_request()[22]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/ai_service/app/request_context.py#L22) enforces `request_id → run_id → attempt` provenance.<br>**Func Graph:** [`apps/google-sheets-ui/plugin_hitl_ai.js.processHitlAiBatch()[124]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/google-sheets-ui/plugin_hitl_ai.js#L124) → API Gateway → AI Service. | *Medium.* Attribution currently relies on app logs; needs cryptographic signing for full non-repudiation. |
| **3** | **PII Egress & Security** | Prevent sensitive data from leaking from the EUC grid to external LLMs. | - | **Artifact:** `specs/ba_pii_rules_spec.csv`<br>**Func Graph:** [`apps/api_gateway/middleware/egressPiiGuardrail.mjs.egressPiiGuardrail()[61]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/api_gateway/middleware/egressPiiGuardrail.mjs#L61) intercepts payload before LLM execution. | *Medium/High.* First-line regex redaction works for structured data but fails open on parse errors. Needs DLP/NER for free-text. |
| **4** | **Model Guardrails (AI Governance)** | Prevent AI hallucinations or out-of-bounds actions. | 〇 | **Schema:** `specs/guardrail.yaml`<br>**Lineage Proof:** [`apps/ai_service/app/guardrails.py.check_output()[31]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/ai_service/app/guardrails.py#L31) intercepts and validates boundaries before returning to the EUC. | *Low.* Output boundaries strictly typed. |
| **5** | **Error Governance & Integrity** | Standardize exception handling; prevent EUCs from swallowing errors. | 〇 | **Schema:** `specs/error_codes.yaml`<br>**Artifact:** [`specs/validate_error_codes.py.load_spec()[20]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/specs/validate_error_codes.py#L20)<br>**Lineage Proof:** Downstream systems receive standardized `__ERROR_*__` keys. | *Low.* Exception handling is normalized. |
| **6** | **Execution & Access Control** | Ensure AI operations require explicit human oversight and authentication. | ✕ | **Artifact:** [`apps/google-sheets-ui/plugin_hitl_ai.js.doPost()[411]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/main/apps/google-sheets-ui/plugin_hitl_ai.js#L411)<br>**Func Graph (Failure):** The `doPost(e)` path executes without payload authentication, creating an autonomous write path. | *High.* Must retire or gate the programmatic path with API keys / mTLS to guarantee human-in-the-loop. |
| **7** | **Data Ownership & Accountability** | Define clear ownership boundaries between business users (EUC) and IT (Backend). | - | *N/A (Business Process)* - The architecture supports separation, but policies must dictate who owns the AI prompt vs. the gateway logic. | *Medium.* Requires organizational alignment and formal RACI matrix documentation. |

[pinned-version]: https://github.com/VincentChong123/euc-spreadsheet-uplift/tree/b9fdc90d0432fe09c1a0cbb8f0fd2bc6e54abaee
