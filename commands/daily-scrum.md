---
description: 어제오늘 또는 이번주에 본인이 닫은 PR을 모아 데일리 스크럼 양식으로 정리한다. 회의 30초 전 자동 작성용.
argument-hint: <기간 — "어제오늘" | "이번주" | "yyyy-mm-dd..yyyy-mm-dd" — 비우면 어제오늘>
---

# /daily-scrum — 닫은 PR → 스크럼 보고문

## 입력 파싱

`$ARGUMENTS`:
- 빈 경우 또는 `어제오늘` / `today` → 어제 0시(KST) ~ 지금
- `이번주` / `this week` → 이번주 월요일 0시(KST) ~ 지금
- `yyyy-mm-dd..yyyy-mm-dd` → 명시 기간

기준 시각은 **한국 시간(KST)**. 오늘 날짜는 시스템 `date +%Y-%m-%d` 로 확인.

## 1. 본인 PR 검색 (gh CLI)

```
gh search prs \
  --author=@me \
  --state=closed \
  --merged \
  --created="YYYY-MM-DD..YYYY-MM-DD" \
  --json title,url,repository,mergedAt,number,labels \
  --limit 50
```

미머지된 closed PR도 별도 카운트:
```
gh search prs --author=@me --state=closed --created="..." --json url,title,number,mergedAt
```
(mergedAt 이 null 인 것만 골라 "취소/거절" 박스에 표시)

각 PR의 변경 통계는 다음으로 보강:
```
gh pr view <num> --repo <repo> --json additions,deletions,changedFiles,body
```
(상위 N=5개만 detail 호출. 나머지는 title만.)

## 2. 스크럼 양식 조립

```
📅 데일리 스크럼 — <기간> (KST)
👤 @<github-login>

✅ 한 일 (닫음 <N>건 · 변경 +<sum_add>/-<sum_del>)
  1. <repo> #<num> <title>
     · +<add>/-<del> · 파일 <N>개 · 라벨 [<labels>]
     · 한 줄: <body 첫 줄, 없으면 title 그대로>
  2. <repo> #<num> <title>
     · ...

🚫 취소된 작업 (있을 때만 표시)
  · <repo> #<num> <title> — 머지 안 됨

🎯 오늘 할 일
  · TODO (수동 입력 자리)
  · TODO

🚧 블로커
  · 없음 / TODO

📊 메트릭
  · 머지 저장소: <repos 목록>
  · 라벨 분포: <top 3 labels>
```

## 3. 출력 끝에 안내

```
💡 그대로 슬랙/스크럼 보드에 붙여넣으세요.
   "오늘 할 일"/"블로커"는 한 줄씩 채울 자리.
```

## 절대 규칙

- 기간이 KST 기준임을 항상 1줄로 명시.
- `--author=@me` 필수. 남의 PR 섞이지 않게.
- LLM이 PR 내용 임의 요약 시 hedge 어휘(잘/효율적/빠르게/매끄럽게) 사용 금지.
  - 우선순위: body 첫 줄 그대로 → title 그대로.
- `gh` 미설치/미인증 시 사용자 안내 후 종료.
- 데이터 가공만. 새로운 작업 약속 자동 생성 금지 (오늘 할 일 / 블로커는 빈 자리만 제공).
