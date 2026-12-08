# Context Engineering Standard for AI Coding Agents

## 1. Mục tiêu

Tài liệu này định nghĩa cách thiết kế và quản lý:

- AI Agent Rules
- AI Agent Skills
- Workflows
- Context Retrieval
- References

Mục tiêu chính:

> **Maximize relevant context per token, not maximum context.**

AI Agent không cần biết toàn bộ codebase ngay từ đầu. Agent cần biết **đúng thông tin, đúng thời điểm, đúng phạm vi** để thực hiện task.

---

# 2. Core Model

Context của AI Agent nên được tổ chức theo mô hình:

```text
Agent Context
=
Global Rules
+ Project Rules
+ Task Context
+ Relevant Skills
+ Retrieved Code/Data
```

Trong đó:

```text
Rules  = WHAT MUST BE TRUE
Skills = HOW TO DO A SPECIFIC TASK
Workflow = WHEN / IN WHAT ORDER TO DO IT
References = DETAILED KNOWLEDGE WHEN NEEDED
Retrieval = CURRENT CODE / DATA / EVIDENCE
```

Không nên biến tất cả thành Rules hoặc nhồi toàn bộ documentation vào Context.

---

# 3. Rules vs Skills vs Workflows

## 3.1 Rules

Rules định nghĩa các constraint, invariant và nguyên tắc mà Agent phải tuân thủ.

Ví dụ:

```md
- Controller only handles HTTP concerns.
- Business logic belongs to Service.
- Data access belongs to Repository.
- NEVER access Repository directly from Controller.
```

Rule nên trả lời:

> "Nếu Agent không biết điều này thì có thể tạo ra lỗi hoặc vi phạm kiến trúc nào?"

---

## 3.2 Skills

Skills định nghĩa cách Agent thực hiện một loại công việc cụ thể.

Ví dụ:

```text
implement-feature
debug
performance
architecture
testing
code-review
production-incident
```

Skill nên có:

```text
Trigger
Goal
Inputs
Workflow
Constraints
Validation
Output
```

Ví dụ:

```md
# Implement API

## Trigger

Use when implementing or modifying REST APIs.

## Goal

Implement a production-ready API following project architecture.

## Workflow

1. Find a similar existing API.
2. Inspect Controller.
3. Inspect Service.
4. Inspect Repository.
5. Reuse existing DTO/projection patterns.
6. Implement the minimal change.
7. Add/update tests.
8. Run relevant tests.
9. Review query count and performance.

## Constraints

- Do not introduce a new framework.
- Do not modify unrelated modules.
- Reuse existing exception handling.
- Reuse existing response format.

## Done When

- API implemented.
- Tests pass.
- Architecture rules are respected.
- No unnecessary DB query is introduced.
```

---

## 3.3 Workflows

Workflow định nghĩa thứ tự các bước ở cấp task.

Ví dụ:

```text
/brainstorm
    ↓
/save-spec
    ↓
/write-plan
    ↓
/execute-plan
    ↓
/test
    ↓
/review
    ↓
/ship
```

Workflow không nên chứa toàn bộ kiến thức kỹ thuật.

Workflow chỉ điều phối:

```text
WHEN → WHAT → NEXT
```

---

## 3.4 References

References chứa kiến thức chi tiết chỉ cần đọc khi cần.

Ví dụ:

```text
skills/
└── performance/
    ├── SKILL.md
    └── references/
        ├── jvm-memory.md
        ├── redis.md
        ├── kafka.md
        └── database.md
```

Agent chỉ đọc:

```text
performance/SKILL.md
```

Nếu task liên quan JVM:

```text
→ performance/references/jvm-memory.md
```

Không load tất cả references ngay từ đầu.

---

# 4. Nguyên tắc Context Engineering

## Rule 1 — Rules define constraints

Rules phải tập trung vào:

```text
MUST
MUST NOT
NEVER
ONLY
ALWAYS
WHEN
```

Ví dụ:

```md
- MUST use Repository for database access.
- MUST NOT put business logic in Controller.
- NEVER hardcode credentials.
```

---

## Rule 2 — Skills define procedures

Không biến Rule thành workflow.

Không nên:

```md
Rule:
1. Open Controller.
2. Open Service.
3. Open Repository.
4. Write code.
5. Run test.
```

Nên:

```md
Rule:
- Controller must not contain business logic.
```

Và:

