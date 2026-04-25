FROM python:3.11-slim

WORKDIR /app
RUN pip install --no-cache-dir fastapi uvicorn pandas

COPY src/extractors/mock_api.py /app/mock_api.py

EXPOSE 8081
CMD ["uvicorn", "mock_api:app", "--host", "0.0.0.0", "--port", "8081"]
