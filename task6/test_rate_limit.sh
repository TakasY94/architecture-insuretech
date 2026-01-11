#!/bin/bash

# Скрипт для тестирования ограничения скорости nginx
# Отправляет 20 запросов на localhost:80 и выводит коды ответов

echo "Testing nginx rate limiting (10 requests per minute, burst=9)"
echo "Sending 20 requests in quick succession..."
echo ""

# Цикл для отправки запросов
for i in {1..20}; do
    # Отправляем запрос и получаем только код ответа
    status=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:80/)

    # Выводим результат
    echo "Request $i: HTTP $status"

    # Небольшая задержка между запросами (0.1 секунды)
    sleep 0.1
done

echo ""
echo "Expected behavior:"
echo "- First 10 requests should return 404 (default nginx response for /)"
echo "- Requests 11+ should return 429 (Too Many Requests)"
echo ""
echo "If nginx is not running on localhost:80, start it first:"
echo "nginx -c /path/to/nginx.conf"
