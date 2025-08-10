# sing-box - Примеры конфигураций

## Базовые конфигурации

### 1. Простой SOCKS прокси

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "socks",
      "tag": "socks-in",
      "listen": "127.0.0.1",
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

### 2. HTTP + SOCKS прокси (Mixed)

```json
{
  "log": {
    "level": "info"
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
      "type": "direct",
      "tag": "direct"
    }
  ]
}
```

## Клиентские конфигурации

### 3. Shadowsocks клиент

```json
{
  "log": {
    "level": "info"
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
      "type": "shadowsocks",
      "tag": "ss-out",
      "server": "your-server.com",
      "server_port": 8388,
      "method": "aes-256-gcm",
      "password": "your-password"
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
    "final": "ss-out"
  }
}
```

### 4. VMess клиент

```json
{
  "log": {
    "level": "info"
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
      "type": "vmess",
      "tag": "vmess-out",
      "server": "your-server.com",
      "server_port": 443,
      "uuid": "your-uuid",
      "security": "auto",
      "transport": {
        "type": "ws",
        "path": "/path",
        "headers": {
          "Host": "your-domain.com"
        }
      },
      "tls": {
        "enabled": true,
        "server_name": "your-domain.com",
        "alpn": ["h2", "http/1.1"]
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
    "final": "vmess-out"
  }
}
```

### 5. Trojan клиент

```json
{
  "log": {
    "level": "info"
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
      "type": "trojan",
      "tag": "trojan-out",
      "server": "your-server.com",
      "server_port": 443,
      "password": "your-password",
      "tls": {
        "enabled": true,
        "server_name": "your-domain.com",
        "alpn": ["h2", "http/1.1"]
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
    "final": "trojan-out"
  }
}
```

## Серверные конфигурации

### 6. Shadowsocks сервер

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "shadowsocks",
      "tag": "ss-in",
      "listen": "::",
      "listen_port": 8388,
      "method": "aes-256-gcm",
      "password": "your-strong-password"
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

### 7. VMess сервер

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "vmess",
      "tag": "vmess-in",
      "listen": "::",
      "listen_port": 443,
      "users": [
        {
          "uuid": "your-uuid",
          "alter_id": 0
        }
      ],
      "transport": {
        "type": "ws",
        "path": "/path"
      },
      "tls": {
        "enabled": true,
        "certificate_path": "/path/to/cert.pem",
        "key_path": "/path/to/key.pem"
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
```

### 8. Trojan сервер

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "trojan",
      "tag": "trojan-in",
      "listen": "::",
      "listen_port": 443,
      "users": [
        {
          "password": "your-strong-password"
        }
      ],
      "tls": {
        "enabled": true,
        "certificate_path": "/path/to/cert.pem",
        "key_path": "/path/to/key.pem"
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
```

## Продвинутые конфигурации

### 9. Множественные исходящие соединения

```json
{
  "log": {
    "level": "info"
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
      "type": "vmess",
      "tag": "vmess-1",
      "server": "server1.com",
      "server_port": 443,
      "uuid": "uuid-1",
      "security": "auto"
    },
    {
      "type": "vmess",
      "tag": "vmess-2",
      "server": "server2.com",
      "server_port": 443,
      "uuid": "uuid-2",
      "security": "auto"
    },
    {
      "type": "selector",
      "tag": "selector",
      "outbounds": ["vmess-1", "vmess-2", "direct"]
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
    "final": "selector"
  }
}
```

### 10. DNS конфигурация

```json
{
  "log": {
    "level": "info"
  },
  "dns": {
    "servers": [
      {
        "tag": "google",
        "address": "8.8.8.8",
        "detour": "direct"
      },
      {
        "tag": "cloudflare",
        "address": "1.1.1.1",
        "detour": "direct"
      },
      {
        "tag": "local",
        "address": "223.5.5.5",
        "detour": "direct"
      }
    ],
    "rules": [
      {
        "domain": ["geosite:category-ads-all"],
        "server": "block"
      },
      {
        "domain": ["geosite:cn"],
        "server": "local"
      }
    ],
    "final": "google"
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
      "type": "direct",
      "tag": "direct"
    }
  ]
}
```

### 11. TUN режим (Android/Linux)

```json
{
  "log": {
    "level": "info"
  },
  "inbounds": [
    {
      "type": "tun",
      "tag": "tun-in",
      "interface_name": "tun0",
      "inet4_address": "172.19.0.1/30",
      "inet6_address": "fdfe:dcba:9876::1/126",
      "mtu": 9000,
      "auto_route": true,
      "strict_route": true,
      "sniff": true
    }
  ],
  "outbounds": [
    {
      "type": "vmess",
      "tag": "vmess-out",
      "server": "your-server.com",
      "server_port": 443,
      "uuid": "your-uuid",
      "security": "auto"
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
    "final": "vmess-out"
  }
}
```

### 12. WireGuard клиент

```json
{
  "log": {
    "level": "info"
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
      "type": "wireguard",
      "tag": "wg-out",
      "server": "your-server.com",
      "server_port": 51820,
      "private_key": "your-private-key",
      "peer_public_key": "server-public-key",
      "pre_shared_key": "optional-pre-shared-key",
      "reserved": [0, 0, 0],
      "mtu": 1420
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
    "final": "wg-out"
  }
}
```

## Конфигурации для разработки

### 13. Отладочная конфигурация

```json
{
  "log": {
    "level": "debug",
    "output": "/tmp/sing-box.log",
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
      "type": "direct",
      "tag": "direct"
    }
  ]
}
```

### 14. Тестовая конфигурация

```json
{
  "log": {
    "level": "info"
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
      "type": "block",
      "tag": "block"
    },
    {
      "type": "direct",
      "tag": "direct"
    }
  ],
  "route": {
    "rules": [
      {
        "domain": ["example.com"],
        "outbound": "block"
      }
    ],
    "final": "direct"
  }
}
```

## Полезные команды

### Проверка конфигурации
```bash
sing-box check -c config.json
```

### Тест DNS
```bash
# Тест через sing-box
curl --socks5 127.0.0.1:1080 http://httpbin.org/ip

# Тест напрямую
dig @127.0.0.1 google.com
```

### Мониторинг
```bash
# Просмотр логов
tail -f /var/log/sing-box.log

# Статистика процессов
ps aux | grep sing-box

# Сетевые соединения
netstat -tlnp | grep sing-box
```

## Примечания

1. **Безопасность**: Всегда используйте сильные пароли и уникальные UUID
2. **TLS**: Включите TLS для всех соединений, где это возможно
3. **Логирование**: В продакшене используйте уровень `info` или `warn`
4. **Мониторинг**: Регулярно проверяйте логи и статистику
5. **Обновления**: Держите sing-box в актуальном состоянии

Подробная документация: [DOCUMENTATION.md](DOCUMENTATION.md)
