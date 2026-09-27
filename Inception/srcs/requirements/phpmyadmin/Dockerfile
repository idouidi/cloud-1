FROM alpine:3.23

ARG PHPMYADMIN_VERSION=5.2.3

RUN apk add --no-cache \
		apache2 ca-certificates wget \
		php84 php84-apache2 php84-curl php84-gd \
		php84-mbstring php84-mysqli php84-xml php84-zip \
		php84-session php84-openssl php84-fileinfo \
		php84-dom php84-simplexml php84-iconv

RUN wget "https://files.phpmyadmin.net/phpMyAdmin/${PHPMYADMIN_VERSION}/phpMyAdmin-${PHPMYADMIN_VERSION}-all-languages.tar.gz" -O /tmp/phpmyadmin.tar.gz \
	&& tar -xzf /tmp/phpmyadmin.tar.gz -C /var/www/localhost/htdocs \
	&& mv "/var/www/localhost/htdocs/phpMyAdmin-${PHPMYADMIN_VERSION}-all-languages" /var/www/localhost/htdocs/phpmyadmin \
	&& rm /tmp/phpmyadmin.tar.gz

COPY ./config.inc.php /var/www/localhost/htdocs/phpmyadmin/config.inc.php

RUN mkdir -p /var/www/localhost/htdocs/phpmyadmin/tmp \
	&& chown -R apache:apache /var/www/localhost/htdocs/phpmyadmin \
	&& chmod 755 /var/www/localhost/htdocs/phpmyadmin/tmp \
	&& echo "ServerName localhost" >> /etc/apache2/httpd.conf

EXPOSE 80

ENTRYPOINT ["/usr/sbin/httpd", "-D", "FOREGROUND"]
