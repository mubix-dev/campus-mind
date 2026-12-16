FROM python:3.14-slim

WORKDIR /app

# 1. Install the packages (the same versions as uv.lock)
RUN pip install uv
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev

# 2. Copy the code and the ML model
COPY . .

# 3. Start the server. Render sets PORT; on your laptop it is 8000.
#    --forwarded-allow-ips lets the login rate limiter see each user's real IP on Render.
CMD exec .venv/bin/uvicorn main:app --host 0.0.0.0 --port ${PORT:-8000} --forwarded-allow-ips '*'
