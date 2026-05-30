#!/usr/bin/env bash
#
# nginx-ports installer
#   curl -fsSL https://raw.githubusercontent.com/imtelloper/nginx-ports/main/install.sh | bash
#
# 단일 파일 `ports` 를 ~/.local/bin 에 설치한다. 외부 패키지 의존성 없음.
#
set -euo pipefail

REPO_RAW="${PORTS_REPO_RAW:-https://raw.githubusercontent.com/imtelloper/nginx-ports/main}"
BIN_DIR="${PORTS_BIN_DIR:-$HOME/.local/bin}"
DEST="$BIN_DIR/ports"

c_grn=$'\033[32m'; c_red=$'\033[31m'; c_yel=$'\033[33m'; c_dim=$'\033[2m'; c_off=$'\033[0m'
info() { printf "%s\n" "$*"; }
ok()   { printf "${c_grn}✓${c_off} %s\n" "$*"; }
warn() { printf "${c_yel}!${c_off} %s\n" "$*"; }
err()  { printf "${c_red}✗${c_off} %s\n" "$*" >&2; }

info "nginx-ports 설치 중..."

# 1) 의존성 점검 (없어도 설치는 진행, 경고만)
command -v python3 >/dev/null 2>&1 && ok "python3 있음" || err "python3 없음 — 실행하려면 필요"
command -v ss      >/dev/null 2>&1 && ok "ss(iproute2) 있음" || warn "ss 없음 — 'sudo apt install iproute2'"
command -v nginx   >/dev/null 2>&1 && ok "nginx 있음" || warn "nginx 없음 — 이 PC에 nginx가 없으면 보여줄 게 없음"

# 2) 스크립트 가져오기
#    - install.sh 를 디스크에서 직접 실행(./install.sh)했고 옆에 ports 파일이 있으면 복사
#    - curl|bash 파이프 실행이면 SELF 가 실제 파일이 아니므로 무조건 다운로드
#      (cwd 에 우연히 있는 무관한 ports 파일을 집어오는 사고 방지)
mkdir -p "$BIN_DIR"
SELF="${BASH_SOURCE[0]:-$0}"
SRC_DIR=""
if [ -f "$SELF" ] && [ "$(basename -- "$SELF")" = "install.sh" ]; then
  SRC_DIR="$(cd "$(dirname -- "$SELF")" && pwd)"
fi
if [ -n "$SRC_DIR" ] && [ -f "$SRC_DIR/ports" ]; then
  cp "$SRC_DIR/ports" "$DEST"
  ok "로컬 파일에서 복사: $SRC_DIR/ports"
else
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$REPO_RAW/ports" -o "$DEST"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$DEST" "$REPO_RAW/ports"
  else
    err "curl/wget 둘 다 없음 — 다운로드 불가"; exit 1
  fi
  ok "다운로드 완료: $REPO_RAW/ports"
fi
chmod +x "$DEST"

# 받은 내용이 진짜 ports 스크립트인지 확인
if ! head -1 "$DEST" | grep -q "python3"; then
  err "설치된 파일이 ports 스크립트가 아닙니다. 다운로드가 잘못됐을 수 있어요:"
  err "  head -3 $DEST"
  exit 1
fi
ok "설치됨: $DEST"

# 3) PATH 점검
case ":$PATH:" in
  *":$BIN_DIR:"*) ok "$BIN_DIR 가 PATH 에 있음 — 바로 'ports' 실행 가능" ;;
  *)
    warn "$BIN_DIR 가 PATH 에 없음. 아래 한 줄을 셸 설정에 추가하세요:"
    printf "${c_dim}    echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.zshrc && source ~/.zshrc${c_off}\n"
    printf "${c_dim}    # bash 사용 시 ~/.zshrc 대신 ~/.bashrc${c_off}\n"
    ;;
esac

info ""
ok "완료. 이제 'ports' 또는 'ports -w' 로 실행하세요."
