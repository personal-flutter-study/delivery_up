"""
Delivery Up - Module C
In-memory mock data store.

모든 데이터는 프로세스 메모리에서만 유지되며, 서버를 재시작하면 초기화됩니다.
(과제 특성상 DB 없이 자동화 테스트가 반복 실행될 수 있으므로, 상태를 리셋할 수 있는
POST /__reset 엔드포인트도 함께 제공합니다.)
"""
import itertools
import re
from datetime import datetime, timedelta
from typing import Optional

# ---------------------------------------------------------------------------
# 카테고리 / 정렬 / 라벨 / 주문상태 코드
# ---------------------------------------------------------------------------
CATEGORY_CODES = {"CHICKEN", "BUNSIK", "CAFE", "KOREAN"}
SORT_CODES = {"DEFAULT", "RATING", "MIN_ORDER", "DELIVERY_FEE"}
LABEL_CODES = {"HOME", "COMPANY", "ETC"}
ORDER_STATUS_CODES = ["ACCEPTED", "COOKING", "DELIVERING", "DELIVERED", "CANCELLED"]

# 로그인 이메일/비밀번호 패턴: user{xxx}@mad.co.kr / Mobile{xxx}!
LOGIN_EMAIL_RE = re.compile(r"^user(\d{3})@mad\.co\.kr$")
LOGIN_PASSWORD_RE = re.compile(r"^Mobile(\d{3})!$")


def _seed_stores():
    return [
        {
            "id": 1,
            "name": "바삭치킨 강남점",
            "imageUrl": "https://picsum.photos/seed/store1/400/300",
            "rating": 4.8,
            "minOrderPrice": 14000,
            "deliveryFee": 3000,
            "category": "CHICKEN",
            "menus": [
                {
                    "id": 10,
                    "name": "후라이드 치킨",
                    "description": "겉바속촉 오리지널",
                    "price": 18000,
                    "imageUrl": "https://picsum.photos/seed/menu10/300/300",
                    "options": [
                        {
                            "group": "부분육 선택",
                            "required": True,
                            "items": [
                                {"id": 100, "name": "순살", "price": 2000},
                                {"id": 101, "name": "한마리", "price": 0},
                            ],
                        },
                        {
                            "group": "추가 옵션",
                            "required": False,
                            "items": [
                                {"id": 110, "name": "치즈볼", "price": 3000},
                            ],
                        },
                    ],
                },
                {
                    "id": 11,
                    "name": "양념 치킨",
                    "description": "매콤달콤 특제소스",
                    "price": 19000,
                    "imageUrl": "https://picsum.photos/seed/menu11/300/300",
                    "options": [
                        {
                            "group": "부분육 선택",
                            "required": True,
                            "items": [
                                {"id": 102, "name": "순살", "price": 2000},
                                {"id": 103, "name": "한마리", "price": 0},
                            ],
                        }
                    ],
                },
                {
                    "id": 12,
                    "name": "감자튀김",
                    "description": "사이드 메뉴",
                    "price": 5000,
                    "imageUrl": "https://picsum.photos/seed/menu12/300/300",
                    "options": [],
                },
            ],
        },
        {
            "id": 2,
            "name": "우리분식 본점",
            "imageUrl": "https://picsum.photos/seed/store2/400/300",
            "rating": 4.5,
            "minOrderPrice": 9000,
            "deliveryFee": 2000,
            "category": "BUNSIK",
            "menus": [
                {
                    "id": 20,
                    "name": "떡볶이",
                    "description": "매콤한 국물떡볶이",
                    "price": 8000,
                    "imageUrl": "https://picsum.photos/seed/menu20/300/300",
                    "options": [
                        {
                            "group": "맵기 선택",
                            "required": True,
                            "items": [
                                {"id": 200, "name": "순한맛", "price": 0},
                                {"id": 201, "name": "매운맛", "price": 0},
                            ],
                        }
                    ],
                },
                {
                    "id": 21,
                    "name": "튀김모듬",
                    "description": "야채튀김, 오징어튀김 등",
                    "price": 6000,
                    "imageUrl": "https://picsum.photos/seed/menu21/300/300",
                    "options": [],
                },
            ],
        },
        {
            "id": 3,
            "name": "김밥천지 역삼",
            "imageUrl": "https://picsum.photos/seed/store3/400/300",
            "rating": 4.3,
            "minOrderPrice": 8000,
            "deliveryFee": 3000,
            "category": "KOREAN",
            "menus": [
                {
                    "id": 30,
                    "name": "참치김밥",
                    "description": "고소한 참치마요",
                    "price": 4000,
                    "imageUrl": "https://picsum.photos/seed/menu30/300/300",
                    "options": [],
                },
                {
                    "id": 31,
                    "name": "라면",
                    "description": "얼큰 라면",
                    "price": 4500,
                    "imageUrl": "https://picsum.photos/seed/menu31/300/300",
                    "options": [
                        {
                            "group": "사리 추가",
                            "required": False,
                            "items": [{"id": 300, "name": "계란 추가", "price": 1000}],
                        }
                    ],
                },
            ],
        },
        {
            "id": 4,
            "name": "카페모모 강남점",
            "imageUrl": "https://picsum.photos/seed/store4/400/300",
            "rating": 4.6,
            "minOrderPrice": 5000,
            "deliveryFee": 1500,
            "category": "CAFE",
            "menus": [
                {
                    "id": 40,
                    "name": "아메리카노",
                    "description": "깔끔한 원두 아메리카노",
                    "price": 4500,
                    "imageUrl": "https://picsum.photos/seed/menu40/300/300",
                    "options": [
                        {
                            "group": "온도 선택",
                            "required": True,
                            "items": [
                                {"id": 400, "name": "HOT", "price": 0},
                                {"id": 401, "name": "ICE", "price": 500},
                            ],
                        }
                    ],
                },
                {
                    "id": 41,
                    "name": "카페라떼",
                    "description": "부드러운 우유거품",
                    "price": 5000,
                    "imageUrl": "https://picsum.photos/seed/menu41/300/300",
                    "options": [],
                },
            ],
        },
        {
            "id": 5,
            "name": "정성한식 본점",
            "imageUrl": "https://picsum.photos/seed/store5/400/300",
            "rating": 4.4,
            "minOrderPrice": 12000,
            "deliveryFee": 3000,
            "category": "KOREAN",
            "menus": [
                {
                    "id": 50,
                    "name": "제육볶음",
                    "description": "매콤 제육볶음 정식",
                    "price": 10000,
                    "imageUrl": "https://picsum.photos/seed/menu50/300/300",
                    "options": [],
                }
            ],
        },
        {
            "id": 6,
            "name": "매콤분식당",
            "imageUrl": "https://picsum.photos/seed/store6/400/300",
            "rating": 4.1,
            "minOrderPrice": 10000,
            "deliveryFee": 2500,
            "category": "BUNSIK",
            "menus": [
                {
                    "id": 60,
                    "name": "순대볶음",
                    "description": "매콤한 순대볶음",
                    "price": 9000,
                    "imageUrl": "https://picsum.photos/seed/menu60/300/300",
                    "options": [],
                }
            ],
        },
    ]


