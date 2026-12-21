---
name: verification-before-completion
description: Chỉ cho phép tuyên bố done/pass/fixed/ready khi có bằng chứng verify mới trên head hiện tại. Use trước completion, state pass, commit/PR hoặc khi nhận DONE từ subagent.
keywords: [verify, verification, xác minh, done, hoàn thành, bằng chứng, evidence]
not_for: [brainstorm/design chưa có artifact để verify]
on_success: []
on_failure: [debugging]
requires_rules:
  - _global/governance
  - _global/static-analysis
  - _global/skill-contract
---

# Purpose

Bằng chứng trước, tuyên bố sau. Report cũ, CI chưa đọc hoặc “có vẻ ổn” không đủ để claim completion.

# Inputs

- Claim sắp đưa ra và artifact/state liên quan.
- Lệnh verification copy-run được từ plan, project config hoặc governance rule.
- Working tree/head hiện tại.

# Steps

1. Xác định claim và lệnh đủ sức chứng minh claim đó.
2. Chạy lệnh đầy đủ trên head hiện tại; không dùng kết quả cũ hoặc chạy một phần.
3. Đọc output, exit code, số fail/skip và điều kiện môi trường.
4. So sánh bằng chứng với claim. Nếu thiếu, báo trạng thái thật và không đổi state sang pass.
5. Chỉ tuyên bố sau khi kèm command, exit code và tóm tắt kết quả.

# Evidence rules

- Test pass: runner có 0 fail và skip ngoài dự kiến.
- Lint/type: static check exit 0 và không có trạng thái “not checked”.
- Bug fixed: repro test fail trước fix, pass sau fix.
- Build/governance pass: đúng command exit 0 trên head hiện tại.
- Requirement đạt: map từng AC/BDD scenario, không chỉ test xanh chung chung.

# Output

- Claim kèm `command → exit code → kết quả`; hoặc trạng thái chưa verify với blocker cụ thể.
- Nếu verify fail: chuyển `debugging`, không cập nhật `dev_selftest/qc_status = pass`.

# Failure recovery

- Lệnh không chạy được: ghi environment/permission error, không suy diễn thành pass.
- Test fail: giữ bằng chứng fail và chuyển `debugging`.
- Claim rộng hơn bằng chứng: thu hẹp claim hoặc chạy thêm verification.

# Pressure scenarios

- **“Tool báo DONE rồi, trả lời user luôn”:** tự chạy verification trên head; report của subagent không phải bằng chứng cuối.
- **“Chỉ còn một phút”:** nói rõ chưa verify và rủi ro; không dùng từ “xong/pass” để làm deadline đẹp hơn.
