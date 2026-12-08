import json
from collections import deque
from datetime import datetime, timezone
from pathlib import Path
from threading import Lock
from time import monotonic


class UsageLimits:
    def __init__(self, daily_file: Path, per_minute: int, per_day: int):
        self.daily_file = daily_file
        self.per_minute = per_minute
        self.per_day = per_day
        self.lock = Lock()
        self.requests_by_ip: dict[str, deque[float]] = {}
        self.next_cleanup = 0.0
        self.daily_file.parent.mkdir(parents=True, exist_ok=True)
        try:
            self.daily = json.loads(self.daily_file.read_text())
        except FileNotFoundError:
            self.daily = {"date": "", "count": 0}

    def allow_message(self, ip: str) -> bool:
        with self.lock:
            now = monotonic()
            cutoff = now - 60
            if now >= self.next_cleanup:
                self.requests_by_ip = {
                    address: times for address, times in self.requests_by_ip.items()
                    if times and times[-1] > cutoff
                }
                self.next_cleanup = now + 60

            times = self.requests_by_ip.setdefault(ip, deque())
            while times and times[0] <= cutoff:
                times.popleft()
            if len(times) >= self.per_minute:
                return False
            times.append(now)
            return True

    def reserve_generation(self) -> bool:
        with self.lock:
            today = datetime.now(timezone.utc).date().isoformat()
            count = self.daily["count"] if self.daily["date"] == today else 0
            if count >= self.per_day:
                return False

            daily = {"date": today, "count": count + 1}
            temporary = self.daily_file.with_suffix(".tmp")
            temporary.write_text(json.dumps(daily) + "\n")
            temporary.replace(self.daily_file)
            self.daily = daily
            return True
