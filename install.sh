#!/usr/bin/env bash

CHECKOUT_DIR="$( cd "$(dirname "$0")"; pwd -P)"

red='\e[1;31m'   # bold red
yellow='\e[0;33m'
green='\e[1;32m'
blue='\e[1;34m'
NC='\e[0m'       # no colour

TIMEOUT=$(which timeout)
if [ "$(uname)" == "OpenBSD" ]; then
    TIMEOUT=gtimeout
elif [ "$(uname)" == "AIX" ]; then
    TIMEOUT=notimeout
fi

function main {
    local run_post_install=0
    if [ "$#" == "0" ]; then
        install
        run_post_install=1
    elif [ "$#" == "1" ]; then
        if [ "$1" == "--look-for-updates" ]; then
            look_for_updates
        elif [ "$1" == "--updateall" ]; then
            for repo in shellscripts perlscripts configurations; do
                $CHECKOUT_DIR/install.sh --update $repo
            done
            $CHECKOUT_DIR/install.sh --updatevimplugins
        elif [ "$1" == "--updatevimplugins" ]; then
            vim -c 'let g:gitsessions_auto_create_sessions=0' -c ':PlugUpgrade' -c 'qall'
            vim -c 'let g:gitsessions_auto_create_sessions=0' -c ':PlugClean'   -c 'qall'
            vim -c 'let g:gitsessions_auto_create_sessions=0' -c ':PlugInstall' -c 'qall'
            vim -c 'let g:gitsessions_auto_create_sessions=0' -c ':PlugUpdate'  -c 'qall'
            if command -v nvim >/dev/null 2>&1; then
                nvim --headless -c 'let g:gitsessions_auto_create_sessions=0' -c 'PlugUpgrade' -c 'qall'
                nvim --headless -c 'let g:gitsessions_auto_create_sessions=0' -c 'PlugClean!'  -c 'qall'
                nvim --headless -c 'let g:gitsessions_auto_create_sessions=0' -c 'PlugInstall' -c 'qall'
                nvim --headless -c 'let g:gitsessions_auto_create_sessions=0' -c 'PlugUpdate'  -c 'qall'
            fi
            run_post_install=1
        else
            wtf
        fi
    elif [ "$#" == "2" ]; then
        if [ "$1" == "--update" ]; then
            (
                cd $CHECKOUT_DIR/../$2

                # if we've auto-downloaded an updated plug.vim that would mess with `git pull`
                # so just nuke local changes anywhere except my desktop
                [ "$2" == "configurations" ] && [ "$(hostname)" != "harrow.local" ] && \
                    git restore vim/dot-vim/autoload/plug.vim dot-config/nvim/autoload/plug.vim

                git pull
                if [ "$2" == "configurations" ]; then
                    ./install.sh
                    run_post_install=1
                fi
            )
        else
            wtf
        fi
    else
        wtf
    fi

    if [ "$run_post_install" == "1" ]; then
        (
            cd $CHECKOUT_DIR
            if [ -f "local-post-install.sh" ]; then
                    ./local-post-install.sh
            fi
        )
    fi
}

