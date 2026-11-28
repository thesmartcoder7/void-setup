#!/usr/bin/bash

FOLDER=~/.config/void-setup/wallpapers
SCRIPT=~/.config/void-setup/scripts/pywal16.sh

menu(){
  if command -v nsxiv >/dev/null; then 
			CHOICE=$(nsxiv -otb $FOLDER/*)
	else 
			CHOICE=$(echo -e "Random\n$(command ls -v $FOLDER)" | dmenu -c -l 15 -i -p "Wallpaper: ")
	fi

  case $CHOICE in
    *.*) wal -i "$CHOICE" -o $SCRIPT;;
    *) exit 0 ;;
  esac
}

case "$#" in
  0) menu ;;
  1) wal -i "$1" -o $SCRIPT ;;
  2) wal -i "$1" --theme $2 -o $SCRIPT ;;
  *) exit 0 ;;
esac
