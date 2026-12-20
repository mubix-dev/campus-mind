FROM python:3.14-slim

WORKDIR /app

RUN pip install uv
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev

COPY . .

CMD exec .venv/bin/uvicorn main:app --host 0.0.0.0 --port ${PORT:-8000} --forwarded-allow-ips '*'
