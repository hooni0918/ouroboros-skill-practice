---
description: 닫힌 PR을 보고 그 PR이 사실상 어떤 spec이었는가를 6차원으로 역추출한다. 회고·사후 문서화·팀 컨벤션 작성용.
argument-hint: <PR 번호 또는 PR URL>
---

# /pr-spec-extract — 닫힌 PR → 6차원 spec 역추출

PR을 만들 때 spec이 없었어도, **결과물(PR)에서 거꾸로 spec을 뽑아낸다.** 사후 회고·문서화·다음 사람 인계용.

## 입력 파싱

`$ARGUMENTS`에서:
- `https://github.com/<owner>/<repo>/pull/<num>` 형식 → owner/repo/num 추출
- 숫자만 (`#1107` 또는 `1107`) → 현재 cwd의 `git remote get-url origin`에서 owner/repo 자동 추출
- 빈 경우 → "PR 번호 또는 URL을 알려주세요. 예: /pr-spec-extract 1158" 한 줄 출력 후 종료

## 1. PR 메타 수집 (gh CLI)

Bash:
```
gh pr view <num> --repo <owner>/<repo> --json title,body,labels,files,changedFiles,additions,deletions,reviewers,author,mergedAt,baseRefName,headRefName,state
```

`gh` 미설치/미인증 → 사용자에게 안내 후 종료.

## 2. 6차원 매핑 (LLM이 자기 판단)

PR 데이터를 spec 차원에 매핑:

| 차원 | PR 어디서 뽑나 | 비고 |
|---|---|---|
| problem | title + body 첫 단락 | WHO/WHEN/WHAT/FREQUENCY 4요소 추출. PR이 어떤 문제를 풀었는지. |
| scope | files 목록 | 디렉토리/모듈별 분류. in_scope = 실제 변경 영역, non_goal = body의 "scope 밖" 언급 |
| measurable | body의 "AC / 검증" 섹션 또는 reviewer 코멘트 | **없으면 빈 리스트 그대로** — 이게 곧 "사후 문서화 누락" 신호 |
| dependency | files + baseRefName | 영향 받는 다른 모듈 자동 추출 |
| stakeholder | author + reviewers | owner=author, reviewers=PR reviewers |
| rollout | labels (release/*, canary/*, ab-test/*) 또는 mergedAt 이후 release 메모 | 라벨 없으면 GA로 가정 + 노트 |

추론할 수 없는 칸은 **빈 값 + reason 명시** — 부풀리지 않음.

## 3. spec.json 생성

저장 경로: `./specs/extracted/pr-<num>-<title-slug>.spec.json`

디렉토리 없으면 Bash로 `mkdir -p ./specs/extracted`. 슬러그는 title 첫 3~5단어를 kebab-case로.

스키마 (ouroboros-Practice `scripts/spec_schema.py` 와 호환):
```json
{
  "title": "...",
  "mode": "T2",
  "source_pr": "https://github.com/.../pull/<num>",
  "extracted_at": "<ISO 8601>",
  "problem": { "who": "...", "when": "...", "what": "...", "frequency": "..." },
  "in_scope": [...],
  "non_goal": [...],
  "acceptance_criteria": [ { "id": "AC1", "given": "...", "when": "...", "then": "..." } ],
  "dependencies": [ { "type": "module", "ref": "...", "owner": "..." } ],
  "stakeholders": { "owner": "...", "reviewers": [...], "qa": null },
  "rollout": { "type": "GA", "rollback_trigger": null, "rollback_procedure": [] }
}
```

## 4. 자가 채점 (선택)

ouroboros-Practice 디렉토리에서 호출 시:
```
python3 -m scripts.score_ambiguity ./specs/extracted/pr-<num>-*.spec.json --mode T2
```
디렉토리 밖이면 휴리스틱 자가 채점 (각 차원 0~1).

## 5. 출력

```
📜 PR #<num> "<title>" → 역추출 spec

[차원별 추출]
  problem      ✓ (clarity 0.8)
  scope        ✓ (clarity 0.7)
  measurable   ✗ (clarity 0.0 — body에 AC 섹션 없음, reviewer 코멘트도 명시 없음)
  dependency   △ (clarity 0.5 — owner 4명 중 2명 미상)
  stakeholder  ✓ (clarity 0.9)
  rollout      △ (clarity 0.4 — rollback trigger 미상, GA 가정)

[사후 문서화 누락]
  • measurable_outcome: AC 섹션 빠짐
  • rollout: rollback trigger 미명시

[저장]
  ./specs/extracted/pr-<num>-<slug>.spec.json
```

## 절대 규칙
- PR body에 없는 사실 추가 금지. 추론은 명시.
- AC가 없으면 비워둠. 만들어내지 않음.
- 외부 호출 (gh) 실패 시 즉시 사용자 안내 후 중단.
- 같은 PR 재추출 시 파일명 끝에 `-v2`, `-v3` … 접미.
