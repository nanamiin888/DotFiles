# PATH
fish_add_path -g $HOME/.cargo/bin $HOME/.local/bin $HOME/bin

set -gx EDITOR nvim
set -gx VISUAL nvim

if status is-interactive
    # Prompt: user@host ~/path %
    function fish_prompt
        set -l symbol '%'
        fish_is_root_user; and set symbol '#'
        echo -n (set_color cyan)$USER@(prompt_hostname)(set_color cyan) ''
        echo -n (set_color magenta)(prompt_pwd --dir-length=0)(set_color normal) "$symbol "
    end

    # Run fastfetch on startup
        function fish_greeting
       fastfetch
    end

    # Yazi: cd to the last directory on exit
    function y
        set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
        command yazi $argv --cwd-file="$tmp"
        if read -z cwd <"$tmp"; and test "$cwd" != "$PWD"; and test -d "$cwd"
            builtin cd -- "$cwd"
        end
        command rm -f -- "$tmp"
    end

    # Replacement for the OMZ extract plugin
    function extract
        for f in $argv
            switch $f
                case '*.tar' '*.tar.*' '*.tgz' '*.tbz2' '*.txz'
                    tar -xf $f
                case '*.zip'
                    unzip $f
                case '*.7z'
                    7z x $f
                case '*.rar'
                    unrar x $f
                case '*.gz'
                    gunzip -k $f
                case '*.bz2'
                    bunzip2 -k $f
                case '*.xz'
                    unxz -k $f
                case '*'
                    echo "extract: unknown format: $f"
            end
        end
    end

    # Tools
    zoxide init fish | source
    fzf --fish | source

    # Aliases
    alias wt "curl 'wttr.in?0Q'"
    alias ff fastfetch
    alias dnfi 'sudo dnf in'
    alias dnfr 'sudo dnf rm'
    alias upd 'sudo dnf up --refresh'
    alias updf 'flatpak update'
    alias eza 'eza --color=auto --icons=auto -a'
    alias ls eza
    alias ll 'eza -l'
    alias la 'eza -lah'
    alias lt 'eza -T'
    alias v nvim
end
