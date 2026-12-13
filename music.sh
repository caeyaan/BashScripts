#!/usr/bin/env bash

MUSIC_DIR="/home/caeyaan/Music" # WARNING: don't forget to change this!

# This program gives you a super cool music selector, with shuffle
# The code for the ascii art is repeated because at the time i thought making a function in bash was too hard 

# Note that if you write something to the query and then press ctrl+s, it will shuffle only what matches the search (a poor man's playlists)

# Check dependencies
command -v mpv >/dev/null 2>&1 || {
    echo "mpv is not installed."
    exit 1
}

command -v fzf >/dev/null 2>&1 || {
    echo "fzf is not installed."
    echo "Install with: sudo apt install fzf"
    exit 1
}

# Build song list
mapfile -t songs < <(
    find "$MUSIC_DIR" -type f \( \
        -iname "*.mp3" -o \
        -iname "*.flac" -o \
        -iname "*.wav" -o \
        -iname "*.ogg" -o \
        -iname "*.opus" -o \
        -iname "*.m4a" \) | sort
)

while true; do
    # Show only filenames in fzf
    selected_name=$(
        for song in "${songs[@]}"; do
            basename "$song"
        done | fzf \
            --height=100% \
            --layout=reverse \
            --border \
            --prompt="🎵 Select song > " \
            --header="ENTER = play | CTRL+S = shuffle | CTRL+Q = quit" \
            --print-query \
            --expect=ctrl-s \
            --bind 'ctrl-q:abort'

    )

    # Extract query, key, and selected item
    query=$(head -n1 <<<"$selected_name")
    key=$(sed -n '2p' <<<"$selected_name")
    selected_name=$(sed -n '3p' <<<"$selected_name")

    # Handle shuffle keys
    case "$key" in
    ctrl-s)
        echo -e '\0033\0143'
        clear
        echo "
                 ⣀⣤⣶⣾⠿⠿⠛⠛⠛⠛⠛⠛⠛⠛⠻⢷⣶⣦⣄⠀⠀⠀⠀⠀⠀
            ⠀⠀⠀⢀⣼⣿⠟⠃⠀⠀⠀⣀⣠⣤⣤⣤⣤⣤⣀⡀⠀⠀⠘⠻⣧⡀⠀⠀⠀⠀
            ⠀⠀⢀⣾⡟⠁⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⠿⢿⣿⣦⡀⠀⠘⣷⣄⠀⠀⠀
            ⠀⠀⢸⣿⠁⠀⢰⡿⠃⣄⠘⢿⣿⣿⣿⣿⣿⠃⢠⡀⠈⢿⣿⡄⠀⠘⣿⡀⠀⠀
            ⠀⠀⢸⣿⡤⢶⣿⠃⣼⣿⣷⣄⠙⣿⣿⣿⠃⢠⣿⣿⣦⡀⠹⣷⠶⠶⣿⣧⡀⠀
            ⠀⣴⡟⠁⠀⣸⠃⣸⣿⣿⣿⣿⣧⣄⣀⣀⣀⣾⣿⣿⣿⣿⡆⢻⡄⠀⠀⠙⣿⡄
            ⢰⣿⠃⠀⢀⣿⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⠈⣧⠀⠀⠀⢹⡇
            ⢸⣿⠀⠀⢨⡟⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⢸⡀⠀⠀⠈⡿
            ⢸⣿⡀⠀⠸⡇⢸⣿⠋⠉⠹⣿⣿⣿⣿⣿⣿⣿⡿⠉⠈⠹⣿⠇⢸⡇⠀⢀⣼⡏
            ⠀⠻⣷⣤⣀⣷⠀⢿⣄⣀⣴⣿⡟⢻⡿⢿⡟⢻⣿⣤⣤⣼⠟⢀⣿⣧⣴⠿⠋⠀
            ⠀⠀⠀⠙⠛⢻⣷⠀⠙⢻⣿⣿⣿⣬⣴⣶⣤⣾⣿⣿⡟⠁⢠⣿⠋⠀⠀⠀⠀⠀
            ⠀⠀⠀⠀⠀⠀⠙⠷⣦⣤⣄⣉⣉⠋⠙⠋⠙⠋⣉⣁⣠⣴⠿⠋⠀⠀⠀⠀⠀⠀
            ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠙⠛⠛⠛⠛⠛⠿⠿⠟⠛⠋⠁⠀⠀⠀⠀⠀⠀⠀⠀
