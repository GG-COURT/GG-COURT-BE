# CodeRabbit 설정 Implementation Plan

> **For agentic workers:** 이 저장소는 `CLAUDE.md`의 implementer → verifier 흐름으로 실행한다. 테스트할 코드가 없어 tester는 생략한다.

**Goal:** 승인된 설계대로 한국어 CodeRabbit 리뷰 설정을 추가한다.

**Architecture:** 루트의 v2 설정 파일 하나에 전역 옵션과 경로별 지침을 둔다. 세부 컨벤션은 `CLAUDE.md`와 `gg-implement` 스킬을 참조한다.

**Tech Stack:** CodeRabbit v2 YAML, JSON Schema

**Spec:** `docs/superpowers/specs/2026-12-01-coderabbit-config-design.md`

## Global Constraints
- 최상위 `version` 키를 넣지 않는다(v2).
- `tone_instructions`는 250자 이하.
- 테스트를 실행하지 않는다. push와 PR은 사용자 확인 후.

## Review Focus
- 새 락·캐시가 없는 PR: 트레이드오프 코멘트를 억지로 만들지 않는다.
- 테스트가 없는 PR: 테스트 추가를 요구하지 않는다.
- 테스트에 실제 비밀정보가 있는 PR: 노출은 짚는다.
- 문서만 바꾼 PR: 문장 다듬기를 제안하지 않는다.
- 참고 문서: `path_filters` 때문에 클론에서 빠지지 않는다.

자연어 지침의 동작은 로컬에서 실행할 수 없으므로 verifier가 문구를 대조하고, 효과는 실제 PR에서 확인한다.

### Task 1: `.coderabbit.yaml`

**Files:**
- Create: `.coderabbit.yaml`
- Modify: `docs/PROGRESS.md`

- [x] **Step 1: implementer가 설정을 작성한다.** 첫 줄에 v2 schema 주석을 넣는다.
  - 최상위: `language: ko-KR`, 한국어로 간결하게 쓰라는 `tone_instructions`
  - `reviews`: `profile: chill`, `high_level_summary: true`, `assess_linked_issues: true`
  - `reviews`의 다음 키는 `false`: `poem`, `in_progress_fortune`, `sequence_diagrams`, `estimate_code_review_effort`, `related_issues`, `related_prs`, `suggested_labels`, `suggested_reviewers`
  - `reviews.auto_review`: `enabled: true`, `drafts: false`, `auto_incremental_review: true`, `auto_pause_after_reviewed_commits: 2`
  - `reviews.finishing_touches.unit_tests.enabled: false`
  - `reviews.path_filters`: `!gradlew`, `!gradlew.bat`, `!gradle/wrapper/**`, `!build/**`, `!.gradle/**`만
  - `reviews.path_instructions`: `**/*`(공통 노이즈 제한, 더 좁은 경로 지침 우선), `src/main/java/**`(우선순위와 트레이드오프 형식), `src/main/resources/db/migration/**`, `src/test/**`, `**/*.md`, `docs/**`, `.claude/**`
  - `knowledge_base.code_guidelines`: `enabled: true`, `filePatterns: [".claude/skills/gg-implement/SKILL.md"]`
- [x] **Step 2: 공식 v2 스키마로 검증한다.** 스키마 오류 0건, 스키마에 없는 키 0건, `tone_instructions` 250자 이하여야 한다.
- [x] **Step 3: verifier가 설계와 대조한다.** PASS여야 한다.
- [x] **Step 4: `docs/PROGRESS.md`를 갱신하고 `gg-commit` 형식으로 로컬 커밋한다.**
