function shellr --description 'Reinicia el shell de Jugoo'
    set -l root ~/.config/jugoo
    set -l log ~/.cache/jugoo/shell.log
    mkdir -p (dirname $log)

    # Cierra la instancia previa y espera hasta 3 s a que termine.
    pkill -f '^(/usr/bin/)?python3 -m shell'
    for i in (seq 30)
        pgrep -f '^(/usr/bin/)?python3 -m shell' >/dev/null; or break
        sleep 0.1
    end
    pkill -9 -f '^(/usr/bin/)?python3 -m shell' 2>/dev/null

    # Lanza sin cambiar el directorio actual; errores en el log.
    env -C $root PYTHONPATH=$root nohup python3 -m shell >$log 2>&1 &
    disown
    sleep 1
    if pgrep -f '^(/usr/bin/)?python3 -m shell' >/dev/null
        echo "Jugoo arrancado (log: $log)"
    else
        echo "Jugoo no arrancó. Últimas líneas de $log:" >&2
        tail -n 15 $log >&2
        return 1
    end
end
