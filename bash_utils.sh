PROJECTS_PATH=~/i
export EDITOR="nvim"

alias superclippy="cargo clippy -- -W clippy::pedantic -W clippy::nursery -W clippy::all"
alias rand="ls | shuf -n 1"
detach() {
    "$@" &
    disown -h %%
}
sdetach() {
    "$@" >/dev/null 2>/dev/null &
    disown -h %%
}
shopt -s expand_aliases
until0() {
    while ! "$@"; do
        echo 'Retrying...' >&2
    done
}
alias gc="git add --all && git commit"
alias gl="git log"
alias gp="until0 git push --tags && until0 git push --all"
alias gcp="gc && gp"
alias gs="git status"
alias gcpd="gc && gp && m git-deploy"
alias gd="git diff --color-words"
alias gdh="gd HEAD"
alias gitupd="git add --all && git commit --amend && git push --force"

alias nn="nvim -c 'set noeol'"
gen() {
    if [ "$1" == "" ]; then
        tail -n 20 general
    else
        printf "%s" "$1" >> general
        blabu general
    fi
}

HISTSIZE=300000
HISTFILESIZE=300000

push() (
    cd $PROJECTS_PATH/"$1" && ( gc ; gp )
)
complete -F _i push

pull() (
    cd $PROJECTS_PATH/"$1" && git pull
)
complete -F _i pull

reload() {
    source ~/.bashrc
}

c() {
    cd "$@" && ls
}
_cd() {
    COMPREPLY=( $(compgen -S / -d -- "$2") )
    compopt -o nospace
}
complete -F _cd c
d() {
    c ..
}
i() {
    c ~/i/$1
}
_i() {
    COMPREPLY=( $( ls -pA ~/i | grep / | grep "^$2" ) )
}
complete -F _i i
a() {
    c ~/i/homcom/contents/$1
}
_a() {
    COMPREPLY=( $( ls -pA ~/i/homcom/contents/ | grep "^$2.*/$" ) )
}
complete -F _i i

export PS1="$(
    GRAY="\[\e[37m\]"
    RESET="\[\e[0m\]"
    GREEN="\[\e[1;32m\]"
    BLUE="\[\e[1;34m\]"
    #echo "\D{%d.%m.%Y} \t \u@\h:\w\$ "
    echo "$GRAY\D{%d.%m.%Y} \t$RESET $GREEN\u@\h$RESET:$BLUE\w$RESET\n\$ "
)"

alias ssh="env TERM=xterm-256color ssh"

recent() {
    ls -tlA | head
    ls -tlA | less
}

m() {
    SCRIPT_HOME=~/i/project_manager ~/i/project_manager/"$@"
}
_m() {
    COMPREPLY=( $( ls ~/i/project_manager | grep "^$2" ) )
}
complete -F _m m

alias nvim="nvim -n"

alias py="python"

what_hogs_port() {
    /bin/ss -tulpn | grep :$1
}

steal() {
    git clone git@github.com:megahomyak/$1.git
}

alias sudok="sudo docker"

alias n="nvim"
alias f="nvim"
_f() {
    # find -type f -regex "\\./$1[^/]" -printf "%d %p\n" | sort -n | sed -e 's/^[0-9]\+\s.\///;'
    if [ "$(basename "$2.")" = "." ]; then
        FILEPREFIX=""
    else
        FILEPREFIX="$(basename "$2")"
    fi
    readarray -d $'\n' -t COMPREPLY <<< "$(find -L "$(eval echo "$(dirname "$2.")")" -maxdepth 1 -type f -name "$FILEPREFIX*" | sed "s#^./##" | xargs -I '{}' printf '%q\n' '{}')"
}
complete -F _f f

docker_purge_containers() {
    sudok rm -vf $(sudok ps -aq)
}

docker_purge_images() {
    sudok rmi -f $(sudok images -aq)
}

docker_explode() {
    docker_purge_containers
    docker_purge_images
}

shit() {
    echo \> sudok images
    sudok images
    echo
    echo \> sudok ps -a
    sudok ps -a
}

alias pyi="python -i"

dockdebug() {
    sudok run -it --rm "$1" sh
}

export BUILDKIT_PROGRESS=plain

