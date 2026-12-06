from azure.core.exceptions import AzureError
from azure.identity import WorkloadIdentityCredential
from azure.storage.blob import BlobClient
from flask import Flask, Response

app = Flask(__name__)
blob = BlobClient(
    account_url="https://stp2slabaks01.blob.core.windows.net",
    container_name="appdata",
    blob_name="hello.txt",
    credential=WorkloadIdentityCredential(retry_total=0),
    retry_total=0,
    connection_timeout=3,
    read_timeout=5,
)


@app.get("/")
def index():
    try:
        content = blob.download_blob().readall().decode("utf-8")
    except (AzureError, UnicodeError):
        app.logger.exception("Failed to read appdata/hello.txt")
        return Response("Blob Storage unavailable\n", status=503, mimetype="text/plain")
    return Response(f"blob-app v1\n\n{content}", mimetype="text/plain")


@app.get("/healthz")
def health():
    return Response("ok\n", mimetype="text/plain")
