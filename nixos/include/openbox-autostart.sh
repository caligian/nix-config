tint2 &
feh --bg-fill ~/Downloads/wallpaper.jpg &

if xrandr --query | grep -q "^HDMI-1 connected"; then
  xrandr --output DP-1 --auto --primary --output HDMI-1 --auto --right-of DP-1
else
  xrandr --output DP-1 --auto --primary
fi

