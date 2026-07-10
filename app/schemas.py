from typing import Optional
from pydantic import BaseModel, Field


class LoginRequest(BaseModel):
    email: str
    password: str


class OrderItemIn(BaseModel):
    menuId: int
    optionIds: list[int] = Field(default_factory=list)
    quantity: int


class OrderCreateRequest(BaseModel):
    storeId: int
    addressId: int
    items: list[OrderItemIn]


class AddressCreateRequest(BaseModel):
    address: str
    addressDetail: Optional[str] = None
    label: str


class ReviewCreateRequest(BaseModel):
    orderId: int
    rating: int
    content: Optional[str] = None
    imageUrl: Optional[str] = None