function install {
    (
        test -e $HOME/Stuff/git-repos/perlmodules/meta-perlmodules/rebuild-workflows &&
        install_symlink $HOME/bin/rebuild-workflows $HOME/Stuff/git-repos/perlmodules/meta-perlmodules/rebuild-workflows
    ) || printf "${yellow}Can't find .../perlmodules/meta-perlmodules/rebuild-workflows$NC\n"

    install_symlink $HOME/.bash_completion       $CHECKOUT_DIR/bash/dot-bash_completion
    install_symlink $HOME/.bash_completion.d     $CHECKOUT_DIR/bash/dot-bash_completion.d
    install_symlink $HOME/.bash_functions        $CHECKOUT_DIR/bash/dot-bash_functions
    install_symlink $HOME/.bash_functions.d      $CHECKOUT_DIR/bash/dot-bash_functions.d
    install_symlink $HOME/.cpandistprefs         $CHECKOUT_DIR/cpandistprefs
    (
        cd $CHECKOUT_DIR/cpandistprefs
        ./rebuild.sh
    )
    install_symlink $HOME/.ackrc                 $CHECKOUT_DIR/dot-ackrc
    install_symlink $HOME/.parallel              $CHECKOUT_DIR/dot-parallel
    install_symlink $HOME/.yt-dlp                $CHECKOUT_DIR/dot-yt-dlp
    install_symlink $HOME/.perldb                $CHECKOUT_DIR/dot-perldb
    install_symlink $HOME/.treerc                $CHECKOUT_DIR/dot-treerc
    install_symlink $HOME/.screenrc              $CHECKOUT_DIR/dot-screenrc
    install_symlink $HOME/.sqliterc              $CHECKOUT_DIR/dot-sqliterc
    install_symlink $HOME/.vim                   $CHECKOUT_DIR/vim/dot-vim
    install_symlink $HOME/.vimrc                 $CHECKOUT_DIR/vim/dot-vimrc
    install_symlink $HOME/.vimrc-basic           $CHECKOUT_DIR/vim/dot-vimrc-basic

    (
        cd $HOME
        cd personal-vimwiki || git clone git@github.com:DrHyde/personal-vimwiki.git
    )

    mkdir -p $HOME/bin/lib 2>/dev/null
    install_symlink $HOME/bin/lib/stdbashlib         $CHECKOUT_DIR/../shellscripts/lib/stdbashlib

    install_symlink $HOME/bin/lls                    $CHECKOUT_DIR/../perlscripts/lls
    install_symlink $HOME/bin/as_check               $CHECKOUT_DIR/../perlscripts/as_check
    install_symlink $HOME/bin/apt-installed-packages $CHECKOUT_DIR/../shellscripts/apt-installed-packages
    install_symlink $HOME/bin/charnames              $CHECKOUT_DIR/../perlscripts/charnames
    install_symlink $HOME/bin/cronntfy               $CHECKOUT_DIR/../shellscripts/cronntfy
    install_symlink $HOME/bin/docker-hygiene         $CHECKOUT_DIR/../shellscripts/docker-hygiene
    install_symlink $HOME/bin/gh-get-issues          $CHECKOUT_DIR/../perlscripts/gh-get-issues
    install_symlink $HOME/bin/gh-open-dependabot-prs $CHECKOUT_DIR/../shellscripts/gh-open-dependabot-prs
    install_symlink $HOME/bin/gh-recent              $CHECKOUT_DIR/../shellscripts/gh-recent
    install_symlink $HOME/bin/gh-workflow-run        $CHECKOUT_DIR/../shellscripts/gh-workflow-run
    install_symlink $HOME/bin/git-rmbranch           $CHECKOUT_DIR/../shellscripts/git-rmbranch
    install_symlink $HOME/bin/highlight              $CHECKOUT_DIR/../perlscripts/highlight
    install_symlink $HOME/bin/ignore-after           $CHECKOUT_DIR/../shellscripts/ignore-after
    install_symlink $HOME/bin/ignore-up-to           $CHECKOUT_DIR/../shellscripts/ignore-up-to
    install_symlink $HOME/bin/killall                $CHECKOUT_DIR/../shellscripts/killall
    install_symlink $HOME/bin/ffaddsubs              $CHECKOUT_DIR/../shellscripts/ffaddsubs
    install_symlink $HOME/bin/ffhasaudio             $CHECKOUT_DIR/../shellscripts/ffhasstream
    install_symlink $HOME/bin/ffhasvideo             $CHECKOUT_DIR/../shellscripts/ffhasstream
    install_symlink $HOME/bin/ffhassubs              $CHECKOUT_DIR/../shellscripts/ffhasstream
    install_symlink $HOME/bin/ffverify               $CHECKOUT_DIR/../shellscripts/ffverify
    install_symlink $HOME/bin/fps                    $CHECKOUT_DIR/../shellscripts/fps
    install_symlink $HOME/bin/get-cpan-river-4-5     $CHECKOUT_DIR/../shellscripts/get-cpan-river-4-5
    install_symlink $HOME/bin/50-2-25                $CHECKOUT_DIR/../shellscripts/change-framerate-N-to-M
    install_symlink $HOME/bin/60-2-30                $CHECKOUT_DIR/../shellscripts/change-framerate-N-to-M
    install_symlink $HOME/bin/beedog                 $CHECKOUT_DIR/../shellscripts/beedog
    install_symlink $HOME/bin/check-encoding         $CHECKOUT_DIR/../shellscripts/check-encoding
    install_symlink $HOME/bin/duckpond.command       $CHECKOUT_DIR/../shellscripts/duckpond.command
    install_symlink $HOME/bin/ffbitrate              $CHECKOUT_DIR/../shellscripts/ffbitrate
    install_symlink $HOME/bin/ffconcat               $CHECKOUT_DIR/../perlscripts/ffconcat
    install_symlink $HOME/bin/ffduration             $CHECKOUT_DIR/../shellscripts/ffduration
    install_symlink $HOME/bin/ffinfo                 $CHECKOUT_DIR/../shellscripts/ffinfo
    install_symlink $HOME/bin/ffreencode             $CHECKOUT_DIR/../shellscripts/ffreencode
    install_symlink $HOME/bin/ffres                  $CHECKOUT_DIR/../shellscripts/ffres
    install_symlink $HOME/bin/ffsetres               $CHECKOUT_DIR/../shellscripts/ffsetres
    install_symlink $HOME/bin/ffsubs                 $CHECKOUT_DIR/../shellscripts/ffsubs
    install_symlink $HOME/bin/fftrim                 $CHECKOUT_DIR/../shellscripts/fftrim
    install_symlink $HOME/bin/get_iplayer_hi.sh      $CHECKOUT_DIR/../shellscripts/get_iplayer_hi.sh
    install_symlink $HOME/bin/get-operavision        $CHECKOUT_DIR/../shellscripts/get-operavision
    install_symlink $HOME/bin/git-rmbranch           $CHECKOUT_DIR/../shellscripts/git-rmbranch
    install_symlink $HOME/bin/iplayer-tree           $CHECKOUT_DIR/../perlscripts/iplayer-tree
    install_symlink $HOME/bin/m4a-2-mp3              $CHECKOUT_DIR/../shellscripts/m4a-2-mp3
    install_symlink $HOME/bin/man-prettifier         $CHECKOUT_DIR/../shellscripts/man-prettifier
    install_symlink $HOME/bin/mirror                 $CHECKOUT_DIR/../perlscripts/mirror/mirror.pl
    install_symlink $HOME/bin/mkv-2-mp4              $CHECKOUT_DIR/../shellscripts/mkv-2-mp4
    install_symlink $HOME/bin/mp4-2-m4a              $CHECKOUT_DIR/../shellscripts/mp4-2-m4a
    install_symlink $HOME/bin/perlbrew-check-latest  $CHECKOUT_DIR/../shellscripts/perlbrew-check-latest
    install_symlink $HOME/bin/perlbrew-cron.sh       $CHECKOUT_DIR/../shellscripts/perlbrew-cron.sh
    install_symlink $HOME/bin/perltidy               $CHECKOUT_DIR/../shellscripts/perltidy
    install_symlink $HOME/bin/pfetch                 $CHECKOUT_DIR/../shellscripts/pfetch
    install_symlink $HOME/bin/rdate                  $CHECKOUT_DIR/../perlscripts/rdate
    install_symlink $HOME/bin/releasemodule          $CHECKOUT_DIR/../shellscripts/releasemodule
    install_symlink $HOME/bin/rotator                $CHECKOUT_DIR/../perlscripts/rotator
    install_symlink $HOME/bin/shtimeout              $CHECKOUT_DIR/../shellscripts/shtimeout
    install_symlink $HOME/bin/ssh-multi              $CHECKOUT_DIR/../shellscripts/ssh-multi
    install_symlink $HOME/bin/sixkcd                 $CHECKOUT_DIR/../shellscripts/sixkcd
    install_symlink $HOME/bin/sleep-screen           $CHECKOUT_DIR/../shellscripts/mac-sleep-screen
    install_symlink $HOME/bin/stamp-optimizer        $CHECKOUT_DIR/../perlscripts/stamp-optimizer
    install_symlink $HOME/bin/tcat                   $CHECKOUT_DIR/../shellscripts/tcat
    install_symlink $HOME/bin/tsq                    $CHECKOUT_DIR/../shellscripts/tsq
    install_symlink $HOME/bin/utm                    $CHECKOUT_DIR/../shellscripts/utm
    install_symlink $HOME/bin/vbox                   $CHECKOUT_DIR/../shellscripts/vbox
    install_symlink $HOME/bin/video-2-audio          $CHECKOUT_DIR/../shellscripts/video-2-audio
    install_symlink $HOME/bin/weather                $CHECKOUT_DIR/../shellscripts/weather
    install_symlink $HOME/bin/yt-dlp-ssh             $CHECKOUT_DIR/../shellscripts/yt-dlp-ssh

    if [[ "$(uname)" == "Darwin" ]]; then
        install_symlink $HOME/bin/resolve_alias      $CHECKOUT_DIR/../shellscripts/resolve_alias
        if [ "$(uname -p)" == "i386" ]; then
            install_symlink $HOME/bin/utmctl /Applications/UTM.app/Contents/MacOS/utmctl
        else
            printf "  ${red}ARGH I DON'T KNOW HOW TO LINK UTM$NC\n"
        fi
    fi

    if [ "$(whoami)" == "dcantrell" ]; then
        # need a slightly different config at work
        cat $CHECKOUT_DIR/dot-gitconfig | sed 's/david@cantrell.org.uk/david.cantrell@broadbean.com/' > $HOME/.gitconfig
    else
        install_symlink $HOME/.gitconfig         $CHECKOUT_DIR/dot-gitconfig
    fi

    which img2sixel >/dev/null 2>&1 && \
        install_symlink $HOME/bin/imgcat         $(which img2sixel)

    which hardlink >/dev/null 2>&1 && (
        if [[ "$(uname)" == "Darwin" ]]; then
            if [ "$(uname -p)" == "i386" ]; then
                install_hardlink /usr/local/share/man/man1/hardlink.1 /usr/local/opt/util-linux/share/man/man1/hardlink.1
            else
                install_hardlink /opt/homebrew/share/man/man1/hardlink.1 /opt/homebrew/opt/util-linux/share/man/man1/hardlink.1
            fi
        fi
    )

    which gcal >/dev/null 2>&1 || (
        if [[ "$(uname)" == "Darwin" ]]; then
            # different paths for homebrew on Intel and ARM
            gcal_binary="$( ((ls /opt/homebrew/opt/util-linux/bin/cal || ls /usr/local/opt/util-linux/bin/cal)|cat) 2>/dev/null )"
            if [[ "$gcal_binary" != "" ]]; then
                install_symlink $HOME/bin/gcal "$gcal_binary"
            else
                printf "${red}Install util-linux then run this script again to link 'gcal':$NC\n"
                printf "  brew install util-linux\n"
                printf "  ${CHECKOUT_DIR}/install.sh\n"
            fi
        fi
    )

    mkdir $HOME/.get_iplayer 2>/dev/null
    install_symlink $HOME/.get_iplayer/options   $CHECKOUT_DIR/get_iplayer/options

    (
        cd "$CHECKOUT_DIR/dot-config"
        [ ! -d "$HOME/.config" ] && mkdir "$HOME/.config"
        for file in $(find . -type f); do
            filename=$(basename $file)
            dirname=$(dirname $(echo $file|sed 's/^..//'))
            [ ! -d "$HOME/.config/$dirname" ] && mkdir -p "$HOME/.config/$dirname"
            if [[ "$filename" == "starship.toml" || "$dirname" == *direnv* ]]; then
                # need to copy this so we don't wake up the disk on every prompt
                copy_if_not_equal $CHECKOUT_DIR/dot-config/$dirname/$filename $HOME/.config/$dirname/$filename
            else
                install_symlink $HOME/.config/$dirname/$filename $CHECKOUT_DIR/dot-config/$dirname/$filename
            fi
            if [[ "$dirname" == "bat/syntaxes" ]]; then
                echo -n "Rebuilding bat cache ... "
                bat cache --build > /dev/null
                echo OK
            fi
        done
    )

    if [[ "$(uname)" == "Darwin" ]]; then
        mkdir $HOME/Library/KeyBindings 2>/dev/null || true
        copy_if_not_equal $CHECKOUT_DIR/karabiner/DefaultKeyBinding.dict $HOME/Library/KeyBindings/DefaultKeyBinding.dict

        mkdir $HOME/Documents/SwiftBar 2>/dev/null
        for i in $(ls swiftbar); do
            install_symlink $HOME/Documents/SwiftBar/$i $CHECKOUT_DIR/swiftbar/$i
        done
    fi

    grep perlbrew              ~/.profile >/dev/null 2>&1 || add 'source ~/perl5/perlbrew/etc/bashrc'
    grep HOME/.bash_completion ~/.profile >/dev/null 2>&1 || add '. $HOME/.bash_completion'
    grep HOME/.bash_functions  ~/.profile >/dev/null 2>&1 || add '. $HOME/.bash_functions'
    grep EDITOR                ~/.profile >/dev/null 2>&1 || add 'export EDITOR=`which vim 2>/dev/null || which vi`'
    grep SHELLCHECK_OPTS       ~/.profile >/dev/null 2>&1 || add 'export SHELLCHECK_OPTS=-C'
    grep LESS                  ~/.profile >/dev/null 2>&1 || add 'export LESS=-FRX'
    grep PS1                   ~/.profile >/dev/null 2>&1 || add "export PS1='\\h:\\w \$ '"
    grep FZF_DEFAULT_OPTS      ~/.profile >/dev/null 2>&1 || add_after fzf "export FZF_DEFAULT_OPTS=--no-mouse"
    grep 'shopt -s checkhash'  ~/.profile >/dev/null 2>&1 || add "shopt -s checkhash"

    grep MANPAGER              ~/.profile >/dev/null 2>&1 || add "export MANPAGER=\"$HOME/bin/man-prettifier\""

    grep PROMPT_COMMAND        ~/.profile >/dev/null 2>&1 || echo set PROMPT_COMMAND in .profile
    # this must be before direnv, starship etc, it sets the title in xterms etc
    # export PROMPT_COMMAND='echo -ne "\033]0;${HOSTNAME}: $(realpath .)\007"'

    grep QUOTING_STYLE         ~/.profile >/dev/null 2>&1 || add 'export QUOTING_STYLE=literal'
    grep -- --look-for-updates ~/.profile >/dev/null 2>&1 || add "$CHECKOUT_DIR/install.sh --look-for-updates"

    local perlbrew_line=$(grep -n perlbrew ~/.profile |sed 's/:.*//')
    local bash_functions_line=$(grep -n bash_functions ~/.profile |sed 's/:.*//')
    if [ $perlbrew_line -gt $bash_functions_line ]; then
        printf "${red}perlbrew should be loaded before my bash_functions$NC\n"
    fi
    wait
}

