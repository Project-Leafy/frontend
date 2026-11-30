# 프론트엔드는 빌드 과정 없이 Nginx 웹 서버만 있으면 됩니다.
FROM nginx:alpine

# 로그 시각을 앱(KST)과 맞춘다. 안 맞추면 nginx 로그와 앱 로그가 9시간 어긋난다.
ENV TZ=Asia/Seoul

# 기동 안내 문구가 stdout 에 섞이지 않게 한다. stdout 에는 액세스 로그(JSON)만 남는다.
ENV NGINX_ENTRYPOINT_QUIET_LOGS=1

# 1. Nginx의 기본 설정 파일을 삭제 (우리가 만든 설정을 쓰기 위해)
RUN rm /etc/nginx/conf.d/default.conf

# 2. 화면에 필요한 파일만 웹 루트로 복사한다.
#    폴더 전체(COPY .)를 복사하면 .git·설정 파일이 그대로 웹에 공개된다.
COPY index.html callback.html /usr/share/nginx/html/
COPY app    /usr/share/nginx/html/app
COPY assets /usr/share/nginx/html/assets
COPY auth   /usr/share/nginx/html/auth

# 3. Nginx 설정 (웹 루트 밖)
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY proxy_headers.inc /etc/nginx/conf.d/proxy_headers.inc

# 4. Remediation 관리 include. 마운트가 없으면 이미지의 기본 파일(표식 한 줄)을 쓴다.
#    compose 가 이 디렉터리에 빈 호스트 디렉터리를 마운트하면 기동 스크립트가 기본 파일을 만든다.
RUN mkdir -p /etc/nginx/remediation \
    && printf '# Leafy remediation managed v1\n' > /etc/nginx/remediation/managed.conf
COPY docker/45-leafy-remediation-include.sh /docker-entrypoint.d/45-leafy-remediation-include.sh

# 5. 신뢰 프록시(set_real_ip_from) 목록을 기동 시 환경변수로 만든다.
COPY docker/40-leafy-real-ip.sh /docker-entrypoint.d/40-leafy-real-ip.sh
RUN chmod +x /docker-entrypoint.d/40-leafy-real-ip.sh /docker-entrypoint.d/45-leafy-remediation-include.sh \
    && touch /etc/nginx/conf.d/real_ip.inc

# 80번 포트 오픈
EXPOSE 80

# Nginx 실행 (기본 명령어 사용)
CMD ["nginx", "-g", "daemon off;"]
