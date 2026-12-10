# syntax=docker/dockerfile:1.7
FROM --platform=$BUILDPLATFORM busybox:stable-musl@sha256:3c6ae8008e2c2eedd141725c30b20d9c36b026eb796688f88205845ef17aa213 AS build-wp
ARG WP_GIT_REF
ADD https://github.com/WordPress/WordPress.git#${WP_GIT_REF} /wp
RUN rm -rf /wp/wp-content/* && install -d -m 0777 -o 1000 -g 1000 /wp/wp-content/mu-plugins
COPY extra/ /wp/

FROM --platform=$BUILDPLATFORM busybox:stable-musl@sha256:3c6ae8008e2c2eedd141725c30b20d9c36b026eb796688f88205845ef17aa213 AS build-wptl
ARG WP_TESTS_REF
ADD https://github.com/WordPress/wordpress-develop.git#${WP_TESTS_REF}:/tests/phpunit/includes/ /wordpress-tests-lib/includes
ADD https://github.com/WordPress/wordpress-develop.git#${WP_TESTS_REF}:/tests/phpunit/data/ /wordpress-tests-lib/data
RUN \
    if [ -z "${WP_TESTS_REF}" ] || [ 'trunk' = "${WP_TESTS_REF}" ]; then \
        SUBDIR="refs/heads/trunk"; \
    else \
        SUBDIR="refs/tags/${WP_TESTS_REF}"; \
    fi && \
    wget -qO- "https://raw.githubusercontent.com/WordPress/wordpress-develop/${SUBDIR}/wp-tests-config-sample.php" | \
        sed \
            "s/youremptytestdbnamehere/wordpress_test/; s/yourusernamehere/wordpress/; s/yourpasswordhere/wordpress/; s/localhost/database/; s:dirname( __FILE__ ) . '/src/':'/wp/':" \
        > /wordpress-tests-lib/wp-tests-config.php

FROM ghcr.io/automattic/vip-container-images/helpers:v1@sha256:bf4154e8c8a6ac1bc903d6b6241684c757b40d8fe2b6dc5bacd0cdd3a0849e7f AS helpers
FROM busybox:stable-musl@sha256:3c6ae8008e2c2eedd141725c30b20d9c36b026eb796688f88205845ef17aa213
ENV WP_TESTS_DIR=/wp/wp-content/wordpress-tests-lib
COPY --from=build-wp --link /wp /wp
COPY --from=build-wptl /wordpress-tests-lib /wp/wp-content/wordpress-tests-lib
COPY --link dev-tools /dev-tools
COPY --link dev-tools /dev-tools-orig
COPY --link scripts /scripts
COPY --from=helpers /rsync /usr/bin/rsync