```md
Skill:
1. Inspect Controller.
2. Inspect Service.
3. Inspect Repository.
4. Implement.
5. Test.
```

---

## Rule 3 — Keep global rules small

Global Rules được load thường xuyên nên phải cực kỳ ngắn.

Khuyến nghị:

```text
Global Rules:
~10–30 high-value rules
```

Không nên biến `global.md` thành architecture documentation.

---

## Rule 4 — Stable knowledge belongs in Rules

Nên đưa vào Rules:

- Architecture invariants
- Coding conventions
- Security constraints
- Business invariants
- Mandatory project conventions

Không nên đưa vào Rules:

- Current implementation details
- Current logs
- Current tickets
- File contents
- Temporary debugging information
- Secrets
- Environment-specific values

---

## Rule 5 — Search before assume

Một trong những Rules quan trọng nhất:

```md
- NEVER assume an implementation does not exist.
- Search the codebase before creating a new abstraction.
- Find similar implementations before designing a new one.
- Inspect callers before modifying public behavior.
- Inspect tests before changing existing behavior.
```

Agent phải:

```text
Search
  ↓
Understand
  ↓
Compare existing patterns
  ↓
Implement
```

Không nên:

```text
Guess
  ↓
Implement
```

---

# 5. Progressive Disclosure

Không load toàn bộ context ngay từ đầu.

## Bad

```text
Task
 ↓
Load all Rules
 ↓
Load all Skills
 ↓
Load all Documentation
 ↓
Load all Code
 ↓
Reason
```

## Good

```text
Task
 ↓
Classify Task
 ↓
Select relevant Skill
 ↓
Load applicable Rules
 ↓
Search Codebase
 ↓
Retrieve relevant code
 ↓
Load specific references if required
 ↓
Implement
 ↓
Validate
```

Mục tiêu:

> **Load the minimum context required to make the next correct decision.**

---

# 6. Context Budget

Context nên được ưu tiên theo giá trị:

```text
┌──────────────────────────────┐
│ System / Agent Instructions  │
├──────────────────────────────┤
│ Global Rules        5–10%    │
├──────────────────────────────┤
│ Project Rules       5–10%    │
├──────────────────────────────┤
│ Active Skill        5–15%    │
├──────────────────────────────┤
│ Task Context       10–20%    │
├──────────────────────────────┤
│ Retrieved Code     40–60%    │
└──────────────────────────────┘
```

Đây là guideline, không phải hard limit.

Nguyên tắc quan trọng hơn:

> Retrieved task-specific context thường phải chiếm phần lớn context.

Không nên để:

```text
Rules + Skills + Documentation
```

chiếm phần lớn Context Window trong khi Agent thiếu code thực tế.

---

# 7. Context Value

Có thể đánh giá một Rule theo:

```text
Rule Value
=
Impact × Frequency × Stability
------------------------------
Token Cost
```

Ví dụ:

```md
- Use Java 21+.
```

Có:

- Impact cao
- Frequency cao
- Stability cao
- Token cost thấp

→ High-value Rule.

Trong khi:

```md
GameService.java nằm tại:
src/main/java/...
```

có:

- Stability thấp
- Frequency thấp
- Token cost cao

→ Low-value Rule.

Thông tin loại này nên được lấy bằng Retrieval.

---

# 8. Không đưa Codebase vào Rules

Không nên:

```md
GameService.java currently contains...
```

Code có thể thay đổi.

Nên:

```md
- Game business logic belongs to Game Engine.
```

Sau đó Agent tự tìm implementation hiện tại.

Mô hình:

```text
Rules
  ↓
Stable Constraints

Codebase
  ↓
Dynamic Knowledge

Retrieval
  ↓
Bridge between Rules and Code
```

---

# 9. Không đưa Secrets / Runtime Data vào Rules

Không đưa:

```text
Redis password
Kafka password
Production host
API token
Database credentials
```

vào Rules.

Rule chỉ nên nói:

```md
- Never hardcode credentials.
- Use project configuration mechanisms.
- Do not expose secrets in logs.
```

Runtime/configuration phải được lấy từ hệ thống phù hợp.

---

# 10. Skill Trigger

Mỗi Skill phải nói rõ:

> Khi nào Agent cần dùng Skill này?

Ví dụ:

```md
## Trigger

Use this skill when:

- creating a new REST API
- modifying an existing API
- adding a new endpoint
- changing request/response behavior
```

Không nên:

```md
This skill contains useful information about APIs.
```

