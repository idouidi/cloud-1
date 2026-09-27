FROM alpine:3.23

RUN apk add --no-cache bash mariadb mariadb-client

COPY ./conf/50-server.cnf /etc/my.cnf.d/z-server.cnf

RUN mkdir -p /var/run/mysqld /var/lib/mysql \
    && chown mysql:mysql /var/run/mysqld /var/lib/mysql

EXPOSE 3306

COPY ./dbscript.sh /usr/local/bin/dbscript.sh
RUN chmod +x /usr/local/bin/dbscript.sh

ENTRYPOINT ["bash", "/usr/local/bin/dbscript.sh"]