function add {
    local add="$1"

    echo "$add" >> ~/.profile
    printf "${green}Added $add to end of .profile${NC}\n"
}

function add_after {
    local lookfor="$1"
    local add="$2"

    cp $HOME/.profile "$HOME/.profile-$lookfor-backup"
    awk "{ print } /$lookfor/ { print \"$add\" }" < ~/.profile > ~/.$$ && \
      mv ~/.$$ ~/.profile && \
      printf "${green}Added $add to .profile after $lookfor$NC\n" &&
      printf "  backup at ~/.profile-$lookfor-backup\n"
}

function wtf {
    printf "${red}WTF!?!?!$NC\n"
}

function notimeout {
    shift
    "$@"
}

file_age() {
    local filename=$1
    if ! test -f $filename; then
        touch -t197001010101.01 $filename
    fi
    echo $(( $(date +%s) - $(
        if [[ "$(uname)" =~ ^OpenBSD$ ]]; then
            stat -f %m $filename
        elif [[ "$(uname)" =~ ^NetBSD$ ]]; then
            stat -f %m $filename
        else
            date -r $filename +%s
        fi
    ) ))
}

is_stale() {
    local filename=$1
    # older than a week?
    [ $(file_age $filename) -gt $(( 60*60*24*7 )) ]
}