Trigger càng rõ thì Agent càng ít load nhầm Skill.

---

# 11. Skill không phải Technology Documentation

Không nên tổ chức Skill chỉ theo technology:

```text
skills/
├── java.md
├── spring.md
├── redis.md
├── kafka.md
├── mysql.md
└── mongodb.md
```

Nên tổ chức theo Job-to-be-Done:

```text
skills/
├── implement-feature/
├── debug/
├── performance/
├── architecture/
├── testing/
├── code-review/
├── kafka-consumer/
├── websocket/
└── production-incident/
```

Technology knowledge đặt trong:

```text
references/
```

và chỉ load khi cần.

---

# 12. Avoid Rule Duplication

Không được copy cùng một Rule vào nhiều nơi.

Bad:

```text
rules/architecture.md
    → Controller không gọi Repository

skills/implement-api/SKILL.md
    → Controller không gọi Repository

skills/review/SKILL.md
    → Controller không gọi Repository
```

Good:

```text
rules/architecture.md
    ↓
Single Source of Truth
```

Skill chỉ:

```md
Follow project architecture rules.
```

Lợi ích:

- Giảm token
- Tránh contradiction
- Dễ maintain
- Dễ thay đổi architecture

---

# 13. Rules nên tập trung vào Decision Boundaries

Rule có giá trị cao thường giúp Agent quyết định:

```text
Được làm gì?
Không được làm gì?
Khi nào phải làm?
Khi nào không được làm?
```

Ví dụ:

```md
## Database

- MUST use Repository for DB access.
- MUST NOT query the database directly from Controller.
- MUST NOT add DB calls inside loops unless explicitly required.
- MUST check existing indexes before adding expensive queries.
- MUST use projection/DTO when full entity data is unnecessary.
```

Các Rules này có tác động trực tiếp đến implementation decisions.

---

# 14. Khi nào cần giải thích Why?

Không phải Rule nào cũng cần explanation.

Không cần:

```md
- Use UTF-8.
```

Nhưng với constraint không obvious:

```md
- Do not use Redis Cluster Pub/Sub directly for cross-pod realtime events.
  Use the project Channel Bus instead.
```

Có thể thêm:

```md
Reason:
Redis Cluster Pub/Sub does not provide the cross-node behavior
required by this architecture.
```

Nguyên tắc:

> Explain only when the reason prevents the Agent from making a wrong decision.

---

# 15. Rule Hierarchy

Khuyến nghị hierarchy:

```text
Global
  ↓
Project
  ↓
Architecture
  ↓
Module
  ↓
Task
```

Ví dụ:

```text
.cursor/
└── rules/
    ├── 00-global.md
    ├── 01-project.md
    ├── 02-architecture.md
    ├── 03-java.md
    ├── 04-data.md
    ├── 05-observability.md
    ├── 06-security.md
    │
    └── modules/
        ├── realtime.md
        ├── game.md
        ├── kafka.md
        └── socket.md
```

Task-specific context không nên trở thành permanent global Rule.

---

# 16. Recommended Project Structure

Một cấu trúc phù hợp cho Java + Spring Boot + Redis + Kafka + Kubernetes:

```text
.cursor/
│
├── rules/
│   ├── 00-global.md
│   ├── 01-project.md
│   ├── 02-architecture.md
│   ├── 03-java.md
│   ├── 04-data.md
│   ├── 05-observability.md
│   ├── 06-security.md
│   │
│   └── modules/
│       ├── realtime.md
│       ├── game.md
│       ├── kafka.md
│       └── socket.md
│
├── skills/
│   │
│   ├── investigate/
│   │   └── SKILL.md
│   │
│   ├── implement-feature/
│   │   └── SKILL.md
│   │
│   ├── debug/
│   │   └── SKILL.md
│   │
│   ├── performance/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── jvm.md
│   │       ├── redis.md
│   │       ├── kafka.md
│   │       └── database.md
│   │
│   ├── architecture/
│   │   └── SKILL.md
│   │
│   ├── testing/
│   │   └── SKILL.md
│   │
│   ├── code-review/
│   │   └── SKILL.md
│   │
│   └── production-incident/
│       └── SKILL.md
│
└── workflows/
    ├── feature.md
    ├── bugfix.md
    ├── performance.md
    └── incident.md
```

---

# 17. Standard Skill Template

Các Skill trong project nên thống nhất format:

