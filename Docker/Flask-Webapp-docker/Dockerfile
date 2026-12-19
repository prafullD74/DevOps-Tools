FROM python:3.12-alpine AS builder

WORKDIR /app

COPY requirements.txt /app/

RUN python -m venv /opt/venv && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

FROM python:3.12-alpine

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

COPY app.py .

RUN adduser -D appuser

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]