# sing-box XTLS Reality Server Setup

Полный набор файлов для настройки сервера sing-box с поддержкой XTLS Reality.

## 📁 Созданные файлы

### 1. `server-reality-config.json`
**Основная конфигурация сервера**
- Настройка VLESS inbound с XTLS Reality
- Порт 443 для входящих соединений
- Поддержка протокола `xtls-rprx-vision`
- Настройка handshake сервера (Google)

### 2. `client-reality-config.json`
**Конфигурация клиента**
- SOCKS5 + HTTP прокси на порту 1080
- VLESS outbound с XTLS Reality
- Правила маршрутизации для обхода блокировок
- Настройка для подключения к серверу

### 3. `setup-reality.sh`
**Автоматический скрипт настройки**
- Генерация ключей Reality
- Создание UUID пользователя
- Настройка systemd сервиса
- Конфигурация firewall
- Автоматический запуск сервиса

### 4. `REALITY_SETUP.md`
**Подробная документация**
- Пошаговые инструкции по настройке
- Объяснение всех параметров
- Устранение неполадок
- Рекомендации по безопасности

## 🚀 Быстрый старт

### Автоматическая настройка (рекомендуется)

```bash
# Скачайте все файлы в одну папку
# Сделайте скрипт исполняемым
chmod +x setup-reality.sh

# Запустите с правами администратора
sudo ./setup-reality.sh
```

### Ручная настройка

1. **Генерация ключей:**
   ```bash
   sing-box generate reality-keypair
   ```

2. **Настройка конфигурации:**
   - Откройте `server-reality-config.json`
   - Замените `YOUR_PRIVATE_KEY_HERE` на ваш приватный ключ
   - Настройте `server_name` и другие параметры

3. **Запуск сервера:**
   ```bash
   sing-box run -c server-reality-config.json
   ```

## 🔧 Требования

- **sing-box** версии 1.10.0+ с поддержкой uTLS
- **Linux** система с systemd
- **Права администратора** для настройки
- **Доступ к интернету** для handshake сервера

## 📋 Основные параметры

### Сервер
- **Порт:** 443 (HTTPS)
- **Протокол:** VLESS
- **TLS:** Reality (притворяется Google)
- **Flow:** xtls-rprx-vision

### Клиент
- **Порт:** 1080 (SOCKS5/HTTP)
- **Протокол:** VLESS + Reality
- **Маршрутизация:** Автоматическая

## 🔐 Безопасность

- **Уникальные UUID** для каждого пользователя
- **Ключи Reality** генерируются автоматически
- **Ограничение доступа** через firewall
- **Логирование** всех соединений

## 📊 Мониторинг

```bash
# Статус сервиса
systemctl status sing-box

# Логи в реальном времени
journalctl -u sing-box -f

# Сетевые соединения
netstat -tlnp | grep :443
```

## 🆘 Устранение неполадок

### Частые проблемы

1. **"uTLS is required"** → Убедитесь, что sing-box собран с тегом `with_utls`
2. **"invalid private key"** → Проверьте формат ключа (base64url)
3. **"connection refused"** → Проверьте firewall и занятость порта 443
4. **Handshake не удается** → Проверьте доступность handshake сервера

### Отладка

```bash
# Проверка конфигурации
sing-box check -c server-reality-config.json

# Детальные логи
# Измените "level": "info" на "level": "debug" в конфигурации
```

## 🔄 Обновления

### Обновление sing-box
```bash
sudo systemctl stop sing-box
sudo cp sing-box /usr/local/bin/
sudo systemctl start sing-box
```

### Обновление конфигурации
```bash
sudo cp server-reality-config.json /etc/sing-box/
sudo systemctl restart sing-box
```

## 📚 Дополнительные ресурсы

- **Официальная документация:** [sing-box.sagernet.org](https://sing-box.sagernet.org)
- **GitHub:** [github.com/SagerNet/sing-box](https://github.com/SagerNet/sing-box)
- **Поддержка:** [@SagerNet](https://t.me/SagerNet)

## 📝 Лицензия

Все файлы распространяются под лицензией MIT. Используйте на свой страх и риск.

## ⚠️ Отказ от ответственности

Этот набор файлов предназначен для образовательных целей. Автор не несет ответственности за любое использование или неправильное применение.

---

**Создано для sing-box с XTLS Reality**  
*Версия: 1.0 | Последнее обновление: $(date)*
