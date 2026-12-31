# Loaded by fish from ~/.config/fish/conf.d
status is-interactive; or return
set -g fish_greeting
set -g fish_color_command a978ff
set -g fish_color_param f2f2f2
set -g fish_color_quote c4a2ff
set -g fish_color_comment 6a6a73
set -g fish_color_error f0718a
set -g fish_color_autosuggestion 6a6a73
type -q starship; and starship init fish | source
# Plain "fastfetch" shows the live ASCII globe. With options, or in a pipe, it is the normal program.
function fastfetch --wraps fastfetch
    if test (count $argv) -eq 0; and isatty stdout
        python3 -I ~/.config/fastfetch/globe.py
    else
        command fastfetch $argv
    end
end
