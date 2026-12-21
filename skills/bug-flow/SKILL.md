---
name: bug-flow
description: Quy trình chuẩn 5 bước xử lý bug từ QC/staging: Triage & Root Cause → Impact Analysis & Chốt phương án (Alignment Gate) → Cập nhật tài liệu liên quan (Docs-first) → Prove-It Fix → Review & QC Verify. Use when QC/tester báo lỗi hoặc dev nhận bug report cần phân loại, chốt tác động và đồng bộ tài liệu trước khi sửa code.
keywords: [bug, bug report, lỗi, classify bug, fix bug, bug flow, phân loại lỗi, qc bug, impact analysis]
not_for: [debug lỗi kỹ thuật thuần trong lúc code — dùng debugging, trace nhiều layer — dùng root-cause-tracing]
on_success: [debugging, tdd]
on_failure: [root-cause-tracing]
requires_rules:
  - _global/work-items
  - _global/sdd-gate
---

# Purpose
Chấm dứt tình trạng "nhận bug → sửa code chay → lệch tài liệu". Mọi bug từ QC phải đi qua **phân loại root cause → đánh giá tác động & chốt phương án → cập nhật tài liệu trước → sửa code theo Prove-It → review & QC xác nhận**.

# Hard Gate
**TUYỆT ĐỐI KHÔNG sửa code logic trước khi hoàn thành Bước 2 (Alignment Gate) và Bước 3 (Docs-first)** — ngoại trừ lỗi Test bug (Case 5) hoặc Env/Data bug (Case 6) không đụng code ứng dụng.

# Inputs
- Mô tả bug từ QC: expected vs actual, steps to reproduce, evidence (log/screenshot)
- Tài liệu liên quan: Module Spec (`docs/specs/modules/<module>/`), BDD (`.feature`), System/Tech Design (`docs/specs/tech-design/`), code & test

# Steps (5 bước bắt buộc)

## Bước 1 — Triage & Root Cause
1. Đọc theo chuỗi: **Module Spec → BDD → Tech Design → Code → Test**.
2. Phân loại đúng tầng lỗi:

| Case | Loại lỗi | Chẩn đoán | Chủ trì |
|---|---|---|---|
| **1. Code bug** | Logic/code sai | Code ≠ BDD/Tech Design; tài liệu đúng | Dev |
| **2. Design bug** | Lỗi thiết kế hệ thống | Thiếu xử lý concurrency, failure mode, transaction, contract hoặc module boundary sai | SA/Dev + Lead |
| **3. Spec bug** | Spec sai/thiếu | Code đúng theo spec nhưng spec sai hoặc thiếu scenario/edge case | PO + Dev |
| **4. Ambiguous / Changed spec** | Spec mơ hồ hoặc đổi yêu cầu | Dev & QC hiểu khác nhau, hoặc yêu cầu đổi sau khi code xong | PO + Dev + QC |
| **5. Test bug** | Test sai | Assert/setup test sai; spec + design + code đều đúng | QC/Tester |
| **6. Env / Data bug** | Hạ tầng / dữ liệu | Spec + code + test đúng; lỗi config, seed data, infra | DevOps / Dev |

3. Ghi bug report có ID theo `templates/bug-report-template.md` (`rules/_global/work-items.mdc`):
   - Bug thuộc item **đang làm** (chưa merge/done) → thêm entry `## <ID>-B<n> — …` vào `docs/work/<ID>-<slug>/bugs.md`.
   - Bug trên item **đã done** / staging / production → tạo item mới: `bash scripts/work.sh new bug <module> "<tóm tắt>" --fixes <ID gốc> --priority <P0-P3>`.

## Bước 2 — Impact Analysis & Chốt phương án (Alignment Gate — BẮT BUỘC trước khi sửa code)
1. **Rà soát tác động chéo (Impact Analysis):** liệt kê toàn bộ thành phần và tài liệu liên quan bị ảnh hưởng:
   - **Tài liệu:** Module Spec, BDD (`.feature`), System/Tech Design (API/Event/DB/Concurrency).
   - **Thành phần kỹ thuật:** API contract, DB schema/migration, Event/Queue, Cache key/invalidation, **các module/service khác gọi chéo**.
   - Kể cả **Case 1 (Code bug)**: kiểm tra xem bug có lộ ra **edge case / ràng buộc mới** chưa từng được ghi trong BDD hoặc Tech Design không.
2. **Chốt phương án (Alignment Gate):** trình bày ngắn gọn (*Root cause + Hướng sửa + Danh sách tài liệu/thành phần bị ảnh hưởng*) để **chốt với QC** (và **PO/Lead** nếu thay đổi behavior, API/Event contract, DB schema, hoặc kiến trúc). Ghi kết quả chốt vào bug report.

## Bước 3 — Cập nhật Tài liệu trước (Docs-first)
- Cập nhật **Module Spec / BDD / Tech Design** (và hợp đồng của các module liên quan nếu có) cho khớp với phương án vừa chốt ở Bước 2 — bao gồm cả edge case mới phát hiện từ Case 1.
- Đánh dấu đã cập nhật từng file trong mục **Tài liệu đã cập nhật** của bug report.

## Bước 4 — Fix theo Prove-It (`debugging` → `tdd`)
- Chuyển sang `debugging` / `tdd`:
  1. Viết test tái hiện lỗi chạy **FAIL** trước khi sửa code (Prove-It Pattern).
  2. Sửa code tối giản đúng root cause (không tiện tay refactor lan man).
  3. Chạy test mới + full test suite xác nhận **PASS**; cập nhật `dev_selftest: pass`.

## Bước 5 — Review & QC Verify
1. **`code-review`**: ngoài kiểm chất lượng code, reviewer **bắt buộc kiểm tra đối chiếu**: *code sửa đã khớp 100% với tài liệu (BDD/Tech Design/Module Spec) vừa cập nhật ở Bước 3 chưa?*
2. **QC Verify**: bàn giao QC chạy lại kịch bản bug + regression liên quan (chạy lại `qc-automation` từ bước Run nếu có).
3. **Đóng bug**: chỉ chuyển `**Status:**` sang `verified` / `closed` sau khi QC xác nhận pass (Dev chỉ đặt `fixed`), rồi chạy `bash scripts/work.sh index`.

# Output
- Bug report đầy đủ: phân loại + Impact Analysis + xác nhận chốt (Alignment Gate) + danh sách tài liệu đã đồng bộ + bằng chứng Prove-It test & QC verify.
# Failure recovery

- Classification chưa đủ: quay `root-cause-tracing`; alignment/docs chưa xong: không sửa logic.
- Bug là env/data/test bug: ghi evidence và chuyển đúng owner, không ép sửa application code.

# Pressure scenarios

- **“QC cần fix ngay”:** dùng hotfix track nhưng vẫn ghi impact, repro và verification.
- **“Đổi luôn vài chỗ liên quan”:** tách scope thành work item khác nếu không cần cho root cause.
