# Course runner for docker-compose.yml: Python 3.11 + the course's pinned
# requirements, nothing else. The repo itself is bind-mounted at /app by
# compose, so edits on the host show up inside the container immediately.
FROM python:3.11-slim

# No .pyc files written into the bind mount; unbuffered logs for worker output.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Copy only requirements first so the install layer is cached across edits.
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
