# Framework Kit — AI Agent Integration Guide

Bộ công cụ (Framework Kit) định hướng và kiểm soát chất lượng hoạt động của AI Agent (như Claude Code, Cursor, Windsurf) dựa trên triết lý **Spec-Driven Design (SDD)**, **Quality Gates**, và **Graph-based Orchestration**.

Framework tách biệt tri thức làm 3 trục độc lập để tối ưu hóa Context Budget và ngăn chặn AI ảo tưởng (hallucination):
*   **Rule (WHAT)** — Kiến thức tĩnh (Naming convention, Architecture, Coding style).
*   **Skill (HOW)** — Quy trình thực thi hành động (Checklist, các bước làm TDD, Debugging...).
*   **Workflow (WHEN/NEXT)** — Luồng điều phối các bước đi và xử lý lỗi.

**Current release: 0.8.0**

Bản 0.8 đưa kit vào sử dụng thực tế trên Codex với `uniclass-mode` làm cửa vào chính, flow PO–Dev–QC có design freeze, skill contract thống nhất và comment firewall chống prompt ẩn trong source.

Người mới nên bắt đầu từ [INSTALL.md](INSTALL.md), sau đó dùng [GUIDE.md](GUIDE.md) và lệnh `uniclass-mode`.

---

## 1. Triết Lý Phân Chia Trách Nhiệm (Core & Extension)

Để đảm bảo bộ kit luôn tinh gọn (lean) và dễ mở rộng sang mọi techstack mà không bị phình to (bloated), framework hoạt động theo mô hình **Core Engine & Architecture Plugins**:

| Kit Cung Cấp (Bắt buộc / Sẵn có) | Dev / Team Tự Viết (Theo dự án & stack) |
| :--- | :--- |
| **Cơ chế Phân giải Động:**<br/>Cú pháp `{stack}` và tự động nạp rules qua `requires_rules` trong Skills. | **Cấu trúc Kiến trúc (`rules/{stack}/architecture.mdc`):**<br/>Quy định layers, DI, naming cụ thể của dự án (ví dụ: Controller $\rightarrow$ Service $\rightarrow$ Repo). |
| **Global Baselines (Chất lượng toàn cục):**<br/>Bảo mật (`security-baseline.mdc`) và SDD Gate (`sdd-gate.mdc`). | **Quy chuẩn Kiểm thử (`rules/{stack}/test-patterns.mdc`):**<br/>Cách cấu hình test runner, mock data, annotations của ngôn ngữ đang dùng. |
| **Quy trình Hành động (Stack-agnostic Skills):**<br/>Quy trình chạy TDD, BDD, Code Review, Debugging,... | **Cấu hình Runtime (`project-context.yaml`):**<br/>Khai báo stack, QC engine, source directories, và file extensions của dự án. |
| **Templates & Format Rules:**<br/>Các file mẫu (`plan-template.md`, `principles-template.md`, `spec-template.md`...) và định dạng quy chuẩn MDC. | **Nguyên tắc Dự án (`docs/principles.md`):**<br/>Các quy định đặc thù (MUST/MUST NOT) riêng biệt của dự án hoặc của doanh nghiệp. |

---

## 2. Sơ Đồ Hoạt Động Tổng Thể (Workflows & Quality Gates)

Dưới đây là sơ đồ tổng thể mô tả cách thức vận hành và sự phối hợp giữa **Developer/Agent**, **Specs**, **Code/Test**, và các **Quality Gates** của framework:

```mermaid
graph TD
    Start(["1. Nhận Ticket / Request"]) --> Route{"2. Intent Router\nrouter.yaml"}

    Route -->|Match Keyword| LoadSkill["3. Nạp Skill tương ứng\nskills/*/SKILL.md"]
    Route -->|Không Match| Fallback["3. Fallback: Free Match\nYêu cầu giải trình lý do"] --> LoadSkill

    LoadSkill --> LoadRules["4. Resolve stack\nNạp Rules tĩnh tương ứng\nrules/_global/* + rules/stack/*"]

    LoadRules --> TrackSelect{"5. Chọn Track\nworkflows/canonical-flow.md"}

    %% Standard Track %%
    TrackSelect -->|Standard Track| Brief["6a. Product Brief\ndocs/specs/feature.md"]
    Brief --> BDD["6b. BDD Spec\ndocs/specs/bdd/UC.feature\nGiven-When-Then"]
    BDD --> TechDesign["6c. Technical Design\ntech-design/UC-tech.md\nAPI, DB, Concurrency"]
    TechDesign --> PlanBreakdown["7. Lập Kế Hoạch\nplan-template.md\nRisk, Concurrency, Tasks"]

    %% Fast Track %%
    TrackSelect -->|Fast Track\nMarker: fast-track| PlanFast["6. Lập Kế Hoạch rút gọn"]
    PlanFast --> TDDCycle

    %% Hotfix Track %%
    TrackSelect -->|Hotfix Track\nMarker: hotfix| BugFlow["6. Phân loại lỗi\nbug-flow"]
    BugFlow --> TDDCycle

    PlanBreakdown --> TDDCycle["8. Bắt đầu TDD"]

    subgraph TDDLoop ["Vòng lặp Code & Test"]
        TDDCycle --> Red["8.1 Viết Test Fail\nProve-It Pattern nếu fix bug"]
        Red --> Green["8.2 Viết code tối thiểu\nđể test Pass"]
        Green --> Refactor2["8.3 Tối ưu hóa code\nĐối chiếu Rules/Architecture"]
        Refactor2 --> LogProgress["8.4 Ghi progress log\nnote.md trong work package"]
    end

    LogProgress -->|Task tiếp theo| TDDCycle
    LogProgress -->|Tất cả tasks done| GovernanceChecks{"9. Run Governance checks\ngovernance-check.sh"}

    subgraph QualityGates ["Hệ thống Quality Gates"]
        GovernanceChecks --> GateStack["validate-stack.sh\nKiểm tra stack rules"]
        GovernanceChecks --> GateSDD["validate-sdd-gate.sh\nKiểm tra Spec/BDD khớp code"]
    end

    GateStack -->|FAIL| FixGate["10. Quay lại step gần nhất\nsửa nguyên nhân gốc"]
    GateSDD -->|FAIL| FixGate
    FixGate --> TDDCycle

    GateStack & GateSDD -->|ALL PASS| DevSelfPass["11. dev_selftest: pass"]
    DevSelfPass --> QCRun["12. QC Automation\nqc-automation"]
    QCRun -->|FAIL| BugFlow
    QCRun -->|PASS| QCStatusPass["13. qc_status: pass"]

    QCStatusPass --> Shipping["14. Deploy / Release\nshipping"]
    Shipping --> End(["15. Merge PR & Ship thành công"])

    classDef start_end fill:#e1f5fe,stroke:#01579b,stroke-width:2px;
    classDef decision fill:#fff9c4,stroke:#fbc02d,stroke-width:2px;
    classDef process fill:#e8f5e9,stroke:#2e7d32,stroke-width:1px;

    class Start,End start_end;
    class Route,TrackSelect,GovernanceChecks decision;
    class LoadSkill,LoadRules,Brief,BDD,TechDesign,PlanBreakdown,PlanFast,BugFlow,TDDCycle,Red,Green,Refactor2,LogProgress,GateStack,GateSDD,DevSelfPass,QCRun,QCStatusPass,Shipping,FixGate process;
```

---

## 3. Các Tuyến Phát Triển (Delivery Tracks)

> Chi tiết đầy đủ: [`workflows/canonical-flow.md`](workflows/canonical-flow.md)
> Không chắc đang ở bước nào → gõ **"giờ làm gì?"** để gọi skill `next-step`.

---

### A. Standard Track — Feature mới / thay đổi logic nghiệp vụ

**Khi nào dùng:** Tính năng mới, thay đổi API/DB, logic quan trọng.

**Flow:**
```
product-discovery → brainstorming → spec-driven-development
  → clarify-spec → bdd-specification → tech-docs → writing-plans
  → spec-analyze
  → executing-plans  [mỗi task: tdd → review 2 tầng → progress-logging]
  → code-review → qc-automation → shipping
```

**Cách gọi từng bước qua chat:**

