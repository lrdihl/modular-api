FROM ruby:4.0.1-alpine3.23 AS base


ENV USER=app
ENV GROUP=app
ENV UID=1000
ENV GID=1000
ENV HOME=/app
ENV RUBY_YJIT_ENABLE=1

ARG RAILS_ENV="development"


# Root phase
RUN apk add --no-cache \
    build-base \
    libc6-compat \
    nodejs \
    yarn \
    postgresql-dev \
    tzdata \
    yaml-dev \
    && ln -f -s /usr/share/zoneinfo/Brazil/East /etc/localtime \
    && addgroup -S $GROUP --gid $GID \
    && adduser -S $USER --uid $UID -G $GROUP --home $HOME

USER $USER
WORKDIR $HOME

# To build gems first (docker caching)
COPY --chown=$USER:$GROUP .ruby-* Gemfile* package* yarn* ./


RUN gem install bundler -v "$(grep -A 1 "BUNDLED WITH" Gemfile.lock | tail -n 1)" \
    && bundle config set --local jobs 5 \
    && bundle config set --local retry 5 \
    && bundle install \
    && yarn

# Copy App
COPY --chown=$USER:$GROUP . .

# Expose Config
EXPOSE 3000 28080
ENTRYPOINT ["app/docker/docker-entrypoint.sh"]

# # Rails app lives here
# WORKDIR /rails

# # Install base packages
# RUN apt-get update -qq && \
#     apt-get install --no-install-recommends -y curl libjemalloc2 libvips postgresql-client && \
#     rm -rf /var/lib/apt/lists /var/cache/apt/archives

# # Set production environment
# ENV RAILS_ENV="development" \
#     BUNDLE_DEPLOYMENT="1" \
#     BUNDLE_PATH="/usr/local/bundle" \
#     BUNDLE_WITHOUT="development"

# # Throw-away build stage to reduce size of final image
# FROM base AS build

# # Install packages needed to build gems
# RUN apt-get update -qq && \
#     apt-get install --no-install-recommends -y build-essential git libpq-dev libyaml-dev pkg-config && \
#     rm -rf /var/lib/apt/lists /var/cache/apt/archives

# # Install application gems
# COPY Gemfile Gemfile.lock ./
# RUN bundle install && \
#     rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
#     bundle exec bootsnap precompile --gemfile

# # Copy application code
# COPY . .

# # Precompile bootsnap code for faster boot times
# RUN bundle exec bootsnap precompile app/ lib/


# # Final stage for app image
# FROM base

# # Copy built artifacts: gems, application
# COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
# COPY --from=build /rails /rails

# # Run and own only the runtime files as a non-root user for security
# RUN groupadd --system --gid 1000 rails && \
#     useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash && \
#     chown -R rails:rails db log storage tmp
# USER 1000:1000

# # Entrypoint prepares the database.
# ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# # Start server via Thruster by default, this can be overwritten at runtime
# EXPOSE 80
# CMD ["./bin/thrust", "./bin/rails", "server"]
