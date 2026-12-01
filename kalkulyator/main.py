from pathlib import Path
from typing import Literal

from fastapi import Query
from fastapi.responses import FileResponse
from fastapi_offline import FastAPIOffline

app = FastAPIOffline(title="Студия печати", redoc_url=None)
PRICES = {"otkrytka": 35, "plakat": 120, "nakleyka": 20}


@app.get("/", include_in_schema=False)
def home():
    return FileResponse(Path(__file__).with_name("index.html"))


@app.get("/api/price", summary="Рассчитать стоимость тиража")
def calculate_price(
    item: Literal["otkrytka", "plakat", "nakleyka"],
    quantity: int = Query(1, ge=1),
):
    return {
        "item": item,
        "quantity": quantity,
        "total": PRICES[item] * quantity,
    }
