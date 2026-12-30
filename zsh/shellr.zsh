shellr() {
    local root="$HOME/.config/jugoo" log="$HOME/.cache/jugoo/shell.log"
    mkdir -p "${log:h}"
    pkill -f '^(/usr/bin/)?python3 -m shell'
    for i in {1..30}; do pgrep -f '^(/usr/bin/)?python3 -m shell' >/dev/null || break; sleep 0.1; done
    pkill -9 -f '^(/usr/bin/)?python3 -m shell' 2>/dev/null
    ( cd "$root" && PYTHONPATH="$root" nohup python3 -m shell >"$log" 2>&1 & )
    sleep 1
    if pgrep -f '^(/usr/bin/)?python3 -m shell' >/dev/null; then
        echo "Jugoo arrancado (log: $log)"
    else
        echo "Jugoo no arrancó. Últimas líneas de $log:" >&2
        tail -n 15 "$log" >&2
        return 1
    fi
}
