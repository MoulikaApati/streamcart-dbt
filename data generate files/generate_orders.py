import json
import random
from faker import Faker
from datetime import datetime, timedelta

fake = Faker()

orders = []

channels = [
    "mobile_app",
    "WEB",
    "Partner_API"
]

currencies = [
    "INR",
    "inr",
    "USD",
    "usd"
]

event_types = [
    "ORDER_PLACED",
    "order_placed",
    "Order_Placed",
    "ORDER_CANCELLED",
    "CHECKOUT",
    "PAGE_VIEW"
]

payment_statuses = [
    "SUCCESS",
    "success",
    "failed",
    "PENDING"
]

payment_methods = [
    "Credit Card",
    "credit card",
    "UPI",
    "upi",
    "Net Banking",
    "Debit Card"
]

tiers = [
    "gold",
    "Gold",
    "GOLD",
    "silver",
    "Silver",
    None
]

cities = [
    "mumbai",
    "delhi",
    "bangalore",
    "pune",
    "hyderabad"
]

products = [
    f"P-{i:03}"
    for i in range(1, 501)
]

# -------------------------------------------------
# Generate 5000 rows
# -------------------------------------------------

for i in range(1, 5001):

    customer_id = f"C-{random.randint(1,1000):05}"

    event_id = f"EVT-2024-{i:06}"

    # create duplicates every 100 rows
    if i % 100 == 0:
        event_id = f"EVT-2024-{i-1:06}"

    occurred_date = fake.date_time_between(
        start_date="-180d",
        end_date="now"
    )

    occurred_at = occurred_date.strftime(
        "%d/%m/%Y %H:%M:%S"
    )

    order_date = occurred_date.strftime(
        "%Y-%m-%d"
    )

    num_items = random.randint(1, 4)

    items = []

    order_total = 0

    for _ in range(num_items):

        qty = random.choice([
            random.randint(1, 5),
            None
        ])

        unit_price = round(
            random.uniform(50, 2000),
            2
        )

        discount_pct = random.choice([
            random.randint(0, 50),
            random.randint(61, 90)  # bad discounts
        ])

        items.append(
            {
                "product_id": random.choice(products),
                "qty": (
                    str(qty)
                    if qty is not None
                    else None
                ),
                "unit_price": f"${unit_price:,.2f}",
                "discount_pct": discount_pct
            }
        )

        order_total += unit_price * (
            qty if qty else 0
        )

    payload = {

        "event_id": event_id,

        "event_type": random.choice(
            event_types
        ),

        "occurred_at": occurred_at,

        "customer": {

            "id": f" {customer_id} ",

            "name": fake.name().upper(),

            "email": random.choice([
                fake.email().upper(),
                fake.email(),
                fake.email().title()
            ]),

            "phone": f"(+91) {random.randint(90000,99999)}-{random.randint(10000,99999)}",

            "tier": random.choice(
                tiers
            ),

            "address": {

                "city": random.choice(
                    cities
                ),

                "state": "MH",

                "country": "IN"
            }
        },

        "order": {

            "order_id": f"ORD-2024-{i:06}",

            "channel": random.choice(
                channels
            ),

            "placed_at": order_date,

            "currency": random.choice(
                currencies
            ),

            "total_amount": f"${order_total:,.2f}",

            "items": items,

            "payment": {

                "method": random.choice(
                    payment_methods
                ),

                "status": random.choice(
                    payment_statuses
                ),

                "gateway": random.choice([
                    "Razorpay",
                    "Stripe",
                    "PayU"
                ])
            }
        },

        "metadata": {

            "app_version": random.choice(
                [
                    "3.2.1",
                    "3.2.2",
                    "3.3.0"
                ]
            ),

            "is_test_event": random.choice(
                [
                    "false",
                    "false",
                    "false",
                    "true"
                ]
            )
        }
    }

    orders.append(
        {
            "data": json.dumps(payload),
            "_loaded_at": (
                occurred_date +
                timedelta(
                    minutes=random.randint(
                        1,
                        120
                    )
                )
            ).strftime(
                "%Y-%m-%d %H:%M:%S"
            ),
            "_source": random.choice(
                [
                    "mobile",
                    "web",
                    "partner"
                ]
            )
        }
    )

# -------------------------------------------------
# Save
# -------------------------------------------------

with open(
        "../output/orders.json",
        "w",
        encoding="utf-8"
) as f:

    for row in orders:
        f.write(json.dumps(row))
        f.write("\n")

print(
    f"Generated {len(orders)} orders"
)