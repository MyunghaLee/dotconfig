# ------------- FOR PC ----------------
sudo add-apt-repository ppa:avengemedia/danklinux
sudo add-apt-repository ppa:avengemedia/dms
curl -s https://repo.waydro.id | sudo bash
sudo apt update
sudo apt install -y distrobox waydroid bindfs
sudo apt install -y niri wl-mirror dms fcitx5 fcitx5-hangul fcitx5-config-qt fcitx5-frontend-all showtime dankcalendar dux-files ddcutil libreoffice remmina zathura
sudo apt install -y gnome-tweaks nautilus-dropbox python3-nautilus python3-gi gnome-calendar endeavour
sudo apt install -y flatpak gnome-software-plugin-flatpak && flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# --------- FOR PAPER WORK ------------
sudo apt install -y inkscape r-base r-cran-ggplot2 r-cran-svglite dict dictd dict-wn
sudo apt install -y ttf-mscorefonts-installer fonts-noto-cjk fonts-urw-base35 fonts-liberation

# ----------- FOR SERVER --------------
sudo apt install -y git git-crypt curl build-essential unzip net-tools cargo htop libimage-exiftool-perl wl-clipboard