function is_repo_up_to_date {
    local repo=$1; shift
    local branch=$1; shift
    local timeout_text=$1; shift
    local out_of_date_text=$1; shift
    local try_text=$1; shift

    if is_stale "$HOME/.$repo-repo-last-check"; then
        touch "$HOME/.$repo-repo-last-check"
        echo "checking $repo for updates"
        cd $repo
        $TIMEOUT 5 git fetch -q origin
        if [ "$?" != "0" ]; then
            echo
            printf "${red}${timeout_text}$NC\n"
            echo
        elif [ "$(git log -1 --pretty=format:%H origin/$BRANCH)" != "$(git log -1 --pretty=format:%H)" ]; then
            echo
            printf "${red}${out_of_date_text}$NC\n"
            printf "  Try:\n    ${green}${try_text}$NC\n"
            echo
        fi
    fi
}

function look_for_updates {
    cd $CHECKOUT_DIR

    for repo in configurations shellscripts perlscripts; do
        (
            cd $CHECKOUT_DIR/..
            [ ! -d "$repo" ] && git clone git@github.com:DrHyde/$repo.git

            local BRANCH=master

            is_repo_up_to_date $repo $BRANCH \
                "Timed out trying to talk to github to see if your $repo repo is up to date" \
                "Your $repo repo isn\'t the same as Github." \
                "$CHECKOUT_DIR/install.sh --update $repo"
        ) &
    done

    wait

    for wanted in dig tree img2sixel cpulimit hyperfine hardlink fzf ctags ngrok swiftbar karabiner duf diff-so-fancy trurl copilot; do
        if [[ "$wanted" == "ngrok" && "$(uname)" =~ ^(SunOS|NetBSD|OpenBSD)$ ]]; then
            true
        elif [[ "$wanted" == "karabiner" && "$(uname)" == "Darwin" ]]; then
            ps auxww|grep -v grep|grep -qi karabiner || \
            printf "${red}Install Karabiner: brew install --cask karabiner-elements$NC\n"
        elif [[ "$wanted" == "swiftbar" && "$(uname)" == "Darwin" ]]; then
            ps auxww|grep -v grep|grep -qi swiftbar || \
            printf "${red}Install SwiftBar: brew install swiftbar$NC\n"
        elif [[ "$(which $wanted 2>/dev/null)" == "" || "$(which $wanted 2>/dev/null)" == "no $wanted in"* ]]; then
            if [[ "$wanted" == "img2sixel" && "$(uname)" == "Darwin" ]]; then
                printf "${red}Install libsixel:\n  brew install libsixel$NC\n"
            elif [[ "$wanted" == "copilot" && "$(uname)" == "Darwin" ]]; then
                printf "${red}Install copilot:\n  brew install copilot-cli$NC\n"
            elif [[ "$wanted" == "hardlink" && "$(uname)" == "Darwin" ]]; then
                printf "${red}Install util-linux then link the 'hardlink' binary and manpage:\n"
                printf "  brew install util-linux\n"
                printf "  ${CHECKOUT_DIR}/install.sh\n"
                if [ "$(uname -p)" == "i386" ]; then
                    printf "  (cd /usr/local; ln -s ../opt/util-linux/bin/hardlink bin/hardlink)"
                else
                    printf "  (cd /opt/homebrew/bin; ln -s ../opt/util-linux/bin/hardlink hardlink)"
                fi
                printf "$NC\n"
                printf "  yes, that's util-linux, on a Mac"
            else
                printf "${red}Install '$wanted'$NC\n"
            fi
        elif [ "$wanted" == "fzf" ]; then
            grep fzf $HOME/.profile >/dev/null 2>&1 || \
              printf "${red}Install fzf keybindings in .profile (probably run /usr/local/opt/fzf/install)$NC\n"
        fi
    done
    echo

    # if copilot is installed, check for superpowers plugin and prompt to install it if needed
    if [[ "$(uname)" == "Darwin" && "$(which copilot)" != "" ]]; then
        # Need to have copilot's STDIN not be the terminal otherwise it eats what I type before
        # the prompt appears
        if ! copilot plugin list < /dev/null| grep -q 'superpowers@superpowers-marketplace' 2>/dev/null; then
            printf "${red}Install the Superpowers plugin for Copilot CLI:$NC\n"
            printf "  copilot plugin marketplace add obra/superpowers-marketplace\n"
            printf "  copilot plugin install superpowers@superpowers-marketplace\n"
        fi
        echo
    fi

    if [ "$(grep HOME/.bashrc $HOME/.profile)" == "" ]; then
        printf "${red}.profile needs to source .bashrc thus: $NC\n"
        cat << 'SOURCE_BASHRC_SNIPPET'
if [ -n "$BASH_VERSION" ]; then
    if [ -f "$HOME/.bashrc" ]; then
        . "$HOME/.bashrc"
    fi
fi
SOURCE_BASHRC_SNIPPET
        echo
    fi

    if [ "$(grep bash_functions $HOME/.profile)" == "" ]; then
        printf "${red}.profile needs to source bash functions, run install.sh$NC\n";
    fi
    if [ $( $SHELL -c 'echo $BASH_VERSINFO' ) -lt 5 ]; then
        printf "${red}Consider upgrading to bash 5$NC\n"
    fi
}

