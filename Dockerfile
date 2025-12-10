# Base Ubuntu
FROM ubuntu:22.04

# Installer les dépendances
RUN apt-get update && apt-get install -y \
    openbox \
    firefox \
    qemu qemu-system-x86 \
    neofetch \
    kitty \
    wget \
    python3 \
    python3-pip \
    dbus-x11 \
    x11-xserver-utils \
    xterm \
    supervisor \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Installer noVNC et websockify
RUN pip3 install websockify
RUN git clone https://github.com/novnc/noVNC.git /home/user/noVNC

# Créer un utilisateur non-root
RUN useradd -m user && echo "user:user" | chpasswd && adduser user sudo
USER user
WORKDIR /home/user

# Créer un script de lancement
RUN echo '#!/bin/bash\n\
# Lancer Xvfb pour émuler un affichage virtuel\n\
Xvfb :1 -screen 0 1280x720x24 &\n\
export DISPLAY=:1\n\
# Démarrer Openbox\n\
openbox-session &\n\
# Lancer Firefox\n\
firefox &\n\
# Lancer websockify pour noVNC sur le port 6080\n\
/home/user/noVNC/utils/novnc_proxy --vnc localhost:5901 --listen 6080' > /home/user/start.sh

RUN chmod +x /home/user/start.sh

# Exposer le port web de noVNC
EXPOSE 6080

# Lancer le script
CMD ["/home/user/start.sh"]
