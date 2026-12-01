from flask import Flask, abort, render_template

app = Flask(__name__)

ITEMS = {
    "otkrytka": {
        "name": "Открытка",
        "price": 35,
        "size": "А6",
        "description": "Двусторонняя печать на плотной матовой бумаге.",
    },
    "plakat": {
        "name": "Плакат",
        "price": 120,
        "size": "А3",
        "description": "Цветная печать на матовой бумаге для афиш.",
    },
    "nakleyka": {
        "name": "Наклейка",
        "price": 20,
        "size": "50 × 50 мм",
        "description": "Квадратная наклейка на самоклеящейся бумаге.",
    },
}


@app.get("/")
def catalog():
    return render_template("catalog.html", items=ITEMS)


@app.get("/items/<code>")
def item_detail(code):
    item = ITEMS.get(code)
    if item is None:
        abort(404)
    return render_template("item.html", item=item)


@app.errorhandler(404)
def page_not_found(error):
    return render_template("404.html"), 404
