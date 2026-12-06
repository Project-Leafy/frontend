<div align="center">

<img src="https://raw.githubusercontent.com/Project-Leafy/.github/main/assets/banner.svg" alt="Leafy 배너" width="100%">

# Leafy Frontend

</div>

> **사진 한 장으로 식물을 알아보고, AI로 진단하고, 때맞춰 챙겨 주는 반려식물 케어 서비스 _Leafy_ 의 모바일 웹 화면**입니다.

![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/Vanilla_JS-F7DF1E?logo=javascript&logoColor=black)
![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white)
![Kakao Maps](https://img.shields.io/badge/Kakao_Maps-FFCD00?logo=kakao&logoColor=black)

| 저장소 | 역할 |
| :-- | :-- |
| **frontend** (여기) | 모바일 웹 화면 (프레임워크 없이 HTML/CSS/JS) |
| [api-server](https://github.com/Project-Leafy/api-server) | Spring Boot 백엔드 (AI 식별·진단, 알림, 추천) |

---

## 📱 화면 구성

```mermaid
flowchart LR
    L["🔐 카카오 로그인<br/>index.html"] --> H["🏠 홈<br/>main"]
    H --> R["📷 식물 등록<br/>register 1→2→3"]
    H --> D["🩺 AI 진단<br/>diagnosis"]
    H --> C["📅 관리 캘린더<br/>calendar"]
    H --> RC["🌱 맞춤 추천<br/>recommend"]
    H --> DI["📖 식물 백과<br/>dictionary"]
    H --> MP["🪴 내 식물 상세<br/>myplant"]
    MP --> J["📔 성장 일지<br/>myplant_journal"]
```

| 화면 | 폴더 | 하는 일 |
| :-- | :-- | :-- |
| 로그인 | `index.html`, `callback.html` | 카카오 로그인 후 JWT 저장 |
| 홈 | `app/main` | 내 식물 목록과 각 기능 진입점 |
| 식물 등록 | `app/register` | 사진 촬영 → AI 식별 결과 확인 → 별명·관리 알림 설정 (3단계) |
| AI 진단 | `app/diagnosis` | 잎 사진으로 병해충 진단, 병명·확률·처방 표시 |
| 내 식물 | `app/myplant` | 식물 상세(관리 팁·적정 환경), 상태 변경, 진단 이력 |
| 성장 일지 | `app/myplant/myplant_journal` | 사진 일지 작성·조회·수정 |
| 관리 캘린더 | `app/calendar` | 물주기·분갈이·비료 일정 등록 |
| 다가오는 알람 | `app/alarm` | 예정된 관리 일정 모아 보기 |
| 맞춤 추천 | `app/recommend` | 설문 응답 → 나에게 맞는 식물 TOP 10 |
| 식물 백과 | `app/dictionary`, `app/plant_detail` | 식물 정보 검색과 상세 보기 |
| 주변 식물가게 | `app/nearby` | 현재 위치 근처 꽃집·화원을 카카오 지도로 표시 |
| 프로필 | `app/profile` | 가입일, 내 식물 수, 식물 건강 리포트 |

---

## 🏗️ 동작 방식

```mermaid
flowchart LR
    B["📱 브라우저"] --> N["Nginx (Docker)"]
    N -->|"/, /app/**"| F["정적 HTML·CSS·JS<br/>(이 저장소)"]
    N -->|"/api/**, /login/**, /oauth2/**"| S["api-server<br/>Spring Boot"]
```

- 화면마다 `*.html` + `*.css` + `*.js`가 한 폴더에 있고, API 호출은 `assets/js/core_api.js`(공통 fetch·토큰 처리)를 거칩니다.
- 백엔드 주소는 [`assets/js/config.js`](assets/js/config.js)의 `BACKEND_URL` 한 곳에서 바꿉니다.
- 배포: `main`에 push하면 GitHub Actions가 Nginx 이미지를 빌드해 Docker Hub에 올리고 EC2에서 교체합니다 ([`deploy.yml`](.github/workflows/deploy.yml), [`nginx.conf`](nginx.conf)).

---

## 📁 폴더 구조

```
/
├── index.html            # 로그인
├── callback.html         # OAuth 콜백 (토큰 저장)
├── app/                  # 화면별 폴더 (html + css + js)
│   ├── main/  register/  diagnosis/  myplant/  calendar/  alarm/
│   └── recommend/  dictionary/  plant_detail/  nearby/  profile/
├── assets/
│   ├── css/              # 공통 스타일
│   ├── js/               # auth.js, config.js, core_api.js
│   └── images/
├── nginx.conf            # 운영용 (HTTPS + API 프록시)
├── nginx-dev.conf        # 개발용
└── Dockerfile            # nginx:alpine 기반
```

---

## 🚀 로컬 실행

1. [api-server](https://github.com/Project-Leafy/api-server)를 먼저 `localhost:8080`에서 실행합니다.
2. `assets/js/config.js`에서 로컬 주소를 사용하도록 바꿉니다.
   ```js
   export const BACKEND_URL = 'http://localhost:8080';
   ```
3. 저장소 루트에서 정적 서버를 띄웁니다. (경로가 `/app/...` 절대 경로라 루트에서 서빙해야 합니다.)
   ```bash
   python3 -m http.server 5500
   ```
   또는 VS Code **Live Server**로 `index.html`을 엽니다.
4. 브라우저에서 http://localhost:5500 접속

---

## 🤝 협업 규칙

- **브랜치:** `main`(배포) ← 기능 브랜치(`feat/…`, `fix/…`)에서 PR, 1명 이상 승인 후 병합
- **커밋:** `feat` · `fix` · `docs` · `style` · `refactor` · `chore` 접두사 사용 (예: `feat: 로그인 페이지 UI 및 API 연동`)
