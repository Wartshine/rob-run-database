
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

rows = []

for item in news:
    rows.append({
        "steam_gid": str(item["gid"]),
        "title": item.get("title") or "Sans titre",
        "content": item.get("contents", ""),
        "published_at": datetime.fromtimestamp(
            item.get("date", 0),
            tz=timezone.utc
        ).isoformat(),
        "source_url": item.get("url", ""),
        "author": item.get("author", "")
    })

if rows:
    supabase.table("patches").upsert(
        rows,
        on_conflict="steam_gid"
    ).execute()

print(f"{len(rows)} annonces Steam synchronisées.")
