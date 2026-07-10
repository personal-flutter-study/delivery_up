"""
Delivery Up - Module C REST API 서버 (FastAPI)

과제 PDF("3. Module C")와 함께 제공된 API 명세(JSON, Postman/Yaak 컬렉션)를 기준으로 구현했습니다.

- 인증: Authorization: Bearer {token} 헤더 우선, 없으면 ?userId= 쿼리 파라미터로 대체 인증 가능
  (컬렉션 Project 설명의 Authentication 섹션과 동일)
- 응답 포맷: { "success": bool, "message"?: str, "data"?: ..., "errors"?: [...] }
- 데이터는 프로세스 메모리에 저장됩니다 (DB 없음). 자동화 테스트를 반복 실행하려면
  POST /__reset 으로 초기 상태로 되돌릴 수 있습니다.

실행:
    uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
"""
from datetime import datetime
from typing import Optional

from fastapi import FastAPI, Header, Query, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .data import (
    CATEGORY_CODES,
    LABEL_CODES,
    LOGIN_EMAIL_RE,
    LOGIN_PASSWORD_RE,
    SORT_CODES,
    db,
)
from .schemas import (
    AddressCreateRequest,
    LoginRequest,
    OrderCreateRequest,
    ReviewCreateRequest,
)

app = FastAPI(
    title="Delivery Up - Module C API",
    description="함께배달(Delivery Up) 모바일앱개발 과제 Module C REST API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


# ---------------------------------------------------------------------------
# 공통 에러 / 응답 헬퍼
# ---------------------------------------------------------------------------
class ApiError(Exception):
    def __init__(self, status_code: int, message: str, errors: Optional[list] = None):
        self.status_code = status_code
        self.message = message
        self.errors = errors or []


@app.exception_handler(ApiError)
async def api_error_handler(request: Request, exc: ApiError):
    body = {"success": False, "message": exc.message}
    if exc.errors:
        body["errors"] = exc.errors
    return JSONResponse(status_code=exc.status_code, content=body)


@app.exception_handler(Exception)
async def unhandled_error_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={
            "success": False,
            "message": "서버 오류가 발생했습니다.",
            "errors": [{"code": "INTERNAL_ERROR", "message": str(exc)}],
        },
    )


def unauthorized() -> ApiError:
    return ApiError(
        401,
        "인증에 실패했습니다.",
        [{"code": "UNAUTHORIZED", "message": "인증이 필요합니다."}],
    )


def not_found(message: str) -> ApiError:
    return ApiError(404, message, [{"code": "NOT_FOUND", "message": message}])


def require_user(
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
) -> int:
    uid = db.resolve_user_id(authorization, userId)
    if uid is None:
        raise unauthorized()
    return uid


# ---------------------------------------------------------------------------
# 001. 인증
# ---------------------------------------------------------------------------
@app.post("/auth/login")
def login(body: LoginRequest):
    errors = []
    email = (body.email or "").strip()
    password = body.password or ""

    if not email:
        errors.append({"code": "REQUIRED", "field": "email", "message": "이메일을 입력해주세요."})
    elif "@" not in email or "." not in email.split("@")[-1]:
        errors.append(
            {"code": "INVALID_FORMAT", "field": "email", "message": "올바른 이메일 형식을 입력해주세요."}
        )

    if not password:
        errors.append({"code": "REQUIRED", "field": "password", "message": "비밀번호를 입력해주세요."})

    if errors:
        raise ApiError(400, "유효성 검사에 실패했습니다.", errors)

    email_match = LOGIN_EMAIL_RE.match(email)
    password_match = LOGIN_PASSWORD_RE.match(password)

    valid = bool(
        email_match
        and password_match
        and email_match.group(1) == password_match.group(1)
    )

    # 미리 시딩된 데모 계정(user001)은 항상 고정 비밀번호로만 로그인 허용
    if email in db.emails:
        user = db.users[db.emails[email]]
        valid = valid and password == user["password"]

    if not valid:
        raise ApiError(
            401,
            "로그인 실패",
            [{"code": "INVALID_CREDENTIALS", "message": "이메일 또는 비밀번호가 올바르지 않습니다."}],
        )

    user = db.get_or_create_user(email, password)
    token = db.new_token(user["id"])

    return {
        "success": True,
        "message": "로그인 성공",
        "data": {
            "token": token,
            "user": {
                "id": user["id"],
                "email": user["email"],
                "name": user["name"],
                "grade": user["grade"],
            },
        },
    }


