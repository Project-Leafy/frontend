#!/bin/sh
# Remediation 관리 include(/etc/nginx/remediation/managed.conf)가 없으면 기본 내용으로 만든다.
# compose 가 빈 호스트 디렉터리를 마운트한 첫 기동에서만 쓴다. 이미 있으면 건드리지 않는다
# (내용은 AIOps Remediation 실행기가 관리한다).
set -eu

FILE=/etc/nginx/remediation/managed.conf
if [ -e "$FILE" ]; then
    exit 0
fi
if ! printf '# Leafy remediation managed v1\n' > "$FILE" 2>/dev/null; then
    echo "leafy: $FILE 이 없고 만들 수도 없다(읽기 전용 마운트?). 표식 한 줄로 미리 만들어 둘 것" >&2
    exit 1
fi
echo "leafy: Remediation 관리 include 기본 파일 생성" >&2
