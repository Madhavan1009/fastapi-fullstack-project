FROM python:3.11-slim

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN pip install --no-cache-dir uv \
 && uv export --frozen --no-dev --no-hashes --no-emit-project -o requirements.lock \
 && pip install --no-cache-dir -r requirements.lock
RUN python -m spacy download en_core_web_lg
RUN echo "enable_metrics=false" > /root/.guardrailsrc

COPY . .

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
