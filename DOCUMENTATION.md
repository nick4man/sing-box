# sing-box - Документация проекта

## Обзор

**sing-box** - это универсальная платформа для прокси-серверов, написанная на Go. Проект предоставляет гибкую и мощную систему для настройки различных типов прокси-соединений, маршрутизации трафика и управления сетевыми настройками.

## Основные возможности

- **Множество протоколов**: Поддержка Shadowsocks, Trojan, VMess, VLESS, Hysteria, TUIC и других
- **Гибкая маршрутизация**: Настройка правил маршрутизации на основе IP, доменов и геолокации
- **DNS-система**: Продвинутая настройка DNS с поддержкой различных серверов и правил
- **TUN/TAP интерфейсы**: Поддержка системных сетевых интерфейсов
- **Кроссплатформенность**: Работает на Windows, macOS, Linux, Android и iOS
- **Контейнеризация**: Поддержка Docker для легкого развертывания

## Структура проекта

```
sing-box/
├── cmd/                    # Основные команды и точка входа
├── common/                 # Общие утилиты и функции
├── constant/               # Константы и определения
├── transport/              # Транспортные протоколы
├── protocol/               # Прокси-протоколы
├── service/                # Сервисы (DERP, Resolved, SSM API)
├── route/                  # Система маршрутизации
├── dns/                    # DNS-система
├── log/                    # Система логирования
├── option/                 # Опции конфигурации
├── adapter/                # Адаптеры для различных протоколов
├── clients/                # Клиентские приложения
├── experimental/           # Экспериментальные функции
├── docs/                   # Документация
└── test/                   # Тесты
```

## Установка

### Пакетные менеджеры
```bash
# Arch Linux
sudo pacman -S sing-box

# Ubuntu/Debian
sudo apt install sing-box

# macOS
brew install sing-box
```

### Docker
```bash
docker run -d --name sing-box \
  -v /path/to/config:/etc/sing-box \
  -p 1080:1080 \
  gzxhwq/sing-box:latest
```

### Сборка из исходников
```bash
git clone https://github.com/SagerNet/sing-box.git
cd sing-box
make build
```

## Быстрый старт

### 1. Создание конфигурации

Создайте файл `config.json`:

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "mixed",
      "tag": "mixed-in",
      "listen": "::",
      "listen_port": 1080
    }
  ],
  "outbounds": [
    {
      "type": "direct",
      "tag": "direct"
    }
  ]
}
```

### 2. Запуск

```bash
sing-box run -c config.json
```

## Конфигурация

### Основные секции

- **`log`** - Настройка логирования
- **`dns`** - Конфигурация DNS-системы
- **`route`** - Правила маршрутизации
- **`inbounds`** - Входящие соединения
- **`outbounds`** - Исходящие соединения
- **`services`** - Дополнительные сервисы

### Примеры конфигураций

#### Shadowsocks сервер
```json
{
  "inbounds": [
    {
      "type": "shadowsocks",
      "tag": "ss-in",
      "listen": "::",
      "listen_port": 8388,
      "method": "aes-256-gcm",
      "password": "your-password"
    }
  ]
}
```

#### VMess клиент
```json
{
  "outbounds": [
    {
      "type": "vmess",
      "tag": "vmess-out",
      "server": "your-server.com",
      "server_port": 443,
      "uuid": "your-uuid",
      "security": "auto",
      "transport": {
        "type": "ws",
        "path": "/path"
      }
    }
  ]
}
```

## Поддерживаемые протоколы

### Входящие соединения (Inbounds)
- **Direct** - Прямое соединение
- **Mixed** - Смешанный тип (SOCKS + HTTP)
- **SOCKS** - SOCKS5 прокси
- **HTTP** - HTTP прокси
- **Shadowsocks** - Shadowsocks сервер
- **VMess** - VMess сервер
- **Trojan** - Trojan сервер
- **Naive** - Naive прокси
- **Hysteria** - Hysteria сервер
- **ShadowTLS** - ShadowTLS сервер
- **VLESS** - VLESS сервер
- **TUIC** - TUIC сервер
- **Hysteria2** - Hysteria2 сервер
- **TUN** - TUN интерфейс

### Исходящие соединения (Outbounds)
- **Direct** - Прямое соединение
- **Block** - Блокировка трафика
- **SOCKS** - SOCKS5 клиент
- **HTTP** - HTTP клиент
- **Shadowsocks** - Shadowsocks клиент
- **VMess** - VMess клиент
- **Trojan** - Trojan клиент
- **WireGuard** - WireGuard VPN
- **Hysteria** - Hysteria клиент
- **ShadowTLS** - ShadowTLS клиент
- **VLESS** - VLESS клиент
- **TUIC** - TUIC клиент
- **Hysteria2** - Hysteria2 клиент
- **Tor** - Tor сеть
- **SSH** - SSH туннель
- **DNS** - DNS запросы
- **Selector** - Выбор исходящего соединения
- **URLTest** - Тестирование соединений

## DNS система

### Поддерживаемые DNS серверы
- **Local** - Локальный DNS
- **TCP** - TCP DNS
- **UDP** - UDP DNS
- **TLS** - DNS over TLS
- **QUIC** - DNS over QUIC
- **HTTPS** - DNS over HTTPS
- **HTTP3** - DNS over HTTP/3
- **FakeIP** - FakeIP DNS
- **Tailscale** - Tailscale DNS

### DNS правила
```json
{
  "dns": {
    "rules": [
      {
        "domain": ["geosite:category-ads-all"],
        "server": "block"
      },
      {
        "domain": ["geosite:cn"],
        "server": "cn-dns"
      }
    ]
  }
}
```

## Маршрутизация

### Гео-базы данных
- **GeoIP** - База данных IP-адресов по странам
- **GeoSite** - База данных доменов по категориям

### Правила маршрутизации
```json
{
  "route": {
    "rules": [
      {
        "domain": ["geosite:category-ads-all"],
        "outbound": "block"
      },
      {
        "ip_cidr": ["geoip:cn"],
        "outbound": "direct"
      }
    ]
  }
}
```

## Клиентские приложения

### Android
- **SFA (sing-box for Android)** - Официальный Android клиент
- Поддержка TUN режима
- Интеграция с системными VPN API

### Apple платформы
- **SFM (sing-box for macOS)** - Официальный macOS клиент
- Поддержка Network Extension
- Интеграция с системными настройками

### Общие клиенты
- **Clash** - Поддержка через Clash API
- **V2Ray** - Поддержка через V2Ray API

## Экспериментальные функции

- **Cache File** - Кэширование файлов
- **Clash API** - API совместимый с Clash
- **V2Ray API** - API совместимый с V2Ray

## Логирование

### Уровни логирования
- `trace` - Детальная отладка
- `debug` - Отладочная информация
- `info` - Общая информация
- `warn` - Предупреждения
- `error` - Ошибки

### Пример конфигурации
```json
{
  "log": {
    "level": "info",
    "output": "/var/log/sing-box.log",
    "timestamp": true
  }
}
```

## Безопасность

### TLS настройки
```json
{
  "tls": {
    "enabled": true,
    "server_name": "example.com",
    "alpn": ["h2", "http/1.1"],
    "certificate_path": "/path/to/cert.pem",
    "key_path": "/path/to/key.pem"
  }
}
```

### Сертификаты
- Поддержка Let's Encrypt
- DNS01 challenge для автоматического получения сертификатов
- Управление сертификатами через API

## Производительность

### Оптимизации
- **Multiplex** - Многопоточная обработка соединений
- **TCP Brutal** - Агрессивная настройка TCP
- **UDP over TCP** - Туннелирование UDP через TCP

### Мониторинг
- Метрики производительности
- Статистика соединений
- Мониторинг ресурсов

## Разработка

### Требования
- Go 1.21+
- Git
- Make

### Сборка
```bash
# Полная сборка
make build

