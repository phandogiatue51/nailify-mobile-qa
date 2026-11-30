import requests

url = "https://nailify-be.onrender.com/api"
r = requests.get(f"{url}/Salons")
salons = r.json()
print("Salons keys:", salons.keys())
data = salons.get("data")
if isinstance(data, dict):
    print("Data keys:", data.keys())
    items = data.get("items", [])
elif isinstance(data, list):
    items = data
else:
    items = []
print("Items count:", len(items))
if items:
    s0 = items[0]
    salon_id = s0.get("salonId") or s0.get("id")
    print("Salon 0:", s0.get("salonName"), salon_id)
    r2 = requests.get(f"{url}/NailArtists", params={"salonId": salon_id, "status": "Active", "PageSize": 50})
    artists_data = r2.json().get("data", {}).get("items", [])
    print("Artists:", [(a.get("fullName"), a.get("nailArtistId") or a.get("id")) for a in artists_data])
    
    dates = ["2026-11-30", "2026-12-01", "2026-12-02", "2026-12-03", "2026-12-04", "2026-12-05", "2026-12-06", "2026-12-07"]
    for a in artists_data:
        aid = a.get("nailArtistId") or a.get("id")
        name = a.get("fullName") or a.get("firstName")
        for d in dates:
            body = {
                "nailArtistId": aid,
                "bookingDate": d,
                "bookingItems": []
            }
            res = requests.post(f"{url}/Bookings/artist-available-slots", json=body)
            print(f"{name} ({d}) -> {res.status_code}: {res.text[:80]}")


