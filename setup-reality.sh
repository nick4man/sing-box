#!/bin/bash

# Скрипт настройки сервера sing-box с XTLS Reality
# Автор: AI Assistant
# Версия: 1.0

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функции для вывода
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Проверка прав администратора
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_error "Этот скрипт должен быть запущен с правами администратора"
        exit 1
    fi
}

# Проверка наличия sing-box
check_singbox() {
    if ! command -v sing-box &> /dev/null; then
        print_error "sing-box не установлен. Установите его сначала."
        print_info "Инструкции по установке: https://sing-box.sagernet.org/installation/"
        exit 1
    fi
    
    print_success "sing-box найден: $(sing-box version)"
}

# Генерация ключей Reality
generate_keys() {
    print_info "Генерация ключей Reality..."
    
    if ! sing-box generate reality-keypair &> /dev/null; then
        print_error "Не удалось сгенерировать ключи Reality"
        print_info "Убедитесь, что sing-box собран с поддержкой uTLS (тег with_utls)"
        exit 1
    fi
    
    # Получаем ключи
    PRIVATE_KEY=$(sing-box generate reality-keypair | grep "PrivateKey:" | cut -d' ' -f2)
    PUBLIC_KEY=$(sing-box generate reality-keypair | grep "PublicKey:" | cut -d' ' -f2)
    
    if [[ -z "$PRIVATE_KEY" || -z "$PUBLIC_KEY" ]]; then
        print_error "Не удалось получить ключи Reality"
        exit 1
    fi
    
    print_success "Ключи Reality сгенерированы:"
    echo "Private Key: $PRIVATE_KEY"
    echo "Public Key: $PUBLIC_KEY"
    echo
}

# Генерация UUID
generate_uuid() {
    print_info "Генерация UUID для пользователя..."
    
    if command -v uuidgen &> /dev/null; then
        USER_UUID=$(uuidgen)
    else
        # Простой способ генерации UUID если uuidgen недоступен
        USER_UUID=$(cat /proc/sys/kernel/random/uuid 2>/dev/null || echo "bf000d23-0752-40b4-affe-68f7707a9661")
    fi
    
    print_success "UUID пользователя: $USER_UUID"
    echo
}

# Создание конфигурации сервера
create_server_config() {
    print_info "Создание конфигурации сервера..."
    
    cat > server-reality-config.json << EOF
{
  "log": {
    "level": "info",
    "timestamp": true
  },
  "inbounds": [
    {
      "type": "vless",
      "tag": "vless-reality-in",
      "listen": "::",
      "listen_port": 443,
      "users": [
        {
          "name": "user1",
          "uuid": "$USER_UUID",
          "flow": "xtls-rprx-vision"
        }
      ],
      "tls": {
        "enabled": true,
        "server_name": "google.com",
        "reality": {
          "enabled": true,
          "handshake": {
            "server": "google.com",
            "server_port": 443
          },
          "private_key": "$PRIVATE_KEY",
          "short_id": [
            "0123456789abcdef"
          ],
          "max_time_difference": "1m"
        }
      }
    }
  ],
  "outbounds": [
    {
      "type": "direct",
      "tag": "direct"
    }
  ]
}
EOF
    
    print_success "Конфигурация сервера создана: server-reality-config.json"
}

# Создание конфигурации клиента
create_client_config() {
    print_info "Создание конфигурации клиента..."
    
    # Получаем IP сервера
    SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || echo "YOUR_SERVER_IP")
    
    cat > client-reality-config.json << EOF
{
  "log": {
    "level": "info",
    "timestamp": true
  },
  "inbounds": [
    {
      "type": "mixed",
      "tag": "mixed-in",
      "listen": "127.0.0.1",
      "listen_port": 1080
    }
  ],
  "outbounds": [
    {
      "type": "vless",
      "tag": "vless-reality-out",
      "server": "$SERVER_IP",
      "server_port": 443,
      "uuid": "$USER_UUID",
      "flow": "xtls-rprx-vision",
      "tls": {
        "enabled": true,
        "server_name": "google.com",
        "utls": {
          "enabled": true
        },
        "reality": {
          "enabled": true,
          "public_key": "$PUBLIC_KEY",
          "short_id": "0123456789abcdef"
        }
      }
    },
    {
      "type": "direct",
      "tag": "direct"
    }
  ],
  "route": {
    "rules": [
      {
        "domain": ["geosite:category-ads-all"],
        "outbound": "block"
      },
      {
        "domain": ["geosite:cn"],
        "outbound": "direct"
      }
    ],
    "final": "vless-reality-out"
  }
}
EOF
    
    print_success "Конфигурация клиента создана: client-reality-config.json"
    print_info "IP сервера: $SERVER_IP"
}

