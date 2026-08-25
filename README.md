
Быстрый старт через DDEV (рекомендуется)
=============================================

Требуется только Docker и [DDEV](https://ddev.readthedocs.io/en/stable/users/install/ddev-installation/).

```
ddev start
```

Поднимаются контейнеры: nginx + PHP 7.2, MySQL 5.7, RabbitMQ, Mailpit. Хук `post-start`
(`.ddev/scripts/setup.sh`) только создаёт `app/config/parameters.yml` из
`.ddev/parameters.ddev.yml` и каталоги для записи — зависимости и схему БД ставим руками.

Развёртывание с нуля, по шагам:

```
ddev start                                       # 1. контейнеры
ddev ssh                                         # дальше всё внутри контейнера

composer install                                 # 2. зависимости
php bin/console d:m:m                            # 3. схема БД (152 миграции)
php bin/console fos:user:create --super-admin    # 4. пользователь: логин, e-mail, пароль
```

5. Пользователю обязательно нужен отдел (Team) — иначе главная падает с 500:
   `DashboardController` вызывает `$this->getUser()->getTeam()->getAllTeamMembers()`.

   Через админку: https://olymp.ddev.site/admin -> **Team -> Отделы -> «Добавить новый»**
   (Заголовок + Код), затем **Пользователи** -> свой пользователь -> поле **Team** -> сохранить.

   Либо двумя командами (подставьте свой логин вместо `admin`):

```
ddev console doctrine:query:sql "insert into team (title, code, last_purchase_id, purchases_team, financial_team, production_team, needs_task_approve, needs_team_leader_notification, needs_result_approve, include_submission_teams, department, type) values ('Администраторы', 'ADM', 0, 0, 0, 0, 0, 0, 0, 0, 0, 'not_defined')"
ddev console doctrine:query:sql "update fos_user_user set team_id = (select id from team order by id limit 1) where username = 'admin'"
```

6. Войти на https://olymp.ddev.site/login — **именно `/login`**, а не `/admin/login`:
   роут `/admin/login` в `routing.yml` не объявлен и зацикливается сам на себя (302 -> 302).
   После входа админка открывается по https://olymp.ddev.site/admin.

Что получается после старта:

| Что | Адрес / доступ |
|---|---|
| Сайт | https://olymp.ddev.site |
| Вход | https://olymp.ddev.site/login |
| Админка Sonata | https://olymp.ddev.site/admin |
| Dev-окружение с профайлером | https://olymp.ddev.site/app_dev.php |
| Почта (Mailpit) | `ddev launch -m` |
| RabbitMQ management | https://olymp.ddev.site:15673 (guest/guest) |
| MySQL снаружи | host `127.0.0.1`, порт — смотрим в `ddev describe`; база/логин/пароль — `db`/`db`/`db` (или `root`/`root`) |

Подключение к БД из PHPStorm: **Database -> + -> Data Source -> MySQL**, host `127.0.0.1`,
database `db`, user `db`, password `db`. **Порт смотрим в `ddev describe`** — в строке `db`
вида `db:3306 -> 127.0.0.1:<порт>`. В `.ddev/config.yaml` он закреплён параметром `host_db_port`,
чтобы не менялся при рестартах, но проверять всё равно надёжнее командой.

Полезные команды:

```
ddev console <команда>          # обёртка над bin/console, напр. ddev console cache:clear
ddev console fos:user:create --super-admin
ddev rabbit-consumer            # consumer очереди notification_create
ddev composer install
ddev mysql                      # клиент MySQL
ddev import-db --file=dump.sql  # залить дамп БД
ddev ssh                        # шелл внутри web-контейнера
ddev logs -f                    # логи nginx/php
ddev xdebug on                  # включить Xdebug
ddev stop / ddev poweroff       # остановить
ddev delete -O                  # снести контейнеры и БД (файлы проекта остаются)
```

Параметры подключения для DDEV лежат в `.ddev/parameters.ddev.yml` и копируются в
`app/config/parameters.yml` при первом старте (сам `parameters.yml` в git не попадает).
Если нужно поменять доступы — правьте `app/config/parameters.yml`.

Ниже — ручная установка без Docker.


Инструкция по развертыванию в Linux
=============================================

1. Установить MySQL для хранения данных сайта. Открыть консоль, ввести команду:
>sudo apt-get install mysql-server
2. Установить PHP, ввести команду:
>sudo apt-get install php-fpm php-mysql
3. Установить необходимые для работы Symfony пакеты PHP:
>sudo apt-get install php-bcmath
>sudo apt-get install php-xml 
>sudo apt-get install php-mbstring 
4. Установить компосер и написать:
>composer install
5. Указать pdo_mysql в качестве параметра для database_driver.
   database_host и database_port оставляем без изменений. 
   database_name: olymp
   database_user можно оставить root или указать свой.
   Обязательно указываем пароль в параметре database_password.
   Все последующие поля до завершения работы композера можно оставить 
   пустыми (будут приняты стандартные значения).
6. Проверить права доступа на запуск скриптов из папки bin/console, 
   если текущий пользователь не может их запускать, сделать их 
   возможными для запуска:
>(находясь в папке bin)chmod 0755 ./console 
7. Создать схему БД:
>php bin/console doctrine:database:create
8. Сгенерировать сущности в БД:
>php bin/console doctrine:migrations:migrate
9. Запустить сервер:
>php bin/console server:start -d web
10. Создать пользователя-суперадмина для работы с Олимпом:
>php bin/console fos:user:create --super-admin
11. Залогиниться в админку Олимп (стандартный адрес: 127.0.0.1:8000/admin) и настроить рабочую группу пользователя.
    Для этого нужно в левом меню выбрать элемент Team -> Отделы. На открывшейся странице кликнуть по кнопке "Добавить новый". На новой странице указать Заголовок (название группы) и Код (произвольное число). После заполнения нажать кнопку "Создать и добавить новый". Затем, в левом меню перейти во вкладку пользователи. Выбрать своего пользователя, щелкнув по его имени. В поле Team в конце страницы указать группу.  
    
Установка завершена, можно работать с системой.
 
Инструкция по просмотру mail сообщений в Linux
=============================================
1. Установить postfix:
>sudo apt-get install postfix

При установке выбрать Internet site, в поле System mail name пишем smtp.yandex.ru.
2. Открываем в любом редакторе (nano, gedit) файл конфигурации postfix'a:
>sudo gedit /etc/postfix/main.cf

Проверяем следущие строки:

myhostname = smtp.yandex.ru

mydestination = $myhostname, 127.0.0.1, smtp.yandex.ru, localhost.yandex.ru, localhost

В mynetworks дописываем 192.168.0.0/22 (Если у вас до этого все хорошо, можете пропустить этот пункт)

Инструкция по возвращению потерявшихся заявок
=============================================
1. Для нахождения ВСЕХ потерявшихся заявок выполните команду:
>php bin/console olymp:request:actualize

2. Команда на вход принимает параметр - сколько заявок обработать, пример:
>php bin/console olymp:request:actualize 3 // Найдет и вернет первые 3 заявки

3. Все найденные заявки будут "На исправлении".

Инструкция по созданию запланированных задач
=============================================
1. Для создания запланированных на сегодня зачач выполните команду:
>php bin/console olymp:scheduler:create'

2. Все запланированные на сегодня задачи будут созданы.


Что пришлось поправить в проекте ради запуска в контейнере
=============================================

1. **Composer 2.** Packagist больше не отдаёт метаданные Composer 1, а старый lock под Composer 2 не ставится:
   `ocramius/package-versions` заменён на форк `composer/package-versions-deprecated`, а из require-dev
   убран `symfony/web-server-bundle ^4.1` — он конфликтует с `symfony/symfony 3.4`, который его replace'ит.

2. **`web/app_dev.php`.** Проверка «только 127.0.0.1» давала 403 из-за заголовков traefik-роутера;
   добавлено исключение для `IS_DDEV_PROJECT`.

3. **`app/config/config.yml` + `parameters.yml.dist`.** Добавлен `mailer_port`, иначе почта уходила
   на порт 25 мимо Mailpit (он слушает 1025).

4. **`app/autoload.php`: `Locale::setDefaultFallback(null)`.** Symfony 3.4 Intl несовместим с ICU >= 64
   (в контейнере ICU 76): `locale_parse('root')` возвращает `[]`, из-за чего `Locale::getFallback()`
   зацикливается (`'en' -> 'root' -> false -> 'en_US' -> 'en' -> ...`), а `BundleEntryReader` копит массив,
   пока не съест `memory_limit` — 1 ГБ на запрос. Симптом: страницы админки с полями стран/языков/валют
   (`/admin/app/user/1/edit`) висят, PHP-FPM остаётся без свободных воркеров и весь сайт перестаёт отвечать.
   Отключение fallback-цепочки решает проблему: данные локали в `symfony/intl` полные (253 страны,
   533 языка, 267 валют с русскими названиями).
