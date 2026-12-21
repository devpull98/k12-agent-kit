---
name: next-step
description: Xác định bước tiếp theo trong flow dựa trên skill vừa xong, track hiện tại và state block của work item. Use when user hỏi "giờ làm gì?", "bước tiếp theo là gì?", hoặc agent không chắc chắn nên chuyển sang skill nào.
keywords: [next step, tiếp theo, giờ làm gì, what next, bước tiếp, đang ở đâu, where am i, which phase]
not_for: [thực thi task cụ thể — skill này chỉ navigate, không làm việc]
requires_rules:
  - _global/governance
on_success: []
on_failure: []
---

# Purpose
Trả lời chính xác "bước tiếp theo là gì" mà không cần agent tự đọc toàn bộ workflow file — dựa trên skill vừa hoàn thành, track đang dùng, và state trong `_context.md`.

# Inputs
- Skill vừa hoàn thành (hoặc output/artifact vừa tạo)
- Track hiện tại: `standard` | `fast` | `hotfix`
- State (phase/dev_selftest/qc_status) trong `docs/work/<ID>-<slug>/_context.md`

# Lookup table — on_success routing

| Skill vừa xong | Track | Next skill |
|----------------|-------|-----------|
| product-discovery | any | brainstorming |
| po-delivery-flow | standard | bdd-specification hoặc tech-docs nếu artifact trước đã tồn tại |
| brainstorming | standard | spec-driven-development |
| brainstorming | fast | writing-plans |
| spec-driven-development | standard (còn `[NEEDS CLARIFICATION]`) | clarify-spec |
| spec-driven-development | standard | bdd-specification |
| spec-driven-development | fast | writing-plans |
| clarify-spec | standard | bdd-specification |
| bdd-specification | standard (dev) | tech-docs |
| bdd-specification | standard (tester) | qc-automation |
| tech-docs | standard | writing-plans |
| design-freeze | standard | qc-automation |
| writing-plans | standard | spec-analyze |
| writing-plans | fast | executing-plans (inline) |
| spec-analyze (0 CRITICAL) | standard | executing-plans |
| spec-analyze (có CRITICAL) | standard | tech-docs / writing-plans / bdd-specification / clarify-spec |
| executing-plans (mỗi task) | any | tdd → review 2 tầng → progress-logging |
| executing-plans (xong hết) | standard | code-review |
| executing-plans (xong hết) | fast | shipping |
| tdd (1 task done, không qua executing-plans) | any | progress-logging → tdd (task tiếp) |
| writing-skills | any | code-review |
| code-review (APPROVE) | standard | shipping (hoặc qc-automation nếu có làn QC riêng) |
| code-review (APPROVE) | fast | shipping |
| qc-automation (pass) | any | shipping |
| security-review | any | code-review |
| performance-optimization | any | code-review |
| refactoring | any | code-review |
| debugging | any | tdd |
| root-cause-tracing | any | tdd |
| bug-flow | hotfix | debugging → tdd |
| bug-flow | standard / bug (QC) | Impact Analysis & chốt → update docs (Docs-first) → debugging → tdd → code-review → QC verify |
| progress-logging | any | tdd (task tiếp theo trong plan) |
| uniclass-mode | any | — (PR chờ người review) |
| shipping | any | — (done) |
| sprint-retro | any | — (done) |

# Lookup table — on_failure routing

| Skill vừa fail | Nguyên nhân | Quay về |
|----------------|-------------|---------|
| bdd-specification | Requirement chưa rõ | spec-driven-development |
| bdd-specification | Domain chưa hiểu | product-discovery |
| tech-docs | BDD thiếu scenario | bdd-specification |
| tdd | Test fail - logic sai | debugging |
| tdd | Test fail - kiến trúc sai | refactoring → tdd |
| code-review | Critical issue | tdd |
| qc-automation | Code bug | bug-flow → tdd |
| qc-automation | Spec sai/thiếu | bug-flow → bdd-specification |
| shipping | Production rollback | bug-flow → hotfix track |

