#Настройки
PROCESS_NAME="test"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/var/run/monitoring_test.pid"

#Логи с обозначением времени
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Бесконечный цикл
while true; do
    # Ищем PID процесса по имени
    current_pid=$(pgrep -x "$PROCESS_NAME")
    old_pid=""

    # Читаем предыдущий PID, если файл существует
    if [ -f "$PID_FILE" ]; then
        old_pid=$(cat "$PID_FILE")
    fi

    # Проверяем, запущен ли процесс
    if [ -n "$current_pid" ]; then
        # Процесс запущен
        # Проверяем, изменился ли PID, то есть перезапустилось ли приложение по факту
        if [ "$current_pid" != "$old_pid" ]; then
            log_message "Процесс '$PROCESS_NAME' был перезапущен. Новый PID: $current_pid"
            echo "$current_pid" > "$PID_FILE"
        fi

        # Отправляем запрос на сервер мониторинга
        if ! curl --connect-timeout 5 -s -f "$MONITORING_URL" -o /dev/null; then
            log_message "Ошибка: Сервер мониторинга $MONITORING_URL недоступен."
        fi

    else
        # Процесс не запущен
        # Если PID-файл остался от ранее работавшего процесса, удаляем его.
        if [ -f "$PID_FILE" ]; then
            rm "$PID_FILE"
        fi
        # Сделано всё что описано в ТЗ
    fi

    # Ждем 60 и проделываем всё то же самое по кругу
    sleep 60
done


#Путин президент МИРА!!!