---
name: canonical-flow
role: all
---

# Canonical Flow — Single source of truth

File workflow duy nhất của kit — gộp điều hướng track, ownership theo vai trò, gates, Definition of Done và Failure Recovery Map.

## Chọn Track ở điểm vào

| Track | Khi dùng | Đánh dấu commit/PR |
|-------|----------|--------------------|
| **Standard** | Feature mới, business logic, API/DB, thay đổi lớn | — |
| **Fast** | Copy, config, UI fix nhỏ (< 30 phút, không đổi behavior chính) | `[fast-track]` |
| **Bug (QC / staging)** | Bug phát hiện trong dev/QC/staging cần chốt tác động & đồng bộ tài liệu | — |
| **Hotfix** | Production incident cần sửa gấp | `[hotfix]` |

## Spec & Design pipeline (3 lớp — trọng tâm System Design)

| Lớp | Skill | Artifact | Mức độ | Trả lời câu hỏi |
|-----|-------|----------|--------|-----------------|
| 1. Product Brief | spec-driven-development | `docs/specs/modules/<module>/<spec>.md` | Core (standard) | **Cái gì, vì sao, done khi nào?** (scope, boundaries) |
| 2. Behavior | bdd-specification | `docs/specs/bdd/{UC-ID}.feature` | Core (standard) | **Hệ thống làm gì?** (Given/When/Then) |
| 3. System Design | tech-docs | `docs/specs/tech-design/{UC-ID}-tech-design.md` | **Core (standard)** | **Kiến trúc, module boundary, data model, failure modes & trade-off (ADR)?** |

Thứ tự chuẩn (standard track): **Product Brief → BDD → System Design (`tech-docs`) → Plan → Design Review (`spec-analyze`) → Build (`tdd`)**

## Kỷ luật xuyên suốt (mọi track)

| Kỷ luật | Skill | Luật |
|---------|-------|------|
| Kiểm skill trước mọi hành động | `using-kit` | ≥1% khả năng áp dụng → load skill (hook session-start nạp sẵn) |
| Bằng chứng trước tuyên bố | `verification-before-completion` | Chưa chạy lệnh verify trong message này → không được nói "xong/pass" |
| Test trước code | `tdd` | Code viết trước test → xóa, viết lại |
| Root cause trước fix | `debugging` | Không sửa đoán; ≥3 fix fail → nghi kiến trúc |
| Principles là luật | `writing-plans`, `spec-analyze` | Vi phạm MUST trong `docs/principles.md` = CRITICAL |

> **Doc scoping:** spec ổn định ở `docs/specs/modules/<module>/`; artifact thực thi (plan, checklist, note, bugs) gom vào `docs/work/<KEY>-<slug>/`, bắt đầu từ `_context.md`. Xem `rules/_global/doc-scoping.mdc`.

## Full flow (standard track)

> Các bước có `(optional)` chỉ chạy khi cần — không bắt buộc với mọi task.

```
(optional) product-discovery     [Tech Lead/PO — khi onboard/chưa rõ codebase]
  → po-delivery-flow             [PO — PRD review/refine, ownership, source-of-truth handoff]
  → brainstorming                [PO + Dev — chốt ý định, ngắn gọn nếu yêu cầu đã rõ]
  → spec-driven-development      [PO + Dev — Product Brief; đánh [NEEDS CLARIFICATION] nếu còn mờ]
  → (optional) clarify-spec      [PO + Dev — ≤5 câu hỏi gỡ hết marker]
  → bdd-specification            [PO + Dev — Behavior spec (.feature)]
  → tech-docs                    [SA/Dev — System Design: ADR, module boundary, data model, failure modes]
  → writing-plans                [Dev — Principles Check + task T0xx, [P], Covers: FR/SC]
  → spec-analyze                 [SA/Dev — Architecture & Design Review (read-only), CRITICAL chặn implement]
  → executing-plans              [Dev — mỗi task: tdd → review 2 tầng (spec → quality) → progress-logging]
  → code-review                  [Dev/Lead — cập nhật dev_selftest: pass]
  → design-freeze                [PO + Tech/Dev + QC — chốt artifact và QC scope]
  → (optional) qc-automation     [Tester — chỉ sau design_freeze: true, cập nhật qc_status: pass]
  → shipping                     [Lead/Dev — PR, merge, deploy]
```

## Fast track (< 30 phút, scope rõ, rủi ro thấp)

```
brainstorming (rút gọn) → writing-plans (rút gọn) → executing-plans (inline) / tdd → code-review → shipping
```

- Bỏ qua Product Brief/BDD/Tech Design nếu không đổi behavior chính
- Commit/PR ghi `[fast-track]` để SDD gate biết

## Bug track (bug từ QC / staging — có chốt & đồng bộ tài liệu)

```
1. Triage & Root Cause (bug-flow)      [Đọc Spec/Tech Design/Code → phân loại Code/Design/Spec/Test/Env]
2. Impact Analysis & Alignment Gate    [BẮT BUỘC trước khi sửa code: liệt kê thành phần/tài liệu ảnh hưởng → chốt với QC (+ PO/Lead)]
3. Docs-first                          [Cập nhật Module Spec / BDD / Tech Design cho khớp quyết định vừa chốt]
4. Prove-It Fix (debugging → tdd)      [Test tái hiện FAIL → sửa code tối giản → full test PASS]
5. Review & QC Verify                  [code-review kiểm khớp tài liệu → QC chạy lại xác nhận → đóng bug]
```

- Không sửa code logic khi chưa hoàn thành Bước 2 (chốt phương án) và Bước 3 (cập nhật tài liệu liên quan).

## Hotfix track (production incident)

```
bug-flow (classify) → debugging/tdd (repro & sửa lỗi) → code-review → (optional) qc-automation (focused) → shipping
```

- Commit/PR ghi `[hotfix]`
- Bắt buộc: test tái hiện + sửa lỗi + rollback plan trong shipping
- Nhánh `hotfix/*` từ `master`; merge xong → back-merge `master` → `test` (skill `git-workflow`)

## Gates, Signals & Definition of Done

| Gate / Signal | Owner | Kiểm chứng bởi | Script |
|---------------|-------|----------------|--------|
| Spec exists | Dev | SDD gate (BDD có trước khi mở file code ở standard) | `scripts/validate-sdd-gate.sh` |
| Spec clarity | PO/Dev | Không còn `[NEEDS CLARIFICATION]` | `scripts/validate-spec-clarity.sh` |
| Architecture & Design Review | SA/Dev | `spec-analyze` (0 CRITICAL: coupling, concurrency, failure modes, migration) | — (skill, read-only) |
| Stack rules | Dev | Rules stack + `test-patterns.mdc` tồn tại | `scripts/validate-stack.sh` |
| Dev verified | Dev | `dev_selftest: pass` trong `_context.md` | Test runner (manual/CI) |
| QC verified (optional) | Tester | `qc_status: pass` hoặc `na` trong `_context.md` (`REQUIRE_QC=1` để bắt buộc) | `qc-automation` output |
| Merge ready (DoD) | Lead/Dev | Không Critical/Major ở review + tất cả gate trên pass | `scripts/governance-check.sh` |

> Agent **nhắc** user chạy `bash scripts/governance-check.sh` trước merge; chỉ merge khi `dev_selftest` + `qc_status` (nếu áp dụng) và governance đều pass.

## On fail — Failure Recovery Map

- **Fail ở Product Brief/BDD/Tech Design:** Quay lại skill `brainstorming` / `bdd-specification` / `tech-docs` tương ứng để sửa đổi spec.
- **Fail ở Plan:** Quay lại `writing-plans` để cấu trúc lại dependencies và rủi ro.
- **Fail ở TDD/Implement (test fail/compile error):** Gọi skill `debugging` để định vị và sửa lỗi code.
- **Fail ở Code Review (logic):** Quay lại `tdd` sửa implementation. Fail do security → gọi `security-review` → `tdd`.
- **Fail ở QC Automation:** Bug code → `bug-flow` → `debugging` → `tdd`. Spec sai/thiếu → `bdd-specification` → `tdd`.
- **Fail ở Governance:** Script fail → xem bảng chi tiết bên dưới.

### Chi tiết theo từng điểm fail

| Fail tại | Root cause thường gặp | Quay về |
|----------|-----------------------|---------|
| spec-driven-development | Yêu cầu mơ hồ, chưa đủ context | product-discovery → brainstorming |
| bdd-specification | Requirement chưa rõ, scope chưa chốt | spec-driven-development |
| bdd-specification | Cần khám phá thêm domain | product-discovery |
| tech-docs | BDD scenario thiếu / ambiguous | bdd-specification |
| writing-plans | Spec chưa đủ chi tiết để breakdown | bdd-specification hoặc tech-docs |
| writing-plans | Rủi ro quá cao, cần thiết kế lại | brainstorming → tech-docs |
| validate-spec-clarity.sh | Spec còn marker `[NEEDS CLARIFICATION]` | clarify-spec |
| spec-analyze (CRITICAL) | Lỗi thiết kế (coupling, concurrency, failure modes, migration) / vi phạm principles / FR-SC thiếu task | tech-docs hoặc writing-plans (hoặc bdd-specification / clarify-spec) |
| executing-plans (BLOCKED) | Task quá lớn / plan sai | writing-plans |
| executing-plans (review tầng 1 fail) | Implement thiếu/thừa so với spec | tdd (fix loop ≤3 vòng) |
| validate-stack.sh | Rules stack chưa tạo / chưa đúng | copy `rules/_template/` → điền convention |
| validate-sdd-gate.sh | Code thay đổi nhưng chưa có spec/BDD | spec-driven-development → bdd-specification |
| tdd (test fail) | Logic sai, edge case thiếu | debugging → tdd |
| tdd (test fail) | Kiến trúc sai hướng | tech-docs → writing-plans → tdd |
| code-review (critical — logic) | Implementation sai spec | tdd |
| code-review (critical — security) | Lỗ hổng bảo mật | security-review → tdd |
| qc-automation (fail) | Code bug | bug-flow → debugging → tdd |
| qc-automation (fail) | Spec sai / thiếu scenario | bdd-specification → tdd |
| shipping (rollback trigger) | Production incident sau deploy | bug-flow → hotfix track |
