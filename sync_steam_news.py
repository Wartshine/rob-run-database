import os
import requests
from datetime import datetime, timezone
from supabase import create_client

APP_ID = "4262460"

api = (
    "https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/"
    f"?appid={APP_ID}&count=100&maxlength=0&format=json"
)

response = requests.get(api, timeout=30)
response.raise_for_status()

news = response.json().get("appnews", {}).get("newsitems", [])

supabase = create_client(
    os.environ["SUPABASE_URL"],
    os.environ["SUPABASE_SERVICE_ROLE_KEY"]
)

inserted = 0
updated = 0

for item in news:
    steam_gid = str(item["gid"])
    row = {
        "steam_gid": steam_gid,
        "title": item.get("title") or "Sans titre",
        "content": item.get("contents", ""),
        "published_at": datetime.fromtimestamp(
            item.get("date", 0),
            tz=timezone.utc
        ).isoformat(),
        "source_url": item.get("url", ""),
        "author": item.get("author", "")
    }

    existing = (
        supabase.table("patches")
        .select("id")
        .eq("steam_gid", steam_gid)
        .limit(1)
        .execute()
    )

    if existing.data:
        (
            supabase.table("patches")
            .update(row)
            .eq("id", existing.data[0]["id"])
            .execute()
        )
        updated += 1
    else:
        supabase.table("patches").insert(row).execute()
        inserted += 1

print(
    f"Synchronisation Steam terminée : "
    f"{inserted} nouvelle(s) annonce(s), {updated} mise(s) à jour."
)
