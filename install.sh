#!/bin/bash
# ouroboros-skill-practice 설치 스크립트
set -e

REPO_DIR="${REPO_DIR:-$HOME/ouroboros-skill-practice}"
REPO_URL="https://github.com/hooni0918/ouroboros-skill-practice"

# 1. 레포 clone 또는 update
if [ -d "$REPO_DIR/.git" ]; then
  echo "📦 기존 레포 업데이트: $REPO_DIR"
  (cd "$REPO_DIR" && git pull --rebase)
else
  echo "📦 레포 clone: $REPO_DIR"
  git clone "$REPO_URL" "$REPO_DIR"
fi

# 2. 대상 디렉토리 보장
mkdir -p "$HOME/.claude/skills" "$HOME/.claude/commands"

# 3. Skill 심볼릭 링크
for skill in spec spec-gap spec-pm-rewrite; do
  target="$HOME/.claude/skills/$skill"
  src="$REPO_DIR/skills/$skill"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "⚠️  $target 이미 존재 (실제 파일). $target.bak 으로 백업."
    mv "$target" "$target.bak"
  fi
  ln -sfn "$src" "$target"
  echo "🔗 Skill 연결: $target"
done

# 4. Slash command 심볼릭 링크
for cmd in spec spec-gap spec-pm-rewrite pr-spec-extract daily-scrum; do
  target="$HOME/.claude/commands/$cmd.md"
  src="$REPO_DIR/commands/$cmd.md"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "⚠️  $target 이미 존재 (실제 파일). $target.bak 으로 백업."
    mv "$target" "$target.bak"
  fi
  ln -sfn "$src" "$target"
  echo "🔗 Command 연결: $target"
done

echo ""
echo "✅ 설치 완료. Claude Code 재시작 후 사용 가능합니다."
echo ""
echo "Skill (자동 발동):"
echo "  \"이 기획서 빈틈 좀 봐줘 ...\"     → spec-gap"
echo "  \"이거 명세로 굳혀줘\"             → spec"
echo "  \"AC 보강해줘\"                    → spec-pm-rewrite"
echo ""
echo "Slash Command (명시적):"
echo "  /spec-gap tier=low|mid|deep <텍스트>"
echo "  /spec <초기 요청>"
echo "  /spec-pm-rewrite <글>"
echo "  /pr-spec-extract <PR번호>"
echo "  /daily-scrum"
