FROM ubuntu:26.04

## install packages
RUN apt-get update -y && \
    apt-get install -yq software-properties-common wget curl && \
    curl -sSL https://packages.sury.org/php/README.txt > php_repo.sh  && \
    chmod +x php_repo.sh && \
    /bin/bash php_repo.sh

## separate layer
RUN DEBIAN_FRONTEND=noninteractive apt-get install -yq apt-utils git sudo mysql-client postgresql-client \
    php8.6 php8.6-fpm php8.6-common php8.6-xml php8.6-zip php8.6-mbstring php8.6-curl php8.6-mysql php8.6-pdo php8.6-xdebug \ 
    php8.6-msgpack php8.6-igbinary php8.6-memcached php8.6-pgsql php8.6-mongodb php8.6-redis && \
    apt-get clean && rm -rf /var/lib/apt/lists/* 

## set ubuntu user password
RUN echo "ubuntu:ubuntu" | chpasswd

## Create required dirs
RUN mkdir -p /run/php/ && mkdir /php_tools

## Configuration
COPY ./etc /etc

## PHP tools
COPY ./tools/* /php_tools
RUN chmod +x /php_tools/*.sh && /php_tools/install-php-tools.sh

WORKDIR /var/www/html

EXPOSE 9000

CMD ["/usr/sbin/php-fpm8.6","--nodaemonize","--fpm-config","/etc/php/8.6/fpm/php-fpm.conf"]
