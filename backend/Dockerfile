# syntax=docker/dockerfile:1

ARG ELIXIR_VERSION=1.16.2
ARG ALPINE_VERSION=3.19

FROM elixir:${ELIXIR_VERSION}-alpine AS build

WORKDIR /app

RUN apk add --no-cache build-base git curl

ARG SECRET_KEY_BASE=dummy_secret
ARG ENCRYPTION_SECRET=d41d8cd98f00b204e9800998ecf8427e
ENV SECRET_KEY_BASE=${SECRET_KEY_BASE}
ENV ENCRYPTION_SECRET=${ENCRYPTION_SECRET}

RUN mix local.hex --force && mix local.rebar --force

ENV MIX_ENV=prod

COPY mix.exs mix.lock ./
COPY config ./config

RUN mix deps.get --only prod

COPY lib ./lib
COPY priv ./priv

RUN mix compile
RUN mix release

FROM alpine:${ALPINE_VERSION} AS runner

RUN apk add --no-cache openssl ncurses-libs libstdc++ ca-certificates

WORKDIR /app

ENV MIX_ENV=prod \
    PHX_SERVER=true \
    REPLACE_OS_VARS=true

COPY --from=build /app/_build/prod/rel/whatsapp_backend ./release

EXPOSE 4000

ENTRYPOINT ["./release/bin/whatsapp_backend"]
CMD ["start"]
