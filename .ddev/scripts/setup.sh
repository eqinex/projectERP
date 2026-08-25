#!/bin/bash
# Выполняется после `ddev start` (hook post-start) внутри web-контейнера.
# Только подготовка окружения: composer install и миграции запускаются вручную.
set -u
cd /var/www/html

green() { printf '\033[0;32m%s\033[0m\n' "$*"; }

# 1. parameters.yml для DDEV (db/db/db@db, mailpit, rabbitmq)
if [ ! -f app/config/parameters.yml ]; then
  cp .ddev/parameters.ddev.yml app/config/parameters.yml
  green "==> создан app/config/parameters.yml (из .ddev/parameters.ddev.yml)"
fi

# 2. каталоги, в которые пишет приложение
mkdir -p var/cache var/logs var/sessions \
         var/project_files var/purchase_files var/document_files \
         var/technical_map_files var/engineering_document_files \
         var/programming_document_files \
         web/user_images

if [ ! -f vendor/autoload.php ]; then
  green "==> зависимости не установлены. Внутри контейнера (ddev ssh):"
  green "    composer install"
  green "    php bin/console d:m:m"
fi