function install_symlink {
    LINK=$1
    FILE=$2
    (
        test -L $LINK
    ) || (
        test -e $LINK && (
            printf "$red$LINK already exists but isn't a symlink, leaving it alone$NC\n"
        )
    ) || (
        printf "${green}Create symlink from $LINK to $FILE$NC\n"
        ln -s $FILE $LINK
    )
}

function install_hardlink {
    NEW=$1
    SOURCE=$2

    source_inode=$(stat -f %i "$SOURCE" 2>/dev/null)
    new_inode=$(stat -f %i "$NEW" 2>/dev/null)
    if [[ "$new_inode" == "" ]]; then
        printf "${green}Create hard link from $SOURCE to $NEW$NC\n"
        ln "$SOURCE" "$NEW"
    elif [[ "$new_inode" != "$source_inode" ]]; then
        printf "${green}Delete incorrect $NEW$NC\n"
        rm "$NEW"
        printf "${green}Create hard link from $SOURCE to $NEW$NC\n"
        ln "$SOURCE" "$NEW"
    fi
}

function copy_if_not_equal {
    SOURCE=$1
    TARGET=$2
    if [[ "$(cksum $SOURCE|awk '{print $1}')" == "$( (cksum $TARGET|awk '{print $1}') 2>/dev/null )" ]]; then
        true
    else
        printf "${red}Updating $TARGET\n  from $SOURCE$NC\n"
        cp $SOURCE $TARGET
    fi
}

if [ "$UID" != "0" ]; then
    main "$@"
fi
