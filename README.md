# ouroboros-skill-practice

> Claude Code용 **SDD(Spec-Driven Development) 스킬 5종**. [Ouroboros](https://github.com/Q00/ouroboros)의 핵심 아이디어를 가볍게 차용해 한국어 개인 워크플로용으로 재패키징한 결과물.

## 무엇을 만들었는가

| 이름 | 종류 | 한 줄 설명 |
| --- | --- | --- |
| `spec` | Skill + Command | 5 페르소나 Socratic 인터뷰로 모호한 요청을 frozen YAML로 굳힘 |
| `spec-gap` | Skill + Command | 이미 쓴 명세를 6차원으로 채점. `tier=low/mid/deep` 토큰 조절 |
| `spec-pm-rewrite` | Skill + Command | PM 글 한국어 윤문 + 측정 가능한 AC 보강 |
| `pr-spec-extract` | Command | 닫힌 PR을 6차원 spec으로 역추출 (사후 문서화) |
| `daily-scrum` | Command | 본인 머지 PR을 스크럼 보고문으로 자동 정리 |

## Ouroboros에서 무엇을 차용했는가

3개 핵심 개념만 가져왔습니다.

1. **Ambiguity Gate** — 명확도가 일정 수준(0.8) 이상이어야 다음 단계로 진행. `spec` 의 수렴 판정, `spec-gap tier=deep` 의 0.8 게이트에 적용.
2. **Multi-Persona Interview** — 한 LLM에 여러 시각을 강제로 분기시켜 빈틈을 노출. Ouroboros의 9 페르소나를 5개(spec) / 2개(mid) / 5개(deep)로 *티어별*로 줄임.
3. **Code-Enforced Order** — 프롬프트가 아니라 명령 코드가 단계 순서를 잠금. *프롬프트 룰은 LLM이 무시할 수 있다는* Ouroboros 인사이트를 슬래시 명령·Skill 분기에 적용.

차용하지 않은 것: contract_id, ralph 루프, 온톨로지 유사도, 9 페르소나 풀세트, 다중 모델 합의. **개인 워크플로엔 무게추라서 의도적으로 뺐습니다.**

## Ouroboros와의 차이

| 항목 | Ouroboros | 본 레포 |
| --- | --- | --- |
| 대상 | LLM 워크플로 전반 | 명세 단계만 |
| 페르소나 | 9개 풀세트 | 티어별 0~5개 |
| 비용 조절 | 없음 | `tier=low/mid/deep` 명시 |
| 출력 언어 | 영문 | 한국어 |
| 도구 수 | 풀 CLI | Skill 3 + Command 5 (이중 진입점) |
| 자식 세션 | 있음 (disposable) | 없음 (단일 세션) |

## 설치

```bash
curl -sL https://raw.githubusercontent.com/hooni0918/ouroboros-skill-practice/main/install.sh | bash
```

또는 수동:

```bash
git clone https://github.com/hooni0918/ouroboros-skill-practice ~/ouroboros-skill-practice
bash ~/ouroboros-skill-practice/install.sh
```

설치되는 위치: `~/.claude/skills/` 와 `~/.claude/commands/` 에 심볼릭 링크.

## 사용법

### Skill (자동 발동)
```
"이 기획서 빈틈 좀 봐줘 (텍스트)"     → spec-gap 자동 발동
"이거 명세로 굳혀줘"                  → spec 자동 발동
"AC 보강해줘"                         → spec-pm-rewrite 자동 발동
```

### Slash Command (명시적 호출)
```
/spec-gap tier=low <명세 텍스트>      # 30초 채점
/spec-gap tier=mid <명세 텍스트>      # 보강 후보 제안
/spec-gap tier=deep <명세 텍스트>     # 0.8 통과까지 인터뷰
/spec <초기 요청>                     # 인터뷰로 frozen YAML
/spec-pm-rewrite <글>                 # 윤문 + AC 보강
/pr-spec-extract <PR번호>             # PR → spec
/daily-scrum                          # 어제오늘 PR → 스크럼
```

## 공통 원칙

- **본문에 없는 정보는 만들지 않음.** 추측 금지, 빈칸은 빈칸으로.
- **데이터 가공만.** 새 요구사항이나 약속을 자동 생성하지 않음.
- **명세 단계와 코드 단계 분리.** Skill은 명세 작업만 하고 구현 코드는 쓰지 않음.

## 디렉토리 구조

```
ouroboros-skill-practice/
├── skills/                   ← Skill (자동 발동)
│   ├── spec/SKILL.md
│   ├── spec-gap/SKILL.md
│   └── spec-pm-rewrite/SKILL.md
└── commands/                 ← Slash Command (명시적 호출)
    ├── spec.md
    ├── spec-gap.md
    ├── spec-pm-rewrite.md
    ├── pr-spec-extract.md
    └── daily-scrum.md
```

## License

MIT
