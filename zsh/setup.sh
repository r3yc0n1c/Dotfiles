#!/usr/bin/env bash

sudo apt update && sudo apt install -y curl git fzf eza zsh zsh-autosuggestions zsh-syntax-highlighting
chsh -s $(which zsh)

sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
