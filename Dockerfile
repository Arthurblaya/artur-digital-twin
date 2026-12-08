FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && useradd --create-home app \
    && mkdir /app/data \
    && chown app:app /app/data

COPY app.py limits.py scope.py traffic.py config.toml profile.md ui.css ./
USER app
EXPOSE 7860

ENTRYPOINT ["python", "app.py"]
