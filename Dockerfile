FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ app/

RUN useradd -m appuser
USER appuser

ENV APP_PORT=3000

HEALTHCHECK --interval=5s --timeout=2s --retries=5 CMD curl -f http://localhost:3000/healthz || exit 1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "3000"]