# ==============================================
# STAGE 1: BUILD DEPENDENCIES
# ==============================================

FROM python:3.12-slim-bookworm AS builder

WORKDIR /build

COPY requirements.txt .

RUN pip install \
    --no-cache-dir \
    --prefix=/install \
    -r requirements.txt


# ==============================================
# STAGE 2: RUNTIME IMAGE
# ==============================================

FROM python:3.12-slim-bookworm

WORKDIR /app

# Install application dependencies
COPY --from=builder /install /usr/local

# Copy application source
COPY app/ ./app/

# Git commit metadata
ARG GIT_SHA=unknown
ENV GIT_SHA=${GIT_SHA}

# Application configuration
ENV PORT=8080
ENV LOG_FORMAT=json
ENV PYTHONUNBUFFERED=1

# Create non-root user
RUN useradd --create-home --uid 10001 appuser

USER appuser

EXPOSE 8080

# Application health check
HEALTHCHECK --interval=30s \
            --timeout=5s \
            --start-period=10s \
            --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3)"

# Start ShopNest
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]

