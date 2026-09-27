FROM alpine:3.23

ARG WORDPRESS_VERSION=7.1.1
ENV WORDPRESS_VERSION=${WORDPRESS_VERSION}

RUN apk add --no-cache \
        bash ca-certificates wget mariadb-client \
        php84 php84-fpm php84-mysqli php84-gd php84-curl \
        php84-mbstring php84-xml php84-zip php84-phar \
        php84-openssl php84-fileinfo php84-dom php84-simplexml \
        php84-session php84-iconv \
    && adduser -S -D -H -u 33 -G www-data www-data

RUN wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp \
    && chmod +x /usr/local/bin/wp \
    && mkdir -p /var/www/html \
    && wget -q "https://wordpress.org/wordpress-${WORDPRESS_VERSION}.tar.gz" -O /tmp/wordpress.tar.gz \
    && tar -xzf /tmp/wordpress.tar.gz -C /var/www/html \
    && rm /tmp/wordpress.tar.gz \
    && chown -R www-data:www-data /var/www/html/wordpress

EXPOSE 9000

COPY ./wpscript.sh /usr/local/bin/wpscript.sh
RUN chmod +x /usr/local/bin/wpscript.sh

COPY ./www.conf /etc/php84/php-fpm.d/www.conf

WORKDIR /var/www/html/wordpress

ENTRYPOINT ["bash", "/usr/local/bin/wpscript.sh"]
