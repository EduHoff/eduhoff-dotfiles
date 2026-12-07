#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias vim='nvim'
PS1='[\u@\h \W]\$ '

custom_copy() {
    if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
        wl-copy
    else
        xclip -selection clipboard
    fi
}
alias copy=custom_copy



export PATH="$HOME/.local/bin:$PATH"
. "$HOME/.cargo/env"
export PATH="/opt/osxcross/target/bin:$PATH"

export PATH="$HOME/.cabal/bin:$HOME/.ghcup/bin:$PATH"

export CC_x86_64_apple_darwin=o64-clang
export CC_aarch64_apple_darwin=oa64-clang
export CXX_x86_64_apple_darwin=o64-clang++
export CXX_aarch64_apple_darwin=oa64-clang++

export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_NDK_ROOT="$ANDROID_HOME/ndk/$(ls -1 "$ANDROID_HOME/ndk" | sort -V | tail -n 1)"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
