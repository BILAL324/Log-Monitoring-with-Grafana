#!/bin/bash

docker run --rm \
  -v certbot-webroot:/var/www/certbot \
  -v "$(pwd)/certs:/etc/letsencrypt" \
  certbot/certbot renew --webroot -w /var/www/certbot

docker exec monitoring-proxy nginx -s reload
