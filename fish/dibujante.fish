function dibujante --description 'Abre una copia de la sesión plantilla «dibujante» para una mascota nueva'
    # --fork-session: sin eso se alargaría la plantilla en vez de copiarla.
    env -C ~/.config/jugoo claude --resume dibujante --fork-session $argv
end
