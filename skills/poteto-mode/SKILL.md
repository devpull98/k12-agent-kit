---
name: poteto-mode
description: Chạy trọn một việc tự động từ yêu cầu tới PR, không dừng hỏi giữa chừng, vẫn giữ test/gate của kit. Use when user gọi /poteto-mode, nói "cứ làm đi", "đừng hỏi", "tự làm hết", hoặc phiên đang ở autonomy auto và có việc cần thực thi.
keywords: [poteto, poteto-mode, autopilot, cứ làm đi, đừng hỏi, tự làm hết]
not_for: [câu hỏi hoặc đánh giá không cần sửa code, deploy production]
requires_rules:
  - _global/autonomy
  - _global/code-navigation
  - _global/git-safety
  - _global/agent-models
on_success: []
on_failure: [debugging]
---

# Purpose
Đưa một yêu cầu tới PR sẵn sàng review trong một lượt. Phỏng theo poteto-mode của [pstack](https://github.com/cursor/plugins/tree/main/pstack) (Lauren Tan, MIT); git, gate và model theo kit.

# Inputs
- Yêu cầu của user. Thiếu chi tiết thì tự tìm trong code/spec trước.

# Steps
1. Chuyển phiên sang `auto` (`_global/autonomy`). Mở đầu 1–2 câu: mục tiêu và thay đổi nhỏ nhất đạt được nó. Không chờ xác nhận.
2. Tạo/nối work item (`work-tracker`) và nhánh (`git-workflow`).
3. Chọn playbook, rồi **đi tiếp theo `on_success` tới hết, không kết thúc lượt giữa các skill**:

   | Việc | Chuỗi skill |
   |------|-------------|
   | Feature | `canonical-flow` standard, từ `brainstorming` |
   | Việc nhỏ | `canonical-flow` fast |
   | Bug | `debugging` → `tdd` → `code-review` |
   | Chậm | `performance-optimization` → `code-review` |
   | Refactor | `refactoring` → `code-review` |

4. Khi làm:
   - Phân vân giữa hai hướng → chạy thử cả hai, chọn theo kết quả.
   - Hai fix cùng giả định đều hỏng → viết giả định đó ra và kiểm nó trước khi thử fix thứ ba.
   - Trước review, tìm **điều kiện khiến thay đổi này an toàn** và chạy code chứng minh; không chứng minh được → ghi `chưa chứng minh`.
   - Có số đo → nêu nút thắt, số lần chạy, độ nhiễu.
5. Đã chạy `code-review` trên diff chưa? Chưa → chạy, kể cả việc nhỏ. Rồi `verification-before-completion` + `bash scripts/governance-check.sh`. Đỏ do thay đổi này → sửa rồi chạy lại. Đỏ sẵn trên nhánh gốc hoặc thuộc work item khác → không sửa lan, ghi vào báo cáo. Static checks chưa cấu hình → ghi rõ là chưa kiểm.
6. Commit, push nhánh làm việc, mở PR. Không có `gh` → push và đưa link tạo PR. **Không merge.**

# Suy nghĩ → thực tế
| Suy nghĩ | Thực tế |
|----------|---------|
| "Hỏi cho chắc" | Đảo ngược được thì làm và ghi lại; user sửa ở PR |
| "Skill ghi xin duyệt nên phải dừng" | `_global/autonomy` thay bước đó khi `auto` |
| "Auto nên bỏ test/spec cho nhanh" | Auto chỉ bỏ bước chờ người |
| "Auto nên merge luôn" | Merge và deploy luôn thuộc về người |

# Output
PR kèm báo cáo ngắn: đã đổi gì · bằng chứng · **quyết định tự chọn cần người xem lại** · việc chưa làm.
