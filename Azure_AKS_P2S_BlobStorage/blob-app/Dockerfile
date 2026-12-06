FROM python:3.12-slim

WORKDIR /app
RUN pip install --no-cache-dir azure-identity==1.25.1 azure-storage-blob==12.25.1 flask==3.1.2 gunicorn==23.0.0
COPY app.py .
USER 10001:10001
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
