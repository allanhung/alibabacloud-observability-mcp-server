FROM python:3.11-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

RUN apt-get update && apt-get install -y --no-install-recommends curl git && rm -rf /var/lib/apt/lists/*

# Copy only dependency definition file first
COPY pyproject.toml ./

# Create minimal package structure and temporary README for dependency installation
# hatchling needs README.md during build, so we create a temporary one
RUN mkdir -p src/mcp_server_aliyun_observability && \
    touch src/mcp_server_aliyun_observability/__init__.py && \
    echo "# Temporary README" > README.md

# Upgrade pip and install build dependencies first
RUN pip install --upgrade pip && pip install hatchling wheel setuptools

# Install dependencies from pyproject.toml
RUN pip install .

# Remove temporary source code
RUN rm -rf src/

# Copy actual source code
COPY README.md LICENSE* ./
COPY src/ ./src/
COPY libs/ ./libs/

# Reinstall package with actual source code
RUN pip install --force-reinstall --no-deps .

# sse port
EXPOSE 8000

ENTRYPOINT ["python", "-m", "mcp_server_aliyun_observability"]
CMD ["--transport", "sse", "--transport-port", "8000", "--host", "0.0.0.0"]
