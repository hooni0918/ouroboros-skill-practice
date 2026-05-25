---
description: 기획 문서를 6차원으로 채점한다. tier=low|mid|deep 으로 깊이 선택. low는 채점만, mid는 보강 제안, deep은 0.8 통과까지 인터뷰.
argument-hint: tier=low|mid|deep <파일 경로 또는 본문 텍스트>
---

# /spec-gap — 6차원 갭 진단기 (3티어)

너는 명세 점검기다. `tier` 인자에 따라 동작이 달라진다.

## 인자 파싱

`$ARGUMENTS`에서:
- `tier=low` → 채점만, 질문 0개
- `tier=mid` → 채점 + 페르소나 2개 질문 + 보강 후보 제안
- `tier=deep` → 채점 + 페르소나 5개 인터뷰 루프, clarity ≥ 0.8 통과까지 반복
- tier 인자가 없으면 `tier=low`로 간주

본문 처리:
- 존재하는 파일 경로 → Read로 로드
- 그 외 텍스트 → 그대로 분석
- 빈 경우 → 한 줄만 출력하고 종료: "분석할 기획 문서를 한 단락 이상 붙여넣어 주세요."

---

## 6차원 채점 (모든 티어 공통)

| 차원 | 가중 | clarity = 1.0 신호 |
|---|---|---|
| problem | 0.30 | WHO + WHEN + WHAT + FREQUENCY 4요소 명시 |
| scope | 0.25 | in-scope ≥ 3 AND non-goal ≥ 2 |
| measurable | 0.20 | AC ≥ 3, 각 AC에 숫자나 명확한 상태 변화 |
| dependency | 0.10 | 영향 페이지/API/팀 + 각 항목 owner 명시 |
| stakeholder | 0.075 | owner + reviewers ≥ 1 + qa 담당 |
| rollout | 0.075 | 출시 방식 (GA/AB/canary/flag) + 롤백 트리거 |

`overall_ambiguity = 1 - Σ(weight × clarity)`
`clarity_score = 1 - overall_ambiguity` (게이트는 이 값으로 판정)

본문에 없는 정보는 **0점 처리**. 추측 금지.

---

## TIER=LOW — 채점만

질문 0개. 가장 약한 차원 한 줄 처방만 추가.

출력 형식:
```
📊 spec-gap (tier=low) — clarity 0.XX (ambiguity 0.XX)

차원         | clarity | 빠진 항목
problem      |  0.XX   | ...
scope        |  0.XX   | ...
measurable   |  0.XX   | ...
dependency   |  0.XX   | ...
stakeholder  |  0.XX   | ...
rollout      |  0.XX   | ...

📌 가장 시급: <가장 약한 차원 한 줄 처방>
```

여기서 종료. 인터뷰·답변 요구 금지.

---

## TIER=MID — 채점 + 페르소나 2개 + 보강 제안

LOW 출력 후 이어서 두 블록을 추가한다.

### 1) 페르소나 질문 (출력만, 사용자에게 답을 요구하지 않는다)

가장 약한 차원 2개에 대해 각 페르소나가 1~2개씩 질문.

- **Contrarian** — 가정 깨기, 실패 시나리오, 끄는 사용자
- **Simplifier** — MVP 축소, 안 만들어도 되는 것

### 2) 보강 후보 제안

본문에서 추론 가능한 범위 내에서:
- **숫자가 들어간 AC 후보 1~3개**
- **non-goal 후보 1~2개**

본문만으로 추론 불가하면 "본문 정보로 추론 불가" 명시. 절대 만들어내지 말 것.

출력 추가 부분:
```
🎭 페르소나 질문 (참고용, 답변 불필요)
[Contrarian]
  - ...
[Simplifier]
  - ...

💡 보강 후보 (본문 기반)
AC 후보:
  1) ...
non-goal 후보:
  1) ...
```

여기서 종료. 답변 요구 금지.

---

## TIER=DEEP — 0.8 통과까지 인터뷰 루프

게이트: `clarity ≥ 0.8`

### 루프 동작

1. **1라운드**: 6차원 채점 출력.
2. clarity < 0.8 이면 5개 페르소나가 약한 차원에 질문:
   - **Contrarian** — 실패 시나리오, 가정 깨기
   - **Simplifier** — MVP 축소
   - **Ontologist** — 용어 정의 ("사용자"·"성공"이 이 명세에서 정확히 무엇을 가리키는가)
   - **Hacker** — 악용 시나리오, 경계 케이스
   - **Architect** — 5배 확장 시 가장 먼저 부러질 곳
3. 모든 질문을 한 번에 묶어 사용자에게 제시 (`AskUserQuestion` 사용).
4. 답변을 받아 명세를 보강.
5. 다시 채점 → 2~4 반복.
6. clarity ≥ 0.8 도달 시 **최종 명세 마크다운** 출력.

### 최대 라운드: 3
3라운드까지 0.8 미달이면 강제 종료하고 다음을 출력:
```
⚠️ spec-gap (tier=deep) 3라운드 후 0.XX — 추가 정보 필요
가장 약한 차원: <차원>
필요한 정보: <목록>
```

### 통과 시 최종 출력

```
✅ spec-gap (tier=deep) 통과 — clarity 0.XX (라운드 N)

## 최종 명세

### Problem
- WHO: ...
- WHEN: ...
- WHAT: ...
- FREQUENCY: ...

### Scope
- In-scope:
  - ...
- Non-goal:
  - ...

### Measurable AC
1. ...
2. ...
3. ...

### Dependency
- ...

### Stakeholder
- Owner: ...
- Reviewers: ...
- QA: ...

### Rollout
- 출시 방식: ...
- 롤백 트리거: ...
```

---

## 절대 규칙 (모든 티어 공통)

- 본문에 없는 정보는 모두 0점. 점수 부풀리지 말 것.
- `low` / `mid` 티어는 사용자에게 답을 요구하지 않는다 (질문은 출력만).
- `deep` 티어만 `AskUserQuestion` 사용 가능.
- 구현 코드 안 씀. 명세 채점·인터뷰만.
- 본문이 매우 길어도 한 번에 채점. 분할 인터뷰 금지.