# ---------------------------------------------------------------------------
# 002. 프로필
# ---------------------------------------------------------------------------
@app.get("/profile/stats")
def profile_stats(user_id: int = None, authorization: Optional[str] = Header(default=None), userId: Optional[str] = Query(default=None)):
    uid = require_user(authorization, userId)
    return {
        "success": True,
        "data": {
            "orderCount": len(db.orders.get(uid, [])),
            "favoriteCount": len(db.favorites.get(uid, set())),
            "reviewCount": len(db.reviews.get(uid, [])),
        },
    }


# ---------------------------------------------------------------------------
# 003. 가게
# ---------------------------------------------------------------------------
def _store_card(store: dict, uid: Optional[int]) -> dict:
    favs = db.favorites.get(uid, set()) if uid is not None else set()
    return {
        "id": store["id"],
        "name": store["name"],
        "imageUrl": store["imageUrl"],
        "rating": store["rating"],
        "minOrderPrice": store["minOrderPrice"],
        "deliveryFee": store["deliveryFee"],
        "category": store["category"],
        "favorite": store["id"] in favs,
    }


@app.get("/stores")
def list_stores(
    categories: Optional[str] = Query(default=None),
    sort: Optional[str] = Query(default="DEFAULT"),
    keyword: Optional[str] = Query(default=None),
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)

    result = list(db.stores)

    if categories:
        wanted = {c.strip().upper() for c in categories.split(",") if c.strip()}
        wanted &= CATEGORY_CODES
        if wanted:
            result = [s for s in result if s["category"] in wanted]

    if keyword:
        kw = keyword.strip().lower()
        result = [s for s in result if kw in s["name"].lower()]

    sort_code = (sort or "DEFAULT").upper()
    if sort_code not in SORT_CODES:
        sort_code = "DEFAULT"

    if sort_code == "RATING":
        result = sorted(result, key=lambda s: s["rating"], reverse=True)
    elif sort_code == "MIN_ORDER":
        result = sorted(result, key=lambda s: s["minOrderPrice"])
    elif sort_code == "DELIVERY_FEE":
        result = sorted(result, key=lambda s: s["deliveryFee"])
    # DEFAULT: 등록 순서 그대로 유지

    return {"success": True, "data": [_store_card(s, uid) for s in result]}


def _find_store(store_id: int) -> dict:
    for s in db.stores:
        if s["id"] == store_id:
            return s
    raise not_found("가게를 찾을 수 없습니다.")


@app.get("/stores/{store_id}")
def store_detail(
    store_id: int,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)
    store = _find_store(store_id)
    favs = db.favorites.get(uid, set())

    return {
        "success": True,
        "data": {
            "id": store["id"],
            "name": store["name"],
            "imageUrl": store["imageUrl"],
            "rating": store["rating"],
            "minOrderPrice": store["minOrderPrice"],
            "deliveryFee": store["deliveryFee"],
            "favorite": store["id"] in favs,
            "menus": store["menus"],
        },
    }


@app.post("/stores/{store_id}/favorite")
def add_favorite(
    store_id: int,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)
    _find_store(store_id)
    db.favorites.setdefault(uid, set()).add(store_id)
    return JSONResponse(
        status_code=201,
        content={"success": True, "data": {"storeId": store_id, "favorite": True}},
    )


@app.delete("/stores/{store_id}/favorite")
def remove_favorite(
    store_id: int,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)
    _find_store(store_id)
    db.favorites.setdefault(uid, set()).discard(store_id)
    return {"success": True, "data": {"storeId": store_id, "favorite": False}}


