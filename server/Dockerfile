# Build from the server directory. Postgres is a separate Railway service.
# Set DATABASE_URL on this service to that database URL. Do not give it to the phone app.
FROM dart:3.8.1 AS build

WORKDIR /app
COPY pubspec.yaml analysis_options.yaml ./
COPY lib lib
COPY routes routes
RUN dart pub get
RUN dart pub global activate dart_frog_cli
ENV PATH="/root/.pub-cache/bin:${PATH}"
RUN dart_frog build
RUN mkdir -p bin && dart compile exe build/bin/server.dart -o bin/server

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/bin/server /app/bin/server
ENV PORT=8080
EXPOSE 8080
CMD ["/app/bin/server"]