```md
# <Skill Name>

## Trigger

When should this skill be activated?

## Goal

What outcome should the Agent produce?

## Inputs

What information does the Agent need?

## Workflow

1. ...
2. ...
3. ...

## Constraints

- MUST ...
- MUST NOT ...
- NEVER ...

## Validation

How should the Agent verify the result?

## Output

What should the Agent return or produce?

## References

Optional documents to load when required.
```

---

# 18. Standard Rule Template

Rules nên ngắn:

```md
# <Rule Category>

## MUST

- ...

## MUST NOT

- ...

## NEVER

- ...

## WHEN

- ...
```

Không biến Rule thành documentation dài.

---

# 19. Agent Investigation Pattern

Mọi task code nên ưu tiên flow:

```text
Understand Task
      ↓
Classify Task
      ↓
Select Skill
      ↓
Load Rules
      ↓
Search Existing Code
      ↓
Inspect Similar Implementation
      ↓
Inspect Callers
      ↓
Inspect Tests
      ↓
Build Context
      ↓
Plan
      ↓
Implement Minimal Change
      ↓
Test
      ↓
Review
```

Điều quan trọng:

> Agent phải hiểu hệ thống hiện tại trước khi tạo abstraction mới.

---

# 20. Minimal Change Principle

Agent nên ưu tiên:

```text
Existing Pattern
      ↓
Minimal Change
      ↓
Reuse
      ↓
Validate
```

Không nên mặc định:

```text
New Architecture
New Abstraction
New Framework
New Pattern
```

Rule:

```md
- Prefer existing project patterns.
- Reuse existing abstractions when appropriate.
- Do not introduce a new framework without explicit justification.
- Do not refactor unrelated code during feature implementation.
```

---

# 21. Evidence-Based Debugging

Debug Skill phải phân biệt:

```text
Symptom
Evidence
Hypothesis
Validation
Root Cause
Fix
Verification
```

Không nên:

```text
Error X
↓
Probably Redis
↓
Change Redis configuration
```

Nên:

```text
Symptom
↓
Collect evidence
↓
Trace execution path
↓
Form hypothesis
↓
Validate hypothesis
↓
Confirm root cause
↓
Apply minimal fix
↓
Verify
```

Rule:

```md
- Do not claim root cause without evidence.
- Separate symptoms from root cause.
- Validate hypotheses before changing production-sensitive code.
```

---

# 22. Performance Investigation

Performance Skill nên follow:

```text
Measure
  ↓
Identify bottleneck
  ↓
Form hypothesis
  ↓
Benchmark / profile
  ↓
Optimize
  ↓
Measure again
```

Không nên:

```text
CPU high
↓
Increase CPU
```

Hoặc:

```text
Memory high
↓
Increase container memory
```

Trước tiên phải xác định:

```text
Heap
Native Memory
Direct Memory
Threads
GC
Off-heap
Network
Connection Pool
DB
Redis
Kafka
```

---

# 23. Review Skill

Code Review nên kiểm tra:

```text
Correctness
Architecture
Security
Performance
Database
Concurrency
Error Handling
Observability
Tests
Backward Compatibility
```

Nhưng chỉ load các references phù hợp với task.

Ví dụ:

```text
Kafka change
    ↓
Load Kafka review checklist

Database change
    ↓
Load DB review checklist
```

Không load toàn bộ review documentation.

---

# 24. Context Retrieval Strategy

Khi task bắt đầu:

### Step 1 — Identify scope

```text
Which module?
Which service?
Which API?
Which event?
Which database?
```

### Step 2 — Search similar implementation

```text
Existing endpoint
Existing Service
Existing Repository
Existing test
Existing event
```

### Step 3 — Retrieve callers

Đặc biệt khi thay đổi:

- Public API
- Event
- DTO
- Interface
- Database schema
- Shared component

### Step 4 — Retrieve tests

Tests thường là business documentation có giá trị cao.

### Step 5 — Load references only when required

---

# 25. Context Anti-Patterns

## Anti-pattern 1 — Giant Rule File

```text
rules.md = 5,000–20,000 lines
```

Problem:

- Context waste
- Difficult maintenance
- Contradictions
- Low signal-to-noise ratio

---

## Anti-pattern 2 — Giant Skill

```text
SKILL.md = 5,000+ lines
```

Skill nên là entry point nhỏ.

Chi tiết đưa vào:

```text
references/
```

---

## Anti-pattern 3 — Documentation Dump