| Bước | Nói với agent |
|------|--------------|
| Khám phá yêu cầu | `"khám phá yêu cầu"` hoặc `"product discovery"` |
| Viết Product Brief | `"viết Product Brief cho <tính năng>"` |
| Viết BDD spec | `"viết BDD spec cho <UC-ID>"` |
| Làm rõ spec | `"clarify spec"` hoặc `"làm rõ spec <UC-ID>"` |
| Thiết kế kỹ thuật | `"tech design cho <UC-ID>"` |
| Lập kế hoạch task | `"lập kế hoạch"` hoặc `"writing plans"` |
| Kiểm nhất quán spec ↔ plan | `"spec analyze"` |
| Implement cả plan | `"thực thi plan"` (inline) hoặc `"thực thi plan bằng subagent"` |
| Implement 1 task (TDD) | `"bắt đầu TDD task T00<n>"` |
| Review code | `"review code"` |
| Chạy QC | `"qc automation"` |
| Deploy | `"ship"` hoặc `"deploy checklist"` |

**Gate bắt buộc trước merge:**
```bash
bash scripts/governance-check.sh
```

---

### B. Fast Track — Thay đổi nhỏ, rủi ro thấp (< 30 phút)

**Khi nào dùng:** Sửa UI copy, config, typo, style — không đổi logic nghiệp vụ.

**Flow:**
```
brainstorming (rút gọn) → writing-plans → executing-plans (inline) / tdd → code-review → shipping
```

**Cách kích hoạt:** Thêm tag `[fast-track]` vào commit message hoặc PR title — SDD gate tự động bỏ qua.

```bash
git commit -m "fix: update button label [fast-track]"
```

**Gọi qua chat:** Nói thẳng việc cần làm, agent sẽ bỏ qua spec pipeline:
```
"fix nhanh: đổi label nút Submit thành Lưu [fast-track]"
```

---

### C. Hotfix Track — Sự cố production khẩn cấp

**Khi nào dùng:** Bug production, downtime, data sai — cần fix ngay.

**Flow:**
```
bug-flow (triage) → debugging / root-cause-tracing
  → tdd (repro test & sửa lỗi) → code-review → qc (focused) → shipping
```

**Cách kích hoạt:** Thêm tag `[hotfix]` — toàn bộ discovery pipeline bỏ qua.

```bash
git commit -m "fix: resolve null pointer in payment service [hotfix]"
```

**Gọi qua chat:**
```
"bug production: <mô tả triệu chứng> [hotfix]"
"phân tích log: <paste log> [hotfix]"
```

> **Lưu ý:** Hotfix vẫn bắt buộc viết repro test FAIL trước khi sửa (Prove-It Pattern) và chạy `governance-check.sh` trước khi merge.

---

## 4. Các Vai Trò & Personas Của Agent (`agents/`)

Bộ kit thiết kế sẵn các Agent Persona chuyên biệt để phân rã và kiểm định chất lượng chéo (Cross-verification):

1.  **Developer (`developer.md`):** Hiện thực hóa feature từ spec — lập kế hoạch, parallel execution, TDD, cập nhật `dev_selftest`.
2.  **Debugger (`debugger.md`):** Phân tích log, trace call stack qua nhiều layer, xác định root cause và sửa lỗi theo Prove-It Pattern.
3.  **Code Reviewer (`code-reviewer.md`):** Kiểm tra mã nguồn trên 5 trục chất lượng (Kiến trúc, Hiệu năng, Bảo mật, Khả năng test, và Naming). Đóng vai trò kiểm duyệt trước khi merge.
4.  **Tester (`tester.md`):** Đọc BDD spec, lên kịch bản test suite động, kiểm tra các trường hợp biên và Edge cases.
5.  **Test Engineer (`test-engineer.md`):** Chuyên thiết kế cấu trúc test suite tự động, phân tích khoảng trống độ phủ test (Coverage Gap Analysis).
6.  **Security Auditor (`security-auditor.md`):** Rà soát bảo mật tĩnh, Threat Modeling, quét OWASP Top 10 và các rò rỉ secret key.
7.  **Web Performance Auditor (`web-performance-auditor.md`):** Audit Core Web Vitals, đo lường độ trễ (latency), N+1 queries và tối ưu hóa tài nguyên.
8.  **Solution Architect (`solution-architect.md`):** Thiết kế kiến trúc, module boundary, data model, integration pattern và ADR — đầu ra là design doc, không phải code.
9.  **Orchestrator (`orchestrator.md`):** Điều phối task đa domain — phân rã, delegate cho persona chuyên biệt, theo dõi gate/trạng thái và tổng hợp kết quả.

---

## 5. Hướng Dẫn Cài Đặt & Khởi Đầu Nhanh (Setup & Onboarding)

