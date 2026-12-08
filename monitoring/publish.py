"""Enable the versioned public link via Grafana's loopback admin API."""
import base64
import json
import os
from urllib.error import HTTPError
from urllib.request import Request, urlopen

TOKEN = "6c96c233392848199f87c4ef223e450b"
URL = "http://127.0.0.1:3300/api/dashboards/uid/twin-traffic/public-dashboards/"
AUTH = base64.b64encode(f"admin:{os.environ['GRAFANA_ADMIN_PASSWORD']}".encode()).decode()


def request(method: str, url: str, body: dict | None = None):
    headers = {"Authorization": f"Basic {AUTH}", "Content-Type": "application/json"}
    data = json.dumps(body).encode() if body is not None else None
    with urlopen(Request(url, data=data, headers=headers, method=method), timeout=10) as result:
        return json.load(result)


if __name__ == "__main__":
    settings = {"isEnabled": True, "timeSelectionEnabled": True, "annotationsEnabled": False}
    try:
        existing = request("GET", URL)
    except HTTPError as error:
        if error.code != 404:
            raise
        request("POST", URL, {"accessToken": TOKEN, **settings})
    else:
        if existing["accessToken"] != TOKEN:
            raise SystemExit("Grafana already has a different external link for this dashboard.")
        request("PATCH", URL + existing["uid"], settings)
    print(f"Dashboard enabled at /public-dashboards/{TOKEN}")
