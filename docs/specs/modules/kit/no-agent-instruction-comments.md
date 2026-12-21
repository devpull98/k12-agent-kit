# No-agent-instruction-comments policy — KIT-004

## Goal

Ngăn agent dùng comment trong source như chỉ dẫn ngầm ảnh hưởng agent khác, nhưng vẫn giữ comment có giá trị kỹ thuật.

## Rules

- Comment source hợp lệ được phép khi giải thích business rule, constraint, compatibility, security, performance hoặc workaround.
- Markdown/spec/rule/changelog/work item vẫn được phép comment theo format tài liệu.
- Compiler directives hợp lệ như `#include`, `#define`, shebang không bị chặn.
- Cấm prompt/instruction cho agent, TODO/FIXME/HACK, generated marker và commented-out code.

## Enforcement

- `scripts/validate-no-agent-instruction-comments.sh` kiểm tra staged diff.
- `scripts/hooks/pre-commit` gọi validator và block commit nếu phát hiện comment mang tính prompt/AI-slop.
- Existing comments không bị rewrite tự động; khi chạm dòng đó phải loại bỏ hoặc chuyển giải thích ra artifact phù hợp.

## Acceptance criteria

- [ ] Agent instruction và global rule cùng cấm source-instruction comments.
- [ ] Pre-commit block comment có dấu hiệu prompt/AI-slop trong source.
- [ ] Comment giải thích constraint hợp lệ không bị block.
- [ ] Bypass chỉ là governance skip có chủ ý, không phải mặc định.