# Только бинарный файл
go build -o sing-box ./cmd/sing-box

# Сборка для других платформ
make build-all
```

### Тестирование
```bash
# Запуск всех тестов
make test

# Запуск конкретного теста
go test ./route

# Тестирование с покрытием
make test-coverage
```

### Линтинг
```bash
# Проверка кода
make lint

# Исправление автоматически исправимых проблем
make lint-fix
```

## Поддержка

### Сообщество
- **GitHub Issues**: [github.com/SagerNet/sing-box/issues](https://github.com/SagerNet/sing-box/issues)
- **Discussions**: [github.com/SagerNet/sing-box/discussions](https://github.com/SagerNet/sing-box/discussions)
- **Telegram**: [@SagerNet](https://t.me/SagerNet)

### Документация
- **Онлайн документация**: [sing-box.sagernet.org](https://sing-box.sagernet.org)
- **GitHub Wiki**: [github.com/SagerNet/sing-box/wiki](https://github.com/SagerNet/sing-box/wiki)

### Примеры
- **Конфигурации**: [github.com/SagerNet/sing-box-examples](https://github.com/SagerNet/sing-box-examples)
- **Скрипты**: [github.com/SagerNet/sing-box-scripts](https://github.com/SagerNet/sing-box-scripts)

## Лицензия

Проект распространяется под лицензией GNU General Public License v3.0.

```
Copyright (C) 2022 by nekohasekai <contact-sagernet@sekai.icu>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.
```

## Вклад в проект

Мы приветствуем вклад в развитие проекта! Пожалуйста, ознакомьтесь с нашими руководствами по вкладу:

1. Форкните репозиторий
2. Создайте ветку для новой функции
3. Внесите изменения
4. Создайте Pull Request

### Требования к коду
- Следуйте стандартам Go
- Добавляйте тесты для новой функциональности
- Обновляйте документацию при необходимости
- Используйте conventional commits для сообщений коммитов

## Ссылки

- **Официальный сайт**: [sing-box.sagernet.org](https://sing-box.sagernet.org)
- **GitHub**: [github.com/SagerNet/sing-box](https://github.com/SagerNet/sing-box)
- **Releases**: [github.com/SagerNet/sing-box/releases](https://github.com/SagerNet/sing-box/releases)
- **Changelog**: [docs/changelog.md](docs/changelog.md)
- **Migration Guide**: [docs/migration.md](docs/migration.md)

---

*Последнее обновление: $(date)*
*Версия документации: 1.0*

