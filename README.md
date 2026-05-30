# nginx-ports (`ports`)

이 PC의 nginx 설정을 파싱해서 **외부 listen 포트 → 서비스 → 백엔드 포트(들)** 매핑과
각 포트의 실시간 상태(LISTEN 여부 · 프로세스명 · 백엔드 헬스)를 한 화면에 보여주는 CLI.

여러 서비스를 nginx로 프록시하다 보면 포트가 헷갈리는데, `htop`처럼 한 명령어로 전부 보인다.

```
  nginx port map    nginx ● running    2026-05-30 13:52:50

  LISTEN  SERVICE             MODE   BACKEND               PROC              HEALTH
  ──────────────────────────────────────────────────────────────────────────────────
  :3010   convert.front       proxy  3015                  next-server       ● 1/1
  :3080   aickyway.back       lb×6   8080-8085             uvicorn           ●●●●●● 6/6
  :3070   aickyway.gen        proxy  7080                  -                 ○ 0/1 DOWN
  ...
  11 endpoints  2 with backend issues
```

## 설치

```bash
curl -fsSL https://raw.githubusercontent.com/imtelloper/nginx-ports/main/install.sh | bash
```

`~/.local/bin/ports` 에 설치된다. 업데이트도 같은 명령으로.

> 의존성: `python3` + `ss`(iproute2, 리눅스 기본) + `nginx`. 외부 패키지/`pip` 불필요.

## 사용법

```
ports          한 번 출력
ports -w       2초마다 실시간 갱신 (htop처럼, Ctrl-C 종료)
ports -w 5     5초 간격
ports -a       nginx가 안 떠 있는(바인딩 안 된) 포트 경고 표시
ports -j       JSON 출력 (모니터링/스크립트 연동)
ports --no-color
```

## 열 의미

| 열 | 의미 |
|---|---|
| **LISTEN** | nginx가 외부로 여는 포트. 초록=실제 바인딩 중, 빨강=conf엔 있으나 미바인딩(reload 필요 신호) |
| **SERVICE** | conf 파일명 |
| **MODE** | `proxy`(단일) · `lb×N`(업스트림 로드밸런싱) · `static`(root) |
| **BACKEND** | 프록시 대상 포트(연속 범위는 `8080-8085`로 압축) |
| **PROC** | 그 백엔드 포트를 물고 있는 프로세스명 |
| **HEALTH** | 백엔드별 `●`살아있음 / `○`죽음 + `up/total` |

## 동작 방식

`/etc/nginx/sites-enabled` 와 `/etc/nginx/conf.d` 의 `listen` / `upstream` / `proxy_pass` /
`server_name` / `root` 를 일반적으로 파싱하므로, conf를 추가·수정해도 코드 변경 없이 자동 반영된다.
포트 상태는 `ss -ltnp` 로 확인한다.