"
        echo "Shuffle triggered!"

        mapfile -t matches < <(
            printf '%s\n' "${songs[@]}" |
                fzf --filter="$query"
        )

        if ((${#matches[@]})); then
            mpv --shuffle --no-audio-display "${matches[@]}"
        else
            echo "No songs match the search."
            read -r -p "Press Enter to continue..."
        fi

        continue
        ;;
    esac

    # Exit on q or ESC
    [ -z "$selected_name" ] && clear && exit 0

    # Match selected filename back to full path
    for song in "${songs[@]}"; do
        if [[ "$(basename "$song")" == "$selected_name" ]]; then
            selected="$song"
            break
        fi
    done

    echo -e '\0033\0143'
    clear
    echo "
    ⠀⠀⠀⠀⠀⣀⣤⣶⣾⠿⠿⠛⠛⠛⠛⠛⠛⠛⠛⠻⢷⣶⣦⣄⠀⠀⠀⠀⠀⠀
    ⠀⠀⠀⢀⣼⣿⠟⠃⠀⠀⠀⣀⣠⣤⣤⣤⣤⣤⣀⡀⠀⠀⠘⠻⣧⡀⠀⠀⠀⠀
    ⠀⠀⢀⣾⡟⠁⠀⢀⣴⣾⣿⣿⣿⣿⣿⣿⣿⣿⠿⢿⣿⣦⡀⠀⠘⣷⣄⠀⠀⠀
    ⠀⠀⢸⣿⠁⠀⢰⡿⠃⣄⠘⢿⣿⣿⣿⣿⣿⠃⢠⡀⠈⢿⣿⡄⠀⠘⣿⡀⠀⠀
    ⠀⠀⢸⣿⡤⢶⣿⠃⣼⣿⣷⣄⠙⣿⣿⣿⠃⢠⣿⣿⣦⡀⠹⣷⠶⠶⣿⣧⡀⠀
    ⠀⣴⡟⠁⠀⣸⠃⣸⣿⣿⣿⣿⣧⣄⣀⣀⣀⣾⣿⣿⣿⣿⡆⢻⡄⠀⠀⠙⣿⡄
    ⢰⣿⠃⠀⢀⣿⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⠈⣧⠀⠀⠀⢹⡇
    ⢸⣿⠀⠀⢨⡟⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⢸⡀⠀⠀⠈⡿
    ⢸⣿⡀⠀⠸⡇⢸⣿⠋⠉⠹⣿⣿⣿⣿⣿⣿⣿⡿⠉⠈⠹⣿⠇⢸⡇⠀⢀⣼⡏
    ⠀⠻⣷⣤⣀⣷⠀⢿⣄⣀⣴⣿⡟⢻⡿⢿⡟⢻⣿⣤⣤⣼⠟⢀⣿⣧⣴⠿⠋⠀
    ⠀⠀⠀⠙⠛⢻⣷⠀⠙⢻⣿⣿⣿⣬⣴⣶⣤⣾⣿⣿⡟⠁⢠⣿⠋⠀⠀⠀⠀⠀
    ⠀⠀⠀⠀⠀⠀⠙⠷⣦⣤⣄⣉⣉⠋⠙⠋⠙⠋⣉⣁⣠⠴⠿⠋⠀⠀⠀⠀⠀⠀
    ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠙⠛⠛⠛⠛⠛⠿⠿⠟⠛⠋⠁⠀⠀⠀⠀⠀⠀⠀⠀"
    echo "Now Playing:"
    echo "$selected_name"
    echo

    mpv --no-video "$selected"

    clear
done

why does it crash when i do ctrl+s
