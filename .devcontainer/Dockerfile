FROM espressif/idf:release-v5.4

# Delete the ubuntu user that comes in the ubuntu base image as it causes UID/GID mapping issues
RUN userdel -r ubuntu

# Create a new user for the devcontainer
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m -s /bin/bash $USERNAME

# Install additional packages
RUN apt-get update && apt-get install -y bash-completion \
    && rm -rf /var/lib/apt/lists/*

# Install a mock version of udevadm (required by the ESP-IDF vscode extension)
COPY ./udevadm_mock.sh /usr/local/bin/udevadm
RUN chmod +x /usr/local/bin/udevadm

USER $USERNAME

# Set UTF-8 locale (needed by idf.py build command)
ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8

# Add get_idf as alias (expressif base image only does this for root)
RUN echo 'alias get_idf=". /opt/esp/idf/export.sh"' >> ~/.bashrc