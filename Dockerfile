FROM node:22-alpine AS frontend
WORKDIR /frontend
COPY Frontend/package.json Frontend/package-lock.json ./
RUN npm ci
COPY Frontend/index.html Frontend/vite.config.js ./
COPY Frontend/src ./src
ENV VITE_BRAIN_BASE_URL=""
RUN npm run build

FROM python:3.11-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PUBLIC_DEMO=true \
    REPO_SESSIONS_DIR=/app/data/repo_sessions \
    ANONYMIZED_TELEMETRY=FALSE
WORKDIR /app
COPY ["The Brain/requirements.txt", "./requirements.txt"]
RUN pip install --no-cache-dir -r requirements.txt \
    && useradd --create-home exploar \
    && mkdir -p /app/data /app/Memory/chroma_db \
    && chown -R exploar:exploar /app/data /app/Memory
COPY ["The Brain/backend", "./backend"]
COPY Memory ./Memory
COPY Ingestor ./Ingestor
COPY Graph ./Graph
COPY --from=frontend /frontend/dist ./frontend_dist
USER exploar
EXPOSE 10000
CMD ["sh", "-c", "exec uvicorn backend.main:app --host 0.0.0.0 --port ${PORT:-10000}"]
