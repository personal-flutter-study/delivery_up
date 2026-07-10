# Delivery Up - Module C API 서버 (FastAPI)

과제 PDF([모바일앱개발] 단일과제 1-1, Module C)와 함께 제공된 API 명세(JSON 컬렉션)를
기준으로 작성된 목(mock) REST API 서버입니다. DB 없이 인메모리로 동작하며, Postman/Yaak
컬렉션에 정의된 `baseUrl`, `token`, `userId` 환경변수 그대로 사용할 수 있습니다.

## 실행 방법

```bash
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
```

서버가 뜨면 http://localhost:8080/docs 에서 Swagger UI로 모든 API를 바로 테스트할 수 있습니다.

## 인증

컬렉션의 Project 설명과 동일하게 두 가지 방식 중 하나를 지원합니다.

- Header: `Authorization: Bearer {token}` (로그인 응답의 `data.token` 값)
- Query: `?userId={userId}` (Bearer 토큰 없이 간단히 테스트할 때 사용)

## 테스트 계정

`user{xxx}@mad.co.kr` / `Mobile{xxx}!` 형식이면 어떤 번호(xxx)든 로그인 시 자동으로 계정이
생성됩니다. (테스트 자동화 시나리오의 `user{xxx}@mad.co.kr` / `Mobile{xxx}!` 요구사항 대응)

- 프로토타입 화면 속 통계(주문 12 · 찜 5 · 리뷰 8)와 동일하게 시딩된 데모 계정: `user001@mad.co.kr` / `Mobile001!`
- 그 외 번호(예: `user123@mad.co.kr` / `Mobile123!`)는 이력 없이 빈 상태로 시작합니다.

## 엔드포인트 목록

| 영역 | Method | Path | 설명 |
|---|---|---|---|
| 인증 | POST | `/auth/login` | 로그인 |
| 프로필 | GET | `/profile/stats` | 주문/찜/리뷰 통계 조회 |
| 가게 | GET | `/stores` | 가게 목록 (categories, sort, keyword) |
| 가게 | GET | `/stores/{storeId}` | 가게 상세 (메뉴/옵션 포함) |
| 가게 | POST | `/stores/{storeId}/favorite` | 관심 가게 등록 |
| 가게 | DELETE | `/stores/{storeId}/favorite` | 관심 가게 해제 |
| 주문 | POST | `/orders` | 주문 접수 (최소주문금액 검증) |
| 주문 | GET | `/orders` | 주문 목록 조회 |
| 배송지 | GET | `/addresses` | 배송지 목록 조회 |
| 배송지 | POST | `/addresses` | 배송지 추가 |
| 배송지 | PATCH | `/addresses/{addressId}/default` | 대표 배송지 설정 (기능요구 005-6, 컬렉션에는 미포함된 보조 API) |
| 배송지 | DELETE | `/addresses/{addressId}` | 배송지 삭제 (기능요구 005-7, 컬렉션에는 미포함된 보조 API) |
| 리뷰 | POST | `/reviews` | 리뷰 등록 |
| 기타 | GET | `/health` | 헬스체크 |
| 기타 | POST | `/__reset` | 인메모리 상태 초기화 (반복 테스트용) |

## 카테고리 / 정렬 / 라벨 코드

- categories: `CHICKEN`, `BUNSIK`, `CAFE`, `KOREAN` (콤마로 다중 선택)
- sort: `DEFAULT`, `RATING`, `MIN_ORDER`, `DELIVERY_FEE`
- label: `HOME`, `COMPANY`, `ETC`
- 주문 status: `ACCEPTED`, `COOKING`, `DELIVERING`, `DELIVERED`, `CANCELLED` (신규 주문은 `ACCEPTED`로 생성)

## 응답 포맷

성공:
```json
{ "success": true, "message": "...", "data": { ... } }
```

실패 (400 유효성 검사):
```json
{ "success": false, "message": "...", "errors": [ { "code": "REQUIRED", "field": "email", "message": "..." } ] }
```

실패 (401/404):
```json
{ "success": false, "message": "...", "errors": [ { "code": "UNAUTHORIZED", "message": "..." } ] }
```