proxify() {
    export https_proxy=http://localhost:2334/
    export http_proxy=http://localhost:2334/
    export no_proxy=localhost
}

deproxify() {
    unset https_proxy
    unset http_proxy
    unset no_proxy
}

chat() {
    ~/i/simple_chat/venv/bin/python ~/i/simple_chat/chat.py "$1"
}

alias lsd='ls --group-directories-first'

alias pye="nvim ~/a.py"
alias pyr="python -i ~/a.py"
alias pos="poetry shell"
alias nah="nvim -u NONE"
alias por="poetry run python"

lighthouse() (
    cd ~/lighthouse
    CMDNAME=$1
    shift
    ~/i/lighthouse_minecraft_launcher/lighthouse-$CMDNAME $@
)

source ~/i/frozen_speech/utils/utils.bash 2&> /dev/null

sizeof() (
    set -e

    cd ~

    gcc -x c - << EOF
        #include <stdio.h>

        $2

        void main(void) {
            printf("%zu\n", sizeof($1));
        }
EOF

    ./a.out
)

alias shite="~/i/shitcryption/shitcryption.sh"

export MICRONOTES_LOCAL_DIR=~/micronotes
export MICRONOTES_REMOTE_DIR=state/micronotes
export MICRONOTES_REMOTE_CREDENTIALS=main
alias mi=~/i/micronotes/micronotes.sh

export CONVENIENT_AGE_STORAGE_DIRECTORY=~/convenient-age
alias ca=~/i/convenient-age/convenience.sh

export TIME_TRACKER_REMOTE_PATH=state/time_tracker/time_track
export TIME_TRACKER_LOCAL_PATH=~/time_track
export TIME_TRACKER_TEMP_PATH=~/time_track_temp
export TIME_TRACKER_KEY_PATH=~/micronotes/key.txt
export TIME_TRACKER_REMOTE=main
alias tt=~/i/time_tracker/time_tracker.sh

export secret_stash_remote_dir=state/ss
export secret_stash_local_dir=~/ss
export secret_stash_remote_host=main
export secret_stash_connect_timeout=5
alias ss=~/i/secret_stash/secret_stash.sh

export PAGER=less

alias cop="xclip -selection c"

hcd() ( # hcd - "HomCom Deploy"
    while [ ! -f "generate.py" ]; do
        cd ..
    done
    python generate.py
    gcpd
)

jupy_init() (
    if ! poetry env info --path 2>/dev/null; then
        poetry init -n
        poetry add ipykernel
    fi
    poetry run python -m ipykernel install --user --name="$(basename "$(poetry env info --path)")"
)

jupy() (
    poetry run jupyter notebook
)

cat_say_what() (
    cd ~/i/cat_say_what
    poetry run python cat_say_what.py
)

export PATH="$PATH:/home/megahomyak/i/lxc-utils"

ffsilent() { ffmpeg -i "$1" -c copy -an "${1%.*}-nosound.${1#*.}"; }

alias pipka="python ~/i/pipka/pipka.py "

# For further alias expansion:
alias sudo='sudo '

summ() {
    python3 -c 'import sys; print(sum(map(int, sys.argv[1:])))' "$@"
}

tbuild() {
    ./build && cp app.apk /sdcard
}

secretive() (
    CONTNAME=${1:-secretive}
    lxc-start $CONTNAME
    lxc-attach $CONTNAME -- env -i HOME=/root TERM=xterm bash -c 'cd ~; exec bash'
    lxc-stop $CONTNAME
)

och() ( # "OpenCodeHere"
    set -x
    container_dir=/root/$(basename $(pwd))
    if lxc-attach aicoding -- true 2>/dev/null; then
        lxc-stop aicoding
    fi
    lxc-start aicoding -s "lxc.mount.entry=$(pwd) ${container_dir:1} none bind,create=dir 0 0" -s "lxc.idmap=u 0 $(id -u) 1" -s "lxc.idmap=g 0 $(id -g) 1" --logfile /dev/stdout
    lxc-attach aicoding -- env -i HOME=/root "TERM=$TERM" bash -c "cd ${container_dir} && bash"
)

minimal() {
    env 'PS1=$ ' bash --norc
}

alias l=ls
