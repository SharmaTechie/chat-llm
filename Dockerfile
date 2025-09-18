FROM python:3.9-slim

# Prevents Python from writing .pyc files and ensures stdout/stderr are unbuffered
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# System deps for building some Python wheels (if needed) and sqlite runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    curl \
    ca-certificates \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

# Copy only requirements first for better caching
COPY requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

# Then copy the rest of the app
COPY . /app

# Ensure expected directories exist for persistence mounts
RUN mkdir -p /app/input_docs /app/db /app/logs

# Default port for Gradio apps
EXPOSE 8081

# Environment variable placeholder (override at runtime)
ENV OPENAI_API_KEY=""

# Default command
CMD ["python", "chat.py"]


