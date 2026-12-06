# 백엔드로 넘길 때 원래 요청 정보를 전달한다.
proxy_set_header Host $host;
proxy_set_header X-Real-IP $remote_addr;
# 체인을 덮어쓰지 않고 누적한다(앞단에 nginx 가 더 있어도 이어지게).
# 백엔드는 신뢰 프록시 설정이 있으면 이 값을 오른쪽 끝부터 읽는다.
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
proxy_set_header X-Forwarded-Proto $scheme;
# nginx 로그와 앱 로그를 1:1 로 잇는 키. 앱이 이 값을 request_id 로 남기고 응답 헤더로도 돌려준다.
proxy_set_header X-Request-ID $request_id;
# Cloudflare 를 쓰지 않으므로 클라이언트가 보낸 CF-Connecting-IP 는 지운다.
# 그대로 넘기면 백엔드가 이 헤더를 원 소스 IP 로 믿어 위조가 통한다.
proxy_set_header CF-Connecting-IP "";