Để tích hợp và vận hành bộ công cụ `uniclass-workflow` trên máy tính và dự án của bạn, vui lòng tham khảo các tài liệu chuyên biệt sau:

1. **Cài đặt & Thiết lập Môi trường**: Xem [INSTALL.md](INSTALL.md) để cài đặt các tiền đề (`bash`, `jq`) và cài đặt plugin global cho Claude Code (hoặc nhúng cục bộ cho các IDE khác như Cursor, Windsurf).
2. **Khởi tạo Dự án Mới**: Xem [QUICKSTART.md](QUICKSTART.md) để biết cách thiết lập cấu hình dự án (`project-context.yaml`, `CLAUDE.md`, Git hooks) và chạy thử nghiệm tính năng Smoke Test.
3. **Hướng dẫn Sử dụng Chi tiết**: Xem [GUIDE.md](GUIDE.md) để nắm rõ quy trình làm việc hàng ngày của developer, các Skill có sẵn và cách tự tùy biến rule hoặc thêm skill mới.

---

## 6. Hệ Thống Kiểm Tra Tự Động (Quality Gates Scripts)

Chạy script kiểm duyệt trước khi merge Pull Request:
```bash
bash scripts/governance-check.sh
```
Lệnh này sẽ kích hoạt tuần tự:
*   `validate-stack.sh`: Đảm bảo toàn bộ quy tắc thiết kế stack đã được chuẩn bị đầy đủ.
*   `validate-sdd-gate.sh`: Đảm bảo mọi thay đổi code đều có tài liệu Spec/BDD đi kèm (chống trôi spec).
*   `validate-context-state.sh`: Ship gate — `dev_selftest` phải `pass`, `qc_status` là `pass` hoặc `na` (`REQUIRE_QC=1` để bắt buộc `pass`), kèm hygiene của `plan.md` / `note.md`.
*   `validate-no-agent-instruction-comments.sh`: Chặn comment mới có dấu hiệu prompt, AI-slop hoặc chỉ dẫn ngầm cho agent khác.

---

## 7. Quy Tắc Bảo Vệ Nhánh (Branch Protection Rules)

Để tránh làm hỏng các môi trường quan trọng (Production/Staging), framework thiết lập chốt chặn cứng:
*   **Nhánh bảo vệ:** `master`, `main`, và `test`.
*   **Quy định:** Agent và Developer **tuyệt đối không được phép commit trực tiếp** lên các nhánh này.
*   Mọi nhánh làm việc **tạo từ `master`**, đưa qua Pull Request.
*   **Luồng:** `feature/*` → PR vào `test` (QC sớm) → được chốt thì merge vào `release/vX.Y.Z` (cắt từ `master`) → PR vào `master`. `test` là nhánh nháp, **không bao giờ merge `test` lên `master`** hay vào nhánh feature.
*   **Back-merge:** mỗi lần `master` đổi (release/hotfix) → PR `master` → `test` (tự động bằng `templates/ci/back-merge.yml`).
*   **Enforcement:** hook agent `hooks/git-guard` chặn lệnh git sai luồng trước khi AI Agent chạy; hook `pre-commit` chặn commit trực tiếp; `scripts/validate-branch-flow.sh` (trong `governance-check.sh`, CI: `templates/ci/branch-flow.yml`) chặn nhánh chứa code của `test` và cảnh báo `test` thiếu code `master`.
*   Quy ước: `rules/_global/git-safety.mdc` · Thủ tục (conflict, cắt release, gỡ feature lỗi): skill `git-workflow`.

---

## 8. Chọn Model Cho Agent

*   Mỗi agent trong `agents/*.md` có `model:` mặc định (opus cho solution-architect / code-reviewer / security-auditor / orchestrator; sonnet cho các agent còn lại).
*   Project chọn profile `economy | balanced | quality` (và `overrides` cho từng agent) trong mục `agent_models` của `project-context.yaml` — skill `onboarding` hỏi 1 câu lúc setup.
*   Skill `executing-plans` và agent `orchestrator` truyền `model` tường minh mỗi lần dispatch; fix loop vòng ≥2 tự nâng 1 bậc, review cuối luôn opus.
*   Quy ước: `rules/_global/agent-models.mdc`. Không chép agent vào `.claude/agents/` chỉ để đổi model.
