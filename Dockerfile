# syntax=docker/dockerfile:1

FROM python:3.12-slim-bookworm AS build
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never
WORKDIR /app
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --frozen --no-dev --no-install-project
COPY src ./src
RUN uv sync --frozen --no-dev --no-editable

FROM python:3.12-slim-bookworm
# percona-toolkit provides pt-online-schema-change; mariadb-client is kept for ad hoc checks.
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates mariadb-client percona-toolkit \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 10001 migrate
COPY --from=build /app/.venv /app/.venv
# The commit the image was built from. The image has no .git folder, so the governance
# rule clean-checkout trusts this value instead; CI sets it from github.sha.
ARG SCHEMA_MIGRATE_BUILD_SHA=""
ENV PATH="/app/.venv/bin:${PATH}" SCHEMA_MIGRATE_ROOT=/workspace \
    SCHEMA_MIGRATE_BUILD_SHA=${SCHEMA_MIGRATE_BUILD_SHA}
WORKDIR /workspace
COPY --chown=migrate:migrate config ./config
COPY --chown=migrate:migrate migrations ./migrations
RUN chown migrate:migrate /workspace
USER migrate
ENTRYPOINT ["schema-migrate"]
CMD ["--help"]