class Store:
    """서버 전역 상태를 담는 컨테이너. 요청 핸들러들이 이 객체를 공유한다."""

    def __init__(self):
        self.reset()

    def reset(self):
        # 인증
        self.users: dict[int, dict] = {}          # user_id -> {id, email, name, grade, password}
        self.emails: dict[str, int] = {}           # email -> user_id
        self.tokens: dict[str, int] = {}            # token -> user_id

        # 도메인 데이터
        self.stores: list[dict] = _seed_stores()
        self.favorites: dict[int, set] = {}          # user_id -> set(store_id)
        self.addresses: dict[int, list] = {}          # user_id -> [address, ...]
        self.orders: dict[int, list] = {}              # user_id -> [order, ...]
        self.reviews: dict[int, list] = {}               # user_id -> [review, ...]

        self._address_id_seq = itertools.count(1)
        self._order_id_seq = itertools.count(1001)
        self._review_id_seq = itertools.count(5001)
        self._user_id_seq = itertools.count(1)

        # 데모/기본 사용자 (user001@mad.co.kr / Mobile001!) 를 프로토타입 수치와 맞춰 미리 시딩
        demo = self.get_or_create_user("user001@mad.co.kr", "Mobile001!", seed_stats=True)

    # -- 사용자 ---------------------------------------------------------
    def get_or_create_user(self, email: str, password: str, seed_stats: bool = False) -> dict:
        if email in self.emails:
            return self.users[self.emails[email]]

        user_id = next(self._user_id_seq)
        user = {
            "id": user_id,
            "email": email,
            "password": password,
            "name": "홍길동",
            "grade": "VIP" if seed_stats else "일반",
        }
        self.users[user_id] = user
        self.emails[email] = user_id
        self.favorites[user_id] = set()
        self.addresses[user_id] = []
        self.orders[user_id] = []
        self.reviews[user_id] = []

        if seed_stats:
            self._seed_demo_history(user_id)

        return user

    def _seed_demo_history(self, user_id: int):
        """프로토타입에 표시된 12/5/8 통계와 비슷하게 데모 이력을 채워준다."""
        now = datetime.now()
        for i in range(11):
            self.orders[user_id].append(
                {
                    "orderId": next(self._order_id_seq),
                    "storeId": 1,
                    "storeName": "바삭치킨 강남점",
                    "summary": "후라이드 치킨 외 1개",
                    "orderedAt": (now - timedelta(days=i + 1)).isoformat(timespec="seconds"),
                    "totalPrice": 48000,
                    "status": "DELIVERED",
                    "reviewed": i < 8,
                    "items": [],
                }
            )
        for sid in (1, 2, 3, 4, 5):
            self.favorites[user_id].add(sid)
        for i in range(8):
            self.reviews[user_id].append(
                {
                    "reviewId": next(self._review_id_seq),
                    "orderId": self.orders[user_id][i]["orderId"],
                    "rating": 5,
                    "content": "맛있게 잘 먹었습니다",
                    "imageUrl": None,
                }
            )

    def new_token(self, user_id: int) -> str:
        token = f"tok_{user_id}_{next(itertools.count())}_{int(datetime.now().timestamp())}"
        self.tokens[token] = user_id
        return token

    def resolve_user_id(self, authorization: Optional[str], user_id_query: Optional[str]) -> Optional[int]:
        """Authorization: Bearer {token} 헤더 우선, 없으면 ?userId= 쿼리로 인증을 대체한다."""
        if authorization and authorization.lower().startswith("bearer "):
            token = authorization[7:].strip()
            if token in self.tokens:
                return self.tokens[token]
            return None
        if user_id_query is not None:
            try:
                uid = int(user_id_query)
            except ValueError:
                return None
            if uid in self.users:
                return uid
            return None
        return None


db = Store()
