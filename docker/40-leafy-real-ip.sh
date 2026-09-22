#!/bin/sh
# 컨테이너 기동 시 TRUSTED_PROXIES(CIDR, 쉼표 구분)로 nginx 의 set_real_ip_from 목록을 만든다.
# nginx 설정 파일은 환경변수를 직접 읽지 못하므로, 공식 이미지가 기동 때 실행해 주는
# /docker-entrypoint.d/ 스크립트로 include 파일을 생성한다.
#
# 비어 있으면 set_real_ip_from 을 하나도 만들지 않는다 = nginx 는 전달 헤더로 주소를 바꾸지 않는다.
# 도커 게이트웨이(.1)는 넣지 말 것. Docker Desktop 에서는 외부 요청이 모두 게이트웨이에서 온다.
set -eu

# 안내 메시지는 stderr 로 보낸다. stdout 은 액세스 로그(JSON) 전용이다.

OUT=/etc/nginx/conf.d/real_ip.inc
: > "$OUT"

if [ -z "${TRUSTED_PROXIES:-}" ]; then
    echo "leafy: TRUSTED_PROXIES 비어 있음 - set_real_ip_from 없음" >&2
    exit 0
fi

for cidr in $(echo "$TRUSTED_PROXIES" | tr ',' ' '); do
    case "$cidr" in
        *[!0-9a-fA-F:./]*)
            echo "leafy: TRUSTED_PROXIES 에 IP/CIDR 이 아닌 값: $cidr" >&2
            exit 1
            ;;
    esac
    echo "set_real_ip_from $cidr;" >> "$OUT"
done

echo "leafy: set_real_ip_from 설정" >&2
cat "$OUT" >&2
