#!/usr/bin/env fish

set VAULT "$HOME/Documents/Obsidian/Caeyaan/" # CHANGE THIS!

set DAILY "$VAULT/Daily/$(date +%Y)/$(date +%m)/$(date +%d).md"
set TEMPLATE $VAULT/Daily/Daily\(TEMPLATE\).md # Change this too probably!

clear
printf '\e[38;2;137;180;250m-- Obsidian CLI --\e[0m\n'
echo "[d] daily [s] search notes [n] new"
read --prompt-str '> ' --nchars 1 response

switch $response
  case d
    if not test -e "$DAILY"
      cat "$TEMPLATE" > "$DAILY"
    end
    nvim "$DAILY"

  case s
    set selected (
        cd "$VAULT"
        fd --type f --extension md | fzf
    )

    if test -n "$selected"
        nvim "$VAULT/$selected"
    end
  case n
    read --prompt-str='new .md name: ' note_name
    nvim "$VAULT/$note_name.md"
end
