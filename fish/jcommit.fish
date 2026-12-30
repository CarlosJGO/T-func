function jcommit --description "Commit (y push opcional) por separado en Jugoo y en la config de Hyprland"
    # Uso: jcommit ["mensaje por defecto"]
    # Para cada repo: muestra cambios, pide mensaje (Enter = el de por defecto,
    # "-" = saltar este repo), hace commit y pregunta si hacer push.
    set -l config_home $XDG_CONFIG_HOME
    test -z "$config_home"; and set config_home $HOME/.config
    set -l repos $config_home/jugoo $config_home/hypr
    set -l default_msg (string join " " -- $argv)

    for repo in $repos
        set -l name (basename $repo)
        echo
        set_color --bold cyan; echo "══ $name ($repo)"; set_color normal

        if not git -C $repo rev-parse --git-dir >/dev/null 2>&1
            set_color yellow; echo "  no es un repositorio git, se salta"; set_color normal
            continue
        end
        set -l branch (git -C $repo branch --show-current)

        # ── Commit ──
        set -l changes (git -C $repo status --porcelain)
        if test (count $changes) -gt 0
            git -C $repo status --short
            set -l prompt "  mensaje del commit"
            test -n "$default_msg"; and set prompt "$prompt [$default_msg]"
            read -l -P "$prompt ('-' para saltar): " msg
            test -z "$msg"; and set msg $default_msg
            if test "$msg" = "-"
                echo "  commit saltado"
            else if test -z "$msg"
                set_color yellow; echo "  sin mensaje, commit saltado"; set_color normal
            else
                git -C $repo add -A
                and git -C $repo commit -m "$msg"
                or begin
                    set_color red; echo "  el commit falló"; set_color normal
                end
            end
        else
            echo "  sin cambios para commitear"
        end

        # ── Push ──
        set -l ahead (git -C $repo rev-list --count "@{upstream}..HEAD" 2>/dev/null)
        if test -z "$ahead"
            read -l -P "  sin upstream configurado; ¿push a origin/$branch? [s/N] " ans
            if string match -qir '^[sy]' -- "$ans"
                git -C $repo push -u origin $branch
            else
                echo "  push saltado"
            end
        else if test "$ahead" -gt 0
            git -C $repo log --oneline "@{upstream}..HEAD"
            read -l -P "  $ahead commit(s) sin subir; ¿push a origin/$branch? [s/N] " ans
            if string match -qir '^[sy]' -- "$ans"
                git -C $repo push origin $branch
            else
                echo "  push saltado"
            end
        else
            echo "  nada que subir"
        end
    end
end
