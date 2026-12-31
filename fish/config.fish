### --- Appearance & Shell Init --- ###
# Disable the greeting
set -g fish_greeting ""

# Initialize Starship (Must be at the top)
starship init fish | source

# Run fastfetch on startup
if status is-interactive
    fastfetch
end

### --- Environment Variables --- ###
# Fish uses fish_add_path for a cleaner $PATH
fish_add_path $HOME/.local/bin
set -gx SUDO_EDITOR nvim

### --- Aliases --- ###
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias wp-stop='killall linux-wallpaperengine'
### --- Functions --- ###

# Wallpaper Engine Function (wp-show)
function wp-show
    set -l WP_ROOT "/home/Mokshagna/.local/share/Steam/steamapps/workshop/content/431960"
    set -l ID "3738432326"

    # Use the first argument if provided, otherwise use the default ID
    if count $argv > /dev/null
        set ID $argv[1]
    end

    # Kill existing process
    pkill -f linux-wallpaperengine 2>/dev/null

    # Run on NVIDIA for 3050 smoothness
    # Using 'nohup' and '&' for backgrounding in Fish
    begin
        set -x __NV_PRIME_RENDER_OFFLOAD 1
	set -x __GLX_VENDOR_LIBRARY_NAME nvidia
        set -x SteamAppId 0
        set -x SteamGameId 0
        set -x SDL_AUDIODRIVER dummy
	set -x LIBVA_DRIVER_NAME nvidia

        nohup linux-wallpaperengine "$WP_ROOT/$ID" \
            --layer background \
            --wayland \
            --silent \
            --fps 60 \
            --screen-root eDP-1 \
            --scaling fill \
            --shared-texture \
            --geometry 1920x1080 \
            --max-memory-usage 1024 >/dev/null 2>&1 &
    end
    disown
end

alias gamer='powerprofilesctl set performance'
alias silence='powerprofilesctl set power-saver'
alias batcheck='upower -i /org/freedesktop/UPower/devices/battery_BAT0'
alias bgm='mpv --volume=70 --no-video --shuffle --save-position-on-quit --watch-later-options-add=playlist-pos,curtime Music/J-POP+Outliers/ & disown'
alias clock-lock='sudo cpupower frequency-set -u 1.6GHz'
alias clock-unlock='sudo cpupower frequency-set -u 4.6GHz'
alias nv-lock='sudo nvidia-smi -lgc 210,1200'
alias nv-unlock='sudo nvidia-smi -rgc'


function wl-copy-file
    if test -f $argv[1]
        set -l absolute_path (realpath $argv[1])
        set -l mime (file --mime-type -b $absolute_path)

        # Check if it's an image (png, jpeg, webp, etc.)
        if string match -q "image/*" $mime
            # Convert and copy it as a raw image stream
            # We use 'convert' from ImageMagick to handle webp/jpeg to png conversion on the fly
            magick $absolute_path png:- | wl-copy --type image/png
            echo "Copied actual image data to clipboard!"
        else
            # For PDFs and other files, use the standard target URI list
            echo -n "file://$absolute_path" | wl-copy --type text/uri-list
            echo "Copied file stream reference ($mime)"
        end
    else
        echo "File not found!"
    end
end

function clock
    tty-clock -c -s -C 5 -b -f "%d %b %Y" $argv
end

function ex
    if test -f $argv[1]
        switch $argv[1]
            case '*.tar.bz2'
                tar -xjf $argv[1]
            case '*.tar.xz'
                tar -xvf $argv[1]
            case '*.tar.gz'
                tar -xzf $argv[1]
            case '*.bz2'
                bunzip2 $argv[1]
            case '*.rar'
                unrar x $argv[1]
            case '*.gz'
                gunzip $argv[1]
            case '*.tar'
                tar -xf $argv[1]
            case '*.tbz2'
                tar -xjf $argv[1]
            case '*.tgz'
                tar -xzf $argv[1]
            case '*.zip'
                unzip $argv[1]
            case '*.7z'
                7z x $argv[1]
            case '*'
                echo "'$argv[1]' cannot be extracted via ex"
        end
    else
        echo "'$argv[1]' is not a valid file"
    end
end
