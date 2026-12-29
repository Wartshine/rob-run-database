import os, requests
from datetime import datetime, timezone
from supabase import create_client

APP_ID = "4262460"  # ROB RUN sur Steam
api = f"https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid={APP_ID}&count=100&maxlength=0&format=json"
news = requests.get(api, timeout=30).json().get("appnews", {}).get("newsitems", [])
supabase = create_client(os.environ["SUPABASE_URL"], os.environ["SUPABASE_SERVICE_ROLE_KEY"])
rows=[]
for item in news:
    rows.append({
      "id": str(item["gid"]),
      "title": item.get("title","Sans titre"),
      "published_at": datetime.fromtimestamp(item.get("date",0),tz=timezone.utc).isoformat(),
      "contents": item.get("contents",""),
      "source_url": item.get("url",""),
      "author": item.get("author","")
    })
if rows:
    supabase.table("patches").upsert(rows).execute()
print(f"{len(rows)} annonces Steam synchronisées.")