# Steps

1. **Xác định skill vừa xong** — hỏi nếu chưa rõ: "Bạn vừa hoàn thành skill nào?"
2. **Xác định track + vị trí** — đọc frontmatter `_context.md` của item (`track`, `phase`, `status`, `next_skill`); item theo branch hiện tại `<type>/<ID>-…`. Chưa có item → gọi `work-tracker` tạo trước.
3. **Tra lookup table** theo `on_success` hoặc `on_failure`.
4. **Kiểm tra precondition** của next skill:
   - Nếu next = `bdd-specification` → spec còn `[NEEDS CLARIFICATION]` không? (`bash scripts/validate-spec-clarity.sh`)
   - Nếu next = `executing-plans`/`tdd` → BDD spec và writing-plans đã tồn tại chưa? spec-analyze đã 0 CRITICAL chưa (standard)?
   - Mọi bước "đã xong" → có bằng chứng theo `verification-before-completion` chưa?
   - Nếu next = `shipping` → governance-check pass chưa?
   - Nếu next = `qc-automation` → `design_freeze: true` và `freeze_artifact` trỏ file tồn tại?
   - Nếu next = `shipping` → `dev_selftest: pass` và `qc_status` là `pass` hoặc `na` (`REQUIRE_QC=1` để bắt buộc `pass`)?
5. **Đề xuất cụ thể** — không chỉ nói tên skill, mà nói rõ:
   - Skill nào cần chạy
   - Artifact cần đọc trước
   - Lệnh verification nếu có

# Output

```
## Next Step

**Bạn vừa xong:** <skill>
**Track:** <standard|fast|hotfix>
**Bước tiếp theo:** <skill-name>

### Việc cần làm
- Đọc: <file cần đọc trước>
- Chạy: <lệnh hoặc skill>
- Verify: <điều kiện để coi là xong>

### Preconditions còn thiếu (nếu có)
- [ ] <điều kiện chưa đạt>
```

# Parallel fan-out / join patterns

Dùng khi plan có `parallel_safe: true` hoặc user muốn chạy song song:

| Pattern | Khi dùng | Cách thực hiện |
|---------|----------|---------------|
| **Fan-out** | Nhiều task độc lập sau 1 skill | List tasks: "Bạn có thể chạy song song: [A, B, C] — không phụ thuộc nhau" |
| **Fan-in (join)** | Tất cả nhánh phải xong trước bước tiếp | "Chỉ chuyển sang [next-skill] khi cả [A] và [B] đều pass" |
| **Sequential gate** | Nhánh phụ thuộc nhánh kia | "Chạy A trước, đợi pass → mới chạy B" |

**Ví dụ fan-out sau `writing-plans`:**
```
Các tasks sau có thể chạy song song (parallel_safe: true):
- Task 1: implement LoginService  → tdd
- Task 2: implement UserRepository → tdd
Join point: cả 2 pass → code-review
```

**Ví dụ fan-in trước `shipping`:**
```
Chỉ ship khi tất cả đều pass:
- [ ] code-review: APPROVE (`dev_selftest = pass`)
- [ ] qc-automation: `qc_status = pass` hoặc `na` (tùy team)
```

# Ghi chú
- Skill này chỉ navigate — không thực thi bất kỳ task nào.
- Nếu user chưa rõ track → hỏi trước khi lookup.
- Nếu `_context.md` có `phase` → ưu tiên dùng để xác định vị trí chính xác hơn.
# Failure recovery

- State thiếu hoặc mâu thuẫn: không đoán; gọi `work-tracker`/yêu cầu mở `_context.md` đúng work item.
- Next skill không tồn tại: dừng routing và sửa dangling reference qua `writing-skills`.

# Pressure scenarios

- **“Nói đại bước tiếp theo”:** đọc state + precondition trước khi đề xuất.
- **“Bỏ qua gate vì task nhỏ”:** chọn fast/hotfix nếu hợp lệ, vẫn nêu gate còn bắt buộc.
