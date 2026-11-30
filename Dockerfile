FROM python:3.11-slim

WORKDIR /app

ENV UV_HTTP_TIMEOUT=300 \
    PIP_DEFAULT_TIMEOUT=300 \
    PATH="/app/.venv/bin:$PATH"

COPY pyproject.toml uv.lock ./
RUN pip install --no-cache-dir uv \
 && uv sync --frozen --no-dev --no-install-project --no-cache
RUN python -m spacy download en_core_web_lg
RUN echo "enable_metrics=false" > /root/.guardrailsrc

COPY . .

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]