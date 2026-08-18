# EUC Governance Self-Review: "Governed AI Assistant" (euc-spreadsheet-uplift)

**Subject:** Governance self-review of the `euc-spreadsheet-uplift` proof-of-concept (EUC control-pattern uplift) <sup>[1](#disclaimer)</sup>

**Coder version under review**: v1.3.2 (Commit: [`495a8b0`](https://github.com/VincentChong123/euc-spreadsheet-uplift/tree/495a8b00054e31e8776dc4ece6bfba0e8f901dac))

---

<summary><h2>Executive Summary</h2></summary>

The `euc-spreadsheet-uplift` proof-of-concept lets financial users delegate tasks from Google Sheets to a governed microservice backend, with the prompt authored in the cell note and every run written to an append-only audit record. It is a **control-pattern uplift** approach to EUC risk: keep the familiar grid, move the risk surface behind a governed gateway, and keep the records migration-ready.

---

<summary><h2>1. Control Matrix (Artifact & Lineage Proofs)</h2></summary>

### Status Definitions

<details open> <summary></summary>


| Symbol | Status | Details |
|:---:|:---|:---|
| 〇 | **Confirmed (Pass)** | Feature implemented, supported by explicit code artifacts, schema versioning, or function lineage. |
| ✕ | **Failed (Gap)** | Known control gap explicitly identified in the current architecture. |
| - | **TBC (To Be Confirmed)** | Control effectiveness requires further testing or business process alignment (Not fully proven by code alone). |

</details>

### Control Matrix

<details open> <summary></summary>


| # | EUC Principle | Control Objective | Check Result | Artifact / Lineage Proof (Code & Schema) | Residual Risk / Next Steps |
|:---|:---|:---|:---|:---|:---|
| **1** | **Data Architecture & Schema** | Ensure a single source of truth for data structures between EUC and backend. | - | **Schema Version:** [`specs/backlog/schema_version/ba_business_schema.csv`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/backlog/schema_version/ba_business_schema.csv) (v1→v3 evolution tracked).<br>**Artifact:** [`specs/google-sheets-api-gateway-contract.yaml`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/google-sheets-api-gateway-contract.yaml)<br>**Lineage Proof:** [`apps/google-sheets-ui/sync_spec_yaml_note_schema.py.generate_js_from_yaml()[8]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac/apps/google-sheets-ui/sync_spec_yaml_note_schema.py#L8) | *Unknown.* The backlog schema CSV is not programmatically enforced against the YAML contract. CI/CD validation required to prevent schema drift. |
| **2** | **Data Lineage & Provenance** | AI outputs must be traceable back to the specific run, prompt, and attempt. | 〇 | **Schema:** [`specs/prompt-records-schema.yaml`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/prompt-records-schema.yaml)<br>**Lineage Proof:** [`apps/ai_service/app/request_context.py.bind_request()[22]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//apps/ai_service/app/request_context.py#L22) enforces `request_id → run_id → attempt` provenance.<br>**Func Graph:** [`apps/google-sheets-ui/plugin_hitl_ai.js.processHitlAiBatch()[124]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//apps/google-sheets-ui/plugin_hitl_ai.js#L124) → API Gateway → AI Service. | *Medium.* Attribution currently relies on app logs; needs cryptographic signing for full non-repudiation. |
| **3** | **PII Egress & Security** | Prevent sensitive data from leaking from the EUC grid to external LLMs. | - | **Artifact:** [`specs/backlog/policies/ba_pii_rules_spec.csv`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/backlog/policies/ba_pii_rules_spec.csv)<br>**Func Graph:** [`apps/api_gateway/middleware/egressPiiGuardrail.mjs.egressPiiGuardrail()[61]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//apps/api_gateway/middleware/egressPiiGuardrail.mjs#L61) intercepts payload before LLM execution. | *Unknown.* Initial regex redaction works for structured data but fails open on parse errors. Needs DLP/NER for free-text. |
| **4** | **Model Guardrails (AI Governance)** | Prevent AI hallucinations or out-of-bounds actions. | 〇 | **Schema:** [`specs/guardrail.yaml`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/guardrail.yaml)<br>**Lineage Proof:** [`apps/ai_service/app/guardrails.py.check_output()[31]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//apps/ai_service/app/guardrails.py#L31) intercepts and validates boundaries before returning to the EUC. | *Low.* Output boundaries strictly typed. |
| **5** | **Error Governance & Integrity** | Standardize exception handling; prevent EUCs from swallowing errors. | 〇 | **Schema:** [`specs/error_codes.yaml`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/error_codes.yaml)<br>**Artifact:** [`specs/validate_error_codes.py.load_spec()[20]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//specs/validate_error_codes.py#L20)<br>**Lineage Proof:** Downstream systems receive standardized `__ERROR_*__` keys. | *Low.* Exception handling is normalized. |
| **6** | **Execution & Access Control** | Ensure AI operations require explicit human oversight and authentication. | ✕ | **Artifact:** [`apps/google-sheets-ui/plugin_hitl_ai.js.doPost()[411]`](https://github.com/VincentChong123/euc-spreadsheet-uplift/blob/495a8b00054e31e8776dc4ece6bfba0e8f901dac//apps/google-sheets-ui/plugin_hitl_ai.js#L411)<br>**Func Graph (Failure):** The `doPost(e)` path executes without payload authentication, creating an autonomous write path. | *High.* Must retire or gate the programmatic path with API keys / mTLS to guarantee human-in-the-loop. |
| **7** | **Data Ownership & Accountability** | Define clear ownership boundaries between business users (EUC) and IT (Backend). | - | *N/A (Business Process)* - The architecture supports separation, but policies must dictate who owns the AI prompt vs. the gateway logic. | *Unknown.* Requires organizational alignment and formal RACI matrix documentation. |

</details>

---

<summary><h2>2. Identifying the EUC</h2></summary>

Keeps Google Sheets as the UI to reduce user friction, shifting complex processing to a governed backend.

<summary><h2>3. Assessing the EUC Risk</h2></summary>

<details> <summary></summary>

Standard EUC risks (manual errors, poor lineage, weak auditability) are mitigated via:
*   **API Gateway:** Central chokepoint for PII controls and audit logs.
*   **AI Service:** Typed validation and output guardrails.
*   **Document Service:** Human-initiated finalization with native revision provenance.
*   **Bounded Change:** AI produces content, not actions. Write-scope is strictly code-enforced.

</details>

<summary><h2>4. Governing the EUC (Control-Pattern Uplift)</h2></summary>

Demonstrates **control-pattern uplift** by moving heavy processing to a governed backend. Complements, rather than replaces, full IT migration by keeping structured records migration-ready.

<summary><h2>5. Known Limitations & Next Controls</h2></summary>

<details open> <summary></summary>

*   **Execution Path:** Currently exposes an unauthenticated programmatic write path. *Fix:* Require API keys/mTLS to enforce human-in-the-loop.
*   **Gateway Exposure:** Public dev tunnel lacking service-level authentication. *Fix:* Restrict network egress and add caller authentication.
*   **PII Egress:** Regex-based, fails open. *Fix:* Implement DLP/NER and fail-closed logic.
*   **Attribution:** Log-based identity tracking. *Fix:* Propagate identity into signed artifact records.
*   **Records:** Append-only. *Fix:* Add tamper-evident hashing/signing.

</details>

---

<a id="disclaimer"></a>

**[1]** *Illustrative draft. This is a technical self-assessment of a personal proof-of-concept. The controls (immutability, provenance, bounded change) were designed around secure engineering principles, rather than a formal enterprise risk framework. It is not an official independent audit.*
