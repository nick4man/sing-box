# Настройка сервера sing-box с XTLS Reality

## Обзор

Эта конфигурация создает сервер sing-box, который принимает подключения по протоколу VLESS с использованием XTLS Reality. XTLS Reality - это технология, которая позволяет серверу притворяться другим сервером (например, Google), что помогает обходить блокировки.

## Предварительные требования

1. **sing-box** версии 1.10.0+ (с поддержкой uTLS)
2. **Доступ к интернету** для handshake сервера
3. **Права администратора** для привязки к порту 443

## Шаг 1: Генерация ключей Reality

Сначала сгенерируйте пару ключей для Reality:

```bash
sing-box generate reality-keypair
```

Эта команда выведет:
```
PrivateKey: YOUR_PRIVATE_KEY_HERE
PublicKey: YOUR_PUBLIC_KEY_HERE
```

## Шаг 2: Настройка конфигурации

1. Откройте файл `server-reality-config.json`
2. Замените `YOUR_PRIVATE_KEY_HERE` на ваш приватный ключ
3. Настройте остальные параметры:

### Основные параметры

- **`server_name`**: Домен, которым притворяется сервер (например, "google.com")
- **`handshake.server`**: Сервер для handshake (должен совпадать с server_name)
- **`handshake.server_port`**: Порт handshake сервера (обычно 443)
- **`short_id`**: Короткий идентификатор (может быть любым 8-символьным hex)
- **`max_time_difference`**: Максимальная разница времени между клиентом и сервером

### Пользователи

- **`uuid`**: Уникальный идентификатор пользователя
- **`flow`**: Протокол XTLS (используйте "xtls-rprx-vision")

## Шаг 3: Запуск сервера

```bash
# Проверка конфигурации
sing-box check -c server-reality-config.json

# Запуск сервера
sing-box run -c server-reality-config.json
```

## Шаг 4: Настройка клиента

Клиент должен использовать следующую конфигурацию:

```json
{
  "type": "vless",
  "tag": "vless-reality-out",
  "server": "YOUR_SERVER_IP",
  "server_port": 443,
  "uuid": "bf000d23-0752-40b4-affe-68f7707a9661",
  "flow": "xtls-rprx-vision",
  "tls": {
    "enabled": true,
    "server_name": "google.com",
    "utls": {
      "enabled": true
    },
    "reality": {
      "enabled": true,
      "public_key": "YOUR_PUBLIC_KEY_HERE",
      "short_id": "0123456789abcdef"
    }
  }
}
```

## Безопасность

### Рекомендации

1. **Используйте уникальные UUID** для каждого пользователя
2. **Регулярно обновляйте ключи** Reality
3. **Ограничьте доступ** только необходимыми IP адресами
4. **Мониторьте логи** на предмет подозрительной активности

### Ограничения

- Reality работает только с TCP соединениями
- Требует uTLS на клиенте
- Handshake сервер должен быть доступен

## Мониторинг

### Логи

```bash
# Просмотр логов в реальном времени
tail -f /var/log/sing-box.log

# Поиск ошибок
grep "error" /var/log/sing-box.log
```

### Статистика

```bash
# Проверка статуса процесса
ps aux | grep sing-box

# Сетевые соединения
netstat -tlnp | grep :443
```

## Устранение неполадок

### Частые проблемы

1. **Ошибка "uTLS is required"**
   - Убедитесь, что sing-box собран с тегом `with_utls`

2. **Ошибка "invalid private key"**
   - Проверьте формат приватного ключа (должен быть base64url)

3. **Ошибка "connection refused"**
   - Проверьте, что порт 443 не занят другим сервисом
   - Убедитесь, что firewall разрешает входящие соединения

4. **Handshake не удается**
   - Проверьте доступность handshake сервера
   - Убедитесь, что server_name совпадает с handshake.server

### Отладка

Для детальной отладки измените уровень логирования на "debug":

```json
{
  "log": {
    "level": "debug",
    "timestamp": true
  }
}
```

## Производительность

### Оптимизации

1. **Используйте последнюю версию** sing-box
2. **Настройте системные лимиты** для большого количества соединений
3. **Мониторьте использование ресурсов** (CPU, память, сеть)

### Мониторинг ресурсов

```bash
# Использование CPU и памяти
top -p $(pgrep sing-box)

# Сетевые соединения
ss -tuln | grep :443
```

## Обновления

### Обновление sing-box

```bash
# Остановка сервиса
sudo systemctl stop sing-box

# Обновление бинарного файла
sudo cp sing-box /usr/local/bin/

# Перезапуск сервиса
sudo systemctl start sing-box
```

### Обновление конфигурации

1. Создайте резервную копию текущей конфигурации
2. Внесите изменения в новый файл
3. Проверьте конфигурацию: `sing-box check -c new-config.json`
4. Перезапустите сервис

## Поддержка

- **GitHub Issues**: [github.com/SagerNet/sing-box/issues](https://github.com/SagerNet/sing-box/issues)
- **Документация**: [sing-box.sagernet.org](https://sing-box.sagernet.org)
- **Telegram**: [@SagerNet](https://t.me/SagerNet)

---

*Создано для sing-box с XTLS Reality*
