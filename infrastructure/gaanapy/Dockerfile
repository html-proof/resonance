# GaanaPy (https://github.com/ZingyTomato/GaanaPy), the catalogue provider.
#
# Built from a pinned commit instead of the upstream `:main` image so the API
# contract Resonance was written against (see docs/architecture.md) cannot
# change underneath it. Runs unmodified upstream code as a non-root user.
FROM python:3.13-slim AS source
ARG GAANAPY_REPO=https://github.com/ZingyTomato/GaanaPy.git
ARG GAANAPY_COMMIT=64bf3be068a7df2fce861a930fd6d8202da72449
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --filter=blob:none "$GAANAPY_REPO" /src \
    && git -C /src checkout --detach "$GAANAPY_COMMIT"

FROM python:3.13-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /GaanaPy
COPY --from=source /src/requirements.txt ./requirements.txt
# Test-only dependencies are not installed in the runtime image.
RUN grep -viE '^(pytest|pytest-asyncio)==' requirements.txt > requirements.runtime.txt \
    && pip install -r requirements.runtime.txt \
    && useradd --system --uid 10002 --no-create-home gaanapy
COPY --from=source /src/api ./api
COPY --from=source /src/app.py ./app.py
USER gaanapy
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=4).status == 200 else 1)"
CMD ["python", "-m", "uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log"]
