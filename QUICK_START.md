# sing-box - Быстрый старт

## Установка

### Linux (Ubuntu/Debian)
```bash
# Добавление репозитория
curl -fsSL https://sing-box.sagernet.org/release/public.key | sudo gpg --dearmor -o /usr/share/keyrings/sing-box-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/sing-box-archive-keyring.gpg] https://sing-box.sagernet.org/release/deb/amd64 stable main" | sudo tee /etc/apt/sources.list.d/sing-box.list

# Установка
sudo apt update
sudo apt install sing-box
```

### macOS
```bash
brew install sing-box
```

### Docker
```bash
docker pull gzxhwq/sing-box:latest
```

## Первая конфигурация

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

## Запуск

```bash
# Запуск с конфигурацией
sing-box run -c config.json

# Запуск в фоне
sing-box run -c config.json -D

# Проверка статуса
sing-box check -c config.json
```

## Тестирование

```bash
# Тест SOCKS прокси
curl --socks5 127.0.0.1:1080 http://httpbin.org/ip

# Тест HTTP прокси
curl -x http://127.0.0.1:1080 http://httpbin.org/ip
```

## Остановка

```bash
# Остановка процесса
pkill sing-box

# Или через systemd
sudo systemctl stop sing-box
```

## Следующие шаги

1. **Настройка прокси-сервера**: Добавьте `outbounds` для подключения к вашему серверу
2. **Настройка DNS**: Настройте DNS правила для обхода блокировок
3. **Настройка маршрутизации**: Добавьте правила для разделения трафика
4. **Безопасность**: Настройте TLS и сертификаты

Подробная документация: [DOCUMENTATION.md](DOCUMENTATION.md)
