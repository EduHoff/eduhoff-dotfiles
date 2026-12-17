#
# ~/.bashrc
#

[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias vim='nvim'
alias vi='nvim'
alias se='sudoedit'
PS1='[\u@\h \W]\$ '

custom_copy() {
    if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
        wl-copy
    else
        xclip -selection clipboard
    fi
}
alias copy=custom_copy

export SUDO_EDITOR="nvim"
export CC_x86_64_apple_darwin=o64-clang
export CC_aarch64_apple_darwin=oa64-clang
export CXX_x86_64_apple_darwin=o64-clang++
export CXX_aarch64_apple_darwin=oa64-clang++

export ANDROID_HOME="$HOME/Android/Sdk"
if [ -d "$ANDROID_HOME/ndk" ]; then
    latest_ndk="$(ls -1 "$ANDROID_HOME/ndk" 2>/dev/null | sort -V | tail -n 1)"
    [ -n "$latest_ndk" ] && export ANDROID_NDK_ROOT="$ANDROID_HOME/ndk/$latest_ndk"
fi

prepend_paths=(
    "$HOME/.local/bin"
)

append_paths=(
    "$HOME/.cargo/bin"
    "/opt/osxcross/target/bin"
    "$HOME/.cabal/bin"
    "$HOME/.ghcup/bin"
    "$ANDROID_HOME/platform-tools"
)

for dir in "${prepend_paths[@]}"; do
    [ -d "$dir" ] && [[ ":$PATH:" != *":$dir:"* ]] && PATH="$dir:$PATH"
done

for dir in "${append_paths[@]}"; do
    [ -d "$dir" ] && [[ ":$PATH:" != *":$dir:"* ]] && PATH="$PATH:$dir"
done
export PATH
unset prepend_paths append_paths dir latest_ndk