# ---------------------------------------------------------------------------
# 004. 주문
# ---------------------------------------------------------------------------
def _menu_and_options(store: dict, menu_id: int):
    for menu in store["menus"]:
        if menu["id"] == menu_id:
            return menu
    return None


@app.post("/orders")
def create_order(
    body: OrderCreateRequest,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)

    if not body.items:
        raise ApiError(
            400,
            "유효성 검사에 실패했습니다.",
            [{"code": "REQUIRED", "field": "items", "message": "주문 항목이 없습니다."}],
        )

    for item in body.items:
        if item.quantity < 1:
            raise ApiError(
                400,
                "유효성 검사에 실패했습니다.",
                [{"code": "MIN_VALUE", "field": "quantity", "message": "수량은 1 이상이어야 합니다."}],
            )

    store = _find_store(body.storeId)

    addresses = db.addresses.get(uid, [])
    if not any(a["id"] == body.addressId for a in addresses):
        raise not_found("배송지를 찾을 수 없습니다.")

    item_summaries = []
    total_price = 0
    for item in body.items:
        menu = _menu_and_options(store, item.menuId)
        if menu is None:
            raise not_found("메뉴를 찾을 수 없습니다.")

        option_price = 0
        valid_option_ids = {
            opt["id"] for group in menu["options"] for opt in group["items"]
        }
        for oid in item.optionIds:
            if oid not in valid_option_ids:
                raise not_found("옵션을 찾을 수 없습니다.")
            for group in menu["options"]:
                for opt in group["items"]:
                    if opt["id"] == oid:
                        option_price += opt["price"]

        line_total = (menu["price"] + option_price) * item.quantity
        total_price += line_total
        item_summaries.append({"name": menu["name"], "quantity": item.quantity})

    if total_price < store["minOrderPrice"]:
        raise ApiError(
            400,
            "유효성 검사에 실패했습니다.",
            [{"code": "MIN_ORDER", "field": "items", "message": "최소주문금액을 충족하지 않습니다."}],
        )

    order_id = next(db._order_id_seq)
    first = item_summaries[0]
    summary = first["name"] if len(item_summaries) == 1 else f"{first['name']} 외 {len(item_summaries) - 1}개"

    order = {
        "orderId": order_id,
        "storeId": store["id"],
        "storeName": store["name"],
        "summary": summary,
        "orderedAt": datetime.now().isoformat(timespec="seconds"),
        "totalPrice": total_price,
        "status": "ACCEPTED",
        "reviewed": False,
        "items": [i.model_dump() for i in body.items],
    }
    db.orders.setdefault(uid, []).insert(0, order)

    return JSONResponse(
        status_code=201,
        content={
            "success": True,
            "message": "주문이 접수되었습니다.",
            "data": {
                "orderId": order["orderId"],
                "storeName": order["storeName"],
                "totalPrice": order["totalPrice"],
                "status": order["status"],
            },
        },
    )


@app.get("/orders")
def list_orders(
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)
    orders = db.orders.get(uid, [])
    data = [
        {
            "orderId": o["orderId"],
            "storeName": o["storeName"],
            "summary": o["summary"],
            "orderedAt": o["orderedAt"],
            "totalPrice": o["totalPrice"],
            "status": o["status"],
            "reviewed": o["reviewed"],
        }
        for o in orders
    ]
    return {"success": True, "data": data}


# ---------------------------------------------------------------------------
# 005. 배송지
# ---------------------------------------------------------------------------
@app.get("/addresses")
def list_addresses(
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)
    return {"success": True, "data": db.addresses.get(uid, [])}