# Проверка конфигурации
check_config() {
    print_info "Проверка конфигурации сервера..."
    
    if ! sing-box check -c server-reality-config.json; then
        print_error "Конфигурация сервера содержит ошибки"
        exit 1
    fi
    
    print_success "Конфигурация сервера корректна"
}

# Создание systemd сервиса
create_service() {
    print_info "Создание systemd сервиса..."
    
    cat > /etc/systemd/system/sing-box.service << EOF
[Unit]
Description=sing-box proxy server
Documentation=https://sing-box.sagernet.org
After=network.target nss-lookup.target

[Service]
Type=simple
User=nobody
Group=nobody
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
ExecStart=/usr/local/bin/sing-box run -c /etc/sing-box/server-reality-config.json
Restart=on-failure
RestartSec=10
LimitNOFILE=infinity

[Install]
WantedBy=multi-user.target
EOF
    
    # Копируем конфигурацию
    mkdir -p /etc/sing-box
    cp server-reality-config.json /etc/sing-box/
    
    # Перезагружаем systemd
    systemctl daemon-reload
    
    print_success "Systemd сервис создан"
}

# Настройка firewall
setup_firewall() {
    print_info "Настройка firewall..."
    
    if command -v ufw &> /dev/null; then
        ufw allow 443/tcp
        print_success "UFW настроен для порта 443"
    elif command -v firewall-cmd &> /dev/null; then
        firewall-cmd --permanent --add-port=443/tcp
        firewall-cmd --reload
        print_success "firewalld настроен для порта 443"
    elif command -v iptables &> /dev/null; then
        iptables -A INPUT -p tcp --dport 443 -j ACCEPT
        print_success "iptables настроен для порта 443"
    else
        print_warning "Firewall не найден. Настройте его вручную для порта 443"
    fi
}

# Запуск сервиса
start_service() {
    print_info "Запуск sing-box сервиса..."
    
    systemctl enable sing-box
    systemctl start sing-box
    
    if systemctl is-active --quiet sing-box; then
        print_success "sing-box сервис запущен и работает"
    else
        print_error "Не удалось запустить sing-box сервис"
        systemctl status sing-box
        exit 1
    fi
}

# Вывод итоговой информации
show_summary() {
    echo
    print_success "Настройка завершена успешно!"
    echo
    echo "=== ИТОГОВАЯ ИНФОРМАЦИЯ ==="
    echo "Сервер IP: $(curl -s ifconfig.me 2>/dev/null || echo "Не удалось определить")"
    echo "Порт: 443"
    echo "Протокол: VLESS + XTLS Reality"
    echo "UUID: $USER_UUID"
    echo "Private Key: $PRIVATE_KEY"
    echo "Public Key: $PUBLIC_KEY"
    echo
    echo "=== ФАЙЛЫ ==="
    echo "Конфигурация сервера: /etc/sing-box/server-reality-config.json"
    echo "Конфигурация клиента: client-reality-config.json"
    echo "Логи: journalctl -u sing-box -f"
    echo
    echo "=== КОМАНДЫ ==="
    echo "Запуск: systemctl start sing-box"
    echo "Остановка: systemctl stop sing-box"
    echo "Перезапуск: systemctl restart sing-box"
    echo "Статус: systemctl status sing-box"
    echo
    echo "=== КЛИЕНТ ==="
    echo "Используйте client-reality-config.json на клиентских устройствах"
    echo "Замените YOUR_SERVER_IP на IP вашего сервера"
    echo
}

# Основная функция
main() {
    echo "=== НАСТРОЙКА СЕРВЕРА SING-BOX С XTLS REALITY ==="
    echo
    
    check_root
    check_singbox
    generate_keys
    generate_uuid
    create_server_config
    create_client_config
    check_config
    create_service
    setup_firewall
    start_service
    show_summary
}

# Обработка ошибок
trap 'print_error "Произошла ошибка. Проверьте логи выше."' ERR

# Запуск основной функции
main "$@"
