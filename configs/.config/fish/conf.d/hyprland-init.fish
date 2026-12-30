# test
alias nv='~/.local/state/nvim-diag/nv'

# --- path ---
fish_add_path ~/.local/bin

# --- variables ---
if test -f ~/.config/user-dirs.dirs
    for line in (string match -r '^XDG_.*' < ~/.config/user-dirs.dirs)
        set -l key (string replace -r '^([^=]+)=.*' '$1' -- $line)
        set -l val (string replace -r '^[^=]+="(.*)"' '$1' -- $line | string replace '$HOME' $HOME)
        set -gx $key $val
    end
end
set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_CACHE_HOME "$HOME/.cache"
set -gx XDG_DATA_HOME "$HOME/.local/share"
set -gx XDG_STATE_HOME "$HOME/.local/state"

set -gx LESS "-R -F -X"
set -gx MANOPT "-L C"
set -gx MANPAGER "nvim +Man! +'set statuscolumn='"

set -l proxy_url "http://127.0.0.1:7890"
for v in {http,https,all}_proxy {HTTP,HTTPS,ALL}_PROXY
    set -gx $v $proxy_url
end
set -gx no_proxy "localhost,127.0.0.1,::1,local.home"
set -gx NO_PROXY $no_proxy

# --- alias ---
alias vi nvim
alias vim nvim
alias nano nvim
alias tree 'eza --icons --tree'
alias sudo='sudo env PATH="$PATH"'

# --- binds ---
bind ctrl-w backward-kill-word
bind ctrl-left backward-word
bind ctrl-right forward-word
bind alt-left backward-bigword
bind alt-right forward-bigword

# --- source ---
direnv hook fish | source
source ~/.config/fish/auto-Hypr.fish