```text
Load:
Java docs
Spring docs
Kafka docs
Redis docs
Kubernetes docs
Entire codebase
```

Problem:

> More context does not automatically mean better reasoning.

---

## Anti-pattern 4 — Duplicate Rules

Cùng một constraint xuất hiện ở nhiều files.

Problem:

```text
Token waste
+
Maintenance cost
+
Potential contradictions
```

---

## Anti-pattern 5 — Static Code Map

Không nên duy trì file:

```text
all-classes.md
all-services.md
all-file-paths.md
```

nếu Agent có khả năng search codebase.

Codebase thay đổi nhanh hơn documentation.

---

## Anti-pattern 6 — Mixing Current State with Stable Rules

Ví dụ:

```md
Redis currently has 6 nodes.
Kafka currently has 12 partitions.
GameService currently has 8 replicas.
```

Đây không phải Rules.

Đây là runtime/system state.

---

# 26. Rule Quality Checklist

Trước khi thêm Rule:

```text
[ ] Rule có stable không?
[ ] Rule có ảnh hưởng nhiều task không?
[ ] Rule có ngăn Agent tạo lỗi không?
[ ] Rule có thể viết ngắn hơn không?
[ ] Rule có bị duplicate không?
[ ] Rule có thể lấy bằng retrieval không?
[ ] Rule có thực sự cần global scope không?
```

Nếu không đạt → không nên đưa vào Global Rules.

---

# 27. Skill Quality Checklist

Trước khi thêm Skill:

```text
[ ] Skill có trigger rõ ràng?
[ ] Skill có một mục đích cụ thể?
[ ] Workflow có thể thực thi?
[ ] Có validation?
[ ] Có output rõ ràng?
[ ] Có tránh duplicate Rules?
[ ] Có progressive disclosure?
[ ] Có references riêng khi cần?
[ ] Skill có đủ ngắn để load thường xuyên?
```

---

# 28. Context Optimization Checklist

Trước khi merge Rules/Skills:

```text
[ ] Remove duplicated information
[ ] Remove unnecessary explanations
[ ] Remove unstable information
[ ] Move detailed documentation to references
[ ] Move dynamic information to retrieval
[ ] Keep global rules minimal
[ ] Add explicit triggers to skills
[ ] Add validation to skills
[ ] Prefer search over static code maps
[ ] Prefer task-specific context over generic context
```

---

# 29. Recommended Agent Architecture

```text
                         USER TASK
                            │
                            ▼
                    ┌───────────────┐
                    │ Task Classifier│
                    └───────┬───────┘
                            │
             ┌──────────────┼──────────────┐
             ▼              ▼              ▼
         Feature          Bug         Performance
             │              │              │
             └──────────────┼──────────────┘
                            ▼
                    Select Skill
                            │
                            ▼
                    Load Relevant Rules
                            │
                            ▼
                    Search Codebase
                            │
                            ▼
                  Retrieve Relevant Context
                            │
                            ▼
                   Load References if Needed
                            │
                            ▼
                         PLAN
                            │
                            ▼
                      IMPLEMENT
                            │
                            ▼
                         TEST
                            │
                            ▼
                        REVIEW
                            │
                            ▼
                          SHIP
```

---

# 30. Golden Rules

Nếu team chỉ nhớ 10 nguyên tắc, sử dụng:

```text
1. Rules define constraints; Skills define procedures.

2. Keep global Rules small, stable and high-value.

3. Load context progressively, not upfront.

4. Search before assuming.

5. Prefer retrieval over static documentation.

6. Do not duplicate the same rule across Rules and Skills.

7. Keep technology knowledge in references, not global Rules.

8. Skills must have clear triggers and validation criteria.

9. Retrieved task-specific context should dominate the context budget.

10. Optimize for relevant context per token, not maximum context.
```

---

# 31. Final Principle

Context Engineering cho AI Agent không phải là:

```text
"Cho Agent càng nhiều thông tin càng tốt."
```

Mà là:

```text
Give the Agent
the right information
at the right time
with the minimum necessary token cost.
```

Hay ngắn gọn:

> **Right Context × Right Time × Right Scope**

Một Agent tốt không phải Agent biết mọi thứ.

Một Agent tốt là Agent biết:

```text
What it needs to know
When it needs to know it
Where to find it
What it must not assume
How to validate its decision
```

Đó là nền tảng để xây dựng AI Coding Agent có khả năng scale cùng một codebase lớn và nhiều team.
