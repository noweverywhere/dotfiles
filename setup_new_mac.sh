set -e

# colors
red='\033[0;31m'
green='\033[0;32m'
cyan='\033[0;36m'
reset='\033[0m'

printf "%b\n" "${red}This is red text${reset}"

function print_line() {
  printf "%b\n" $1
}

read -p "Don't foget to install Magnet to snap windows to the edges:
https://itunes.apple.com/au/app/magnet/id441258766?mt=12
(hit enter to continue)"

# download nerd fonts

if ! command -v brew >/dev/null 2>&1; then
  echo "installing homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Ensure brew is available in this shell after fresh install.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

echo "install brew dependencies"
# Keep brew dependencies inline on purpose so this script remains a single file
# that can be fetched via curl/wget and run directly on a new machine.
cat <<BREW_DEPS > Brewfile
brew "git"
brew "direnv"
brew "vim"
# brew "rbenv"
brew "tree"
brew "tmux"
brew "jq"
brew "rg"
# brew "nvm" # consider using mise instead
brew "git-flow"
brew "fzf"
brew "bat"
brew "bash-completion"
brew "wget"
brew "nnn"
brew "neovim"
brew "postgresql"
brew "redis"
brew "awscli"
brew "asimov"
cask "slack"
cask "iterm2"
cask "1password"
cask "tunnelblick"
cask "firefox"
cask "visual-studio-code"
cask "karabiner-elements"
brew "font-hack-nerd-font"
BREW_DEPS
brew bundle
cat <(echo "# Don't modify this file directly. Instead edit setup_new_mac.sh") Brewfile > Brewfile.tmp
mv Brewfile{.tmp,}
# Install puma-dev as a launchd agent
#

print_line "${cyan}Enable Hack Nerd Font in iTerm2 as your non-ascii font${reset}" 
print_line "iTerm2 -> Preferences -> Profiles -> Text -> Non-ASCII Font -> Hack Nerd Font"
read -n 1 -s -r -p "Press any key to continue"

pip3 install diff-highlight

# for postgres shell to work with command `psql` you need a db name after $USER
# the below command creates that db.
# createdb

# read "Will you be using heroku on this machine?(y/n)" USE_HEROKU
# if [[ $USE_HEROKU == "y" || $USE_HEROKU == "Y" || $USE_HEROKU == "yes" || $USE_HEROKU == "Yes" ]]
# then
#   brew tap heroku/brew
#   brew install heroku
# fi

SSH_DIR="/Users/$USER/.ssh/"
if [ ! -d $SSH_DIR ]; then
  echo "Setup SSH Keys"
  mkdir ~/.ssh
  pushd ~/.ssh
  ssh-keygen -t rsa -b 4096 -C "marinus@noweveryhere.ca"
  popd

  echo -n "Hit enter to automatically copy ssh key into clipboard and to paste it into github"
  pbcopy < ~/.ssh/id_rsa.pub
  open -a "Google Chrome" https://github.com/settings/keys
else
  echo "~/.ssh already exists so we assume the keys are already set up"
fi


DOTFILES_DIR="/Users/$USER/code/personal/dotfiles/"
if [ ! -d $DOTFILES_DIR ]; then
  echo "About to clone dotfiles from git"
  mkdir -p ~/code/personal
  pushd ~/code/personal
  git clone git@github.com:noweverywhere/dotfiles.git
  popd
else
  BRANCH=$(git rev-parse --abbrev-ref HEAD)
  if [[ "$BRANCH" != "master" ]]; then
    echo "make sure dotfiles at $DOTFILES_DIR are on master branch";
    exit 1;
  fi
  echo "updating dotfiles"
  pushd $DOTFILES_DIR
  git pull
fi
$DOTFILES_DIR/install.sh

# below repo is to disable bluetooth when computer goes to sleep
# git clone git@github.com:alb12-la/KBOS.git

echo "Put screenshots in ~/screenshots/ instead of ~/Desktop to  keep things tidy"
mkdir -p ~/screenshots
defaults write com.apple.screencapture location ~/screenshots

echo "setup vim config"
# https://github.com/junegunn/vim-plug
curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

cat | vim - <<EOF
" Below are the steps you need to perform to set up vim
" Note lines starting with the following charachters:
" '"' are comments/instructions
" ':' are vim commands
" '!' are shell commands)

:PlugInstall "to install plugins

" Below are the steps to compile command-t when managing plugins with Plug

:ruby puts RUBY_VERSION
"remember ruby version printed above, you will need replace
"ruby_version below with it

!pushd ~/.vim/plugged/Command-T/ruby/command-t/ext/command-t
# !rbenv use ruby_version
!ruby extconf.rb
!make
!popd
EOF

echo "you got to the spot after vim"

mkdir ~/code/vendor
git clone git@github.com:alb12-la/KBOS.git ~/code/vendor/kbos
cd ~/code/vendor/kbos/
git checkout b696696
chmod +x install.sh

npm install -g git-checkout-interactive

$(brew --prefix)/opt/fzf/install

# files that need to be copied from old computer
# rails apps config/master.key
# .envrc files for different projects
# vpn config files

echo "DONE 🙌"
