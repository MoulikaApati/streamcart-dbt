# generate_products.py

import json
import random
from faker import Faker
from datetime import datetime, timedelta

fake = Faker()

products = []

categories = {
    "ELECTRONICS": ["televisions", "mobiles", "laptops"],
    "APPAREL": ["shirts", "jeans", "shoes"],
    "HOME GOODS": ["kitchen", "furniture", "decor"]
}

brands = [
    "samsung",
    "apple",
    "nike",
    "adidas",
    "sony",
    "lg",
    "hp",
    "dell"
]

availability_values = [
    "1",
    "0",
    "YES",
    "NO",
    True,
    False
]

tags_pool = [
    "smart",
    "4K",
    "OLED",
    "premium",
    "wireless",
    "gaming",
    "eco"
]

for batch in range(5):

    load_date = datetime.now() - timedelta(days=batch)

    for i in range(1, 501):

        category = random.choice(list(categories.keys()))
        sub_category = random.choice(categories[category])

        cost_price = round(random.uniform(100, 1000), 2)

        list_price = round(
            cost_price * random.uniform(1.05, 1.6),
            2
        )

        qty_on_hand = random.randint(0, 100)

        reorder_level = random.randint(5, 20)

        product = {

            "product_id": f"P-{i:03}",

            "name": f" {fake.word().title()} Product ",

            "category": category,

            "sub_category": sub_category,

            "brand": random.choice(brands),

            "is_available": random.choice(
                availability_values
            ),

            "tags": random.sample(tags_pool, 3),

            "specs": {
                "weight_kg": str(
                    round(random.uniform(1, 25), 1)
                ),
                "warranty_yr": str(
                    random.randint(1, 5)
                )
            },

            "pricing": {
                "cost_price": cost_price,
                "list_price": list_price,
                "currency": "USD"
            },

            "stock": {
                "qty_on_hand": str(qty_on_hand),
                "reorder_lvl": str(reorder_level),
                "warehouse": random.choice(
                    [
                        "WH-WEST",
                        "WH-EAST",
                        "WH-SOUTH"
                    ]
                )
            }
        }

        products.append({
            "data": json.dumps(product),
            "_loaded_at": load_date.strftime(
                "%Y-%m-%d %H:%M:%S"
            )
        })

with open(
        "../output/products.json",
        "w",
        encoding="utf-8"
) as f:

    for row in products:
        f.write(json.dumps(row))
        f.write("\n")

print(
    f"Generated {len(products)} product rows"
)