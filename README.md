# Лабораторная работа 5. Docker Basics

## Цель работы

Создать Docker-образ с веб-сервером nginx, разместить внутри контейнера статическую HTML-страницу и запустить контейнер с пробросом наружного порта `54321`.

## Стенд

Используется виртуальная машина Ubuntu 24.04.2 LTS в VirtualBox.

| Узел         | Hostname |       IP | Назначение                                 |
| ------------ | -------- | -------: | ------------------------------------------ |
| Control node | control  | 10.0.2.3 | Машина, на которой устанавливается Docker, собирается образ и запускается контейнер |

## Используемые инструменты

* Ubuntu 24.04.2 LTS
* VirtualBox
* Docker
* nginx
* Bash
* Git / GitHub

## Структура проекта

```text
.
├── .gitignore
├── README.md
├── deploy.sh
├── nginx
│   ├── dockerfile
│   ├── index.html
│   └── nginx-conf
│       └── nginx.conf
└── screenshots
```

Файл `nginx/dockerfile` оставлен в нижнем регистре, как в задании. Поэтому в команде сборки используется параметр `-f ./nginx/dockerfile`, который явно указывает Docker путь к файлу сборки.

## Установка Docker

Docker устанавливается из стандартного репозитория Ubuntu:

```bash
sudo apt install docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $(whoami)
```

Проверка работы Docker:

```bash
sudo systemctl status docker
sudo docker run hello-world
```

## Статическая страница

Файл `nginx/index.html` содержит страницу, которую nginx отдает из контейнера:

```html
<!DOCTYPE html>
<html>
<head>
<title>DevOps Course 2024</title>
</head>
<body>
DevOps Course 2024!
</body>
</html>
```

## Конфигурация nginx

Файл `nginx/nginx-conf/nginx.conf` описывает default server на порту `80`:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /var/www/html;

    index index.html index.htm index.nginx-debian.html;

    server_name _;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

## Dockerfile

Файл `nginx/dockerfile` собирает образ на базе официального образа `nginx`, копирует HTML-страницу и конфигурацию nginx, затем проверяет корректность конфигурации:

```dockerfile
FROM nginx

ADD ./index.html /var/www/html/index.html
ADD ./nginx-conf/nginx.conf /etc/nginx/conf.d/default.conf

RUN /usr/sbin/nginx -t

STOPSIGNAL SIGTERM

CMD ["nginx", "-g", "daemon off;"]
```

## Скрипт запуска

Файл `deploy.sh` выполняет все действия из задания:

1. Останавливает и удаляет старый контейнер `nginx-cont`, если он уже существует.
2. Собирает образ `devops/nginx-server`.
3. Запускает контейнер `nginx-cont` с пробросом порта `54321:80`.
4. Проверяет контейнер через `docker ps -a`, `curl` и `docker logs`.

Запуск после обновления SSH-сессии и применения группы `docker`:

```bash
./deploy.sh
```

Если пользователь еще не применил группу `docker`, скрипт можно запустить через `sudo`:

```bash
sudo ./deploy.sh
```

## Проверка контейнера

После запуска контейнер должен отображаться в списке:

```bash
sudo docker ps -a
```

В колонке `PORTS` должен быть проброс:

```text
0.0.0.0:54321->80/tcp
```

Проверка ответа nginx:

```bash
curl 127.0.0.1:54321
```

Ожидаемый результат:

```html
<!DOCTYPE html>
<html>
<head>
<title>DevOps Course 2024</title>
</head>
<body>
DevOps Course 2024!
</body>
</html>
```

Проверка логов контейнера:

```bash
sudo docker logs -n 10 nginx-cont
```

В логах должен быть HTTP-запрос `GET / HTTP/1.1` со статусом `200`.

## Результат

Docker установлен и запущен на control-node. Образ `devops/nginx-server` успешно собирается из каталога `nginx`, контейнер `nginx-cont` запускается с пробросом порта `54321:80`, а nginx отдает статическую страницу `DevOps Course 2024!`.

Скрипт `deploy.sh` можно запускать повторно: старый контейнер удаляется, образ пересобирается, после чего создается новый работающий контейнер.

## Скриншоты

В каталог `screenshots/` добавляются скриншоты:

1. Структура проекта.
2. Проверка установленного Docker и статуса сервиса.
3. Успешный запуск `hello-world`.
4. Файлы `index.html`, `nginx.conf` и `dockerfile`.
5. Содержимое `deploy.sh`.
6. Основной запуск `deploy.sh` со сборкой образа и запуском контейнера.
7. Проверка контейнера через `docker ps`, `curl` и `docker logs`.
