FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1
RUN apt-get update && apt-get install -y --no-install-recommends python3 mysql-client ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /test
COPY database /test/database
COPY scripts /test/scripts
COPY tests/mysql/test_legal_snapshots.py /test/tests/mysql/test_legal_snapshots.py
COPY tests/ui_phase2b /test/tests/ui_phase2b
CMD ["bash","tests/ui_phase2b/start-container.sh"]
