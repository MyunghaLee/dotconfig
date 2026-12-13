sudo apt install -y git git-crypt curl build-essential unzip net-tools
sudo apt install -y ttf-mscorefonts-installer fonts-noto-cjk fonts-urw-base35 fonts-liberation
sudo apt install -y inkscape
sudo apt install -y cargo
sudo apt install -y htop
sudo apt install -y libimage-exiftool-perl
sudo apt install -y distrobox
sudo apt install -y r-base r-cran-ggplot2 r-cran-svglite
sudo apt install -y dict dictd dict-wn

# ------------- FOR PC ----------------

sudo add-apt-repository ppa:avengemedia/danklinux
sudo add-apt-repository ppa:avengemedia/dms
curl -s https://repo.waydro.id | sudo bash
sudo apt update
sudo apt install -y waydroid bindfs
sudo apt install -y gnome-tweaks
sudo apt install -y nautilus-dropbox python3-nautilus python3-gi
sudo apt install -y niri wl-mirror dms
sudo apt install -y fcitx5 fcitx5-hangul fcitx5-config-qt fcitx5-frontend-all
sudo apt install -y wl-clipboard
sudo apt install -y showtime
sudo apt install -y flatpak && flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo apt install -y gnome-software-plugin-flatpak
sudo apt install -y libreoffice
sudo apt install -y ddcutil
sudo apt install -y gnome-calendar endeavour
sudo apt install -y remmina
sudo apt install -y zathura
sudo apt install -y geary
sudo apt install -y dankcalendar dux-files