@app.post("/addresses")
def create_address(
    body: AddressCreateRequest,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)

    errors = []
    if not body.address or not body.address.strip():
        errors.append({"code": "REQUIRED", "field": "address", "message": "주소를 입력해주세요."})
    if body.addressDetail and len(body.addressDetail) > 50:
        errors.append(
            {"code": "INVALID_LENGTH", "field": "addressDetail", "message": "상세주소는 50자 이하로 입력해주세요."}
        )
    label = (body.label or "").strip().upper()
    if not label:
        errors.append({"code": "REQUIRED", "field": "label", "message": "배송지 라벨을 선택해주세요."})
    elif label not in LABEL_CODES:
        errors.append({"code": "INVALID_VALUE", "field": "label", "message": "올바른 라벨을 선택해주세요."})

    if errors:
        raise ApiError(400, "유효성 검사에 실패했습니다.", errors)

    existing = db.addresses.setdefault(uid, [])
    new_address = {
        "id": next(db._address_id_seq),
        "label": label,
        "address": body.address.strip(),
        "addressDetail": (body.addressDetail or "").strip() or None,
        "isDefault": len(existing) == 0,
    }
    existing.append(new_address)

    return JSONResponse(
        status_code=201,
        content={"success": True, "message": "배송지가 저장되었습니다.", "data": new_address},
    )


@app.patch("/addresses/{address_id}/default")
def set_default_address(
    address_id: int,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    """배송지 항목 클릭 시 대표 배송지로 설정 (기능 요구사항 005-6)."""
    uid = require_user(authorization, userId)
    addresses = db.addresses.get(uid, [])
    if not any(a["id"] == address_id for a in addresses):
        raise not_found("배송지를 찾을 수 없습니다.")
    for a in addresses:
        a["isDefault"] = a["id"] == address_id
    return {"success": True, "data": addresses}


@app.delete("/addresses/{address_id}")
def delete_address(
    address_id: int,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    """배송지 삭제 (기능 요구사항 005-7)."""
    uid = require_user(authorization, userId)
    addresses = db.addresses.get(uid, [])
    remaining = [a for a in addresses if a["id"] != address_id]
    if len(remaining) == len(addresses):
        raise not_found("배송지를 찾을 수 없습니다.")
    if not any(a["isDefault"] for a in remaining) and remaining:
        remaining[0]["isDefault"] = True
    db.addresses[uid] = remaining
    return {"success": True, "data": remaining}


# ---------------------------------------------------------------------------
# 006. 리뷰
# ---------------------------------------------------------------------------
@app.post("/reviews")
def create_review(
    body: ReviewCreateRequest,
    authorization: Optional[str] = Header(default=None),
    userId: Optional[str] = Query(default=None),
):
    uid = require_user(authorization, userId)

    errors = []
    if body.rating is None:
        errors.append({"code": "REQUIRED", "field": "rating", "message": "별점을 선택해주세요."})
    elif not (1 <= body.rating <= 5):
        errors.append({"code": "OUT_OF_RANGE", "field": "rating", "message": "별점은 1점 이상 5점 이하여야 합니다."})

    if body.content and len(body.content) > 300:
        errors.append({"code": "INVALID_LENGTH", "field": "content", "message": "리뷰 내용은 300자 이하로 입력해주세요."})

    if errors:
        raise ApiError(400, "유효성 검사에 실패했습니다.", errors)

    order = next((o for o in db.orders.get(uid, []) if o["orderId"] == body.orderId), None)
    if order is None:
        raise not_found("주문을 찾을 수 없습니다.")

    review = {
        "reviewId": next(db._review_id_seq),
        "orderId": body.orderId,
        "rating": body.rating,
        "content": body.content,
        "imageUrl": body.imageUrl,
    }
    db.reviews.setdefault(uid, []).append(review)
    order["reviewed"] = True

    return JSONResponse(
        status_code=201,
        content={
            "success": True,
            "message": "리뷰가 등록되었습니다.",
            "data": {"reviewId": review["reviewId"], "orderId": review["orderId"], "rating": review["rating"]},
        },
    )


# ---------------------------------------------------------------------------
# 유틸리티
# ---------------------------------------------------------------------------
@app.get("/health")
def health():
    return {"success": True, "message": "ok"}


@app.post("/__reset")
def reset_state():
    """테스트 자동화가 반복 실행될 수 있도록 서버 상태를 초기화한다."""
    db.reset()
    return {"success": True, "message": "상태가 초기화되었습니다."}
