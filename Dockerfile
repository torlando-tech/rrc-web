# Build frontend
FROM node:22-alpine AS frontend-builder

WORKDIR /build/svelte-frontend

# Copy frontend source
COPY svelte-frontend/package*.json ./
RUN npm ci

COPY svelte-frontend/ ./

# Vite outputs to ../rrc_web/static-svelte (relative to svelte-frontend)
RUN npm run build

# Python runtime
FROM python:3.12-slim

WORKDIR /app

# Install build dependencies for rns package (requires gcc for cryptography)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libffi-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy Python package
COPY pyproject.toml ./
COPY rrc_web/ ./rrc_web/

# Copy built frontend to static-svelte directory (overwrite with fresh build)
COPY --from=frontend-builder /build/rrc_web/static-svelte/ ./rrc_web/static-svelte/

# Install the package
RUN pip install --no-cache-dir .

# Create config directory
RUN mkdir -p /config

# Environment variables
ENV RRC_LOG_LEVEL=INFO
ENV RRC_WEB_PORT=8080

EXPOSE 8080

# Run the application
CMD ["rrc-web"]
