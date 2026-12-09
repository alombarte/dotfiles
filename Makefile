.PHONY: all install packages dotfiles secrets test

all: packages dotfiles secrets

install: all

packages:
	bash packages/install.sh

dotfiles:
	# Real dirs first, so stow links the files inside and never the whole dir
	mkdir -p ~/.ssh ~/.config/Code/User
	chmod 700 ~/.ssh
	stow -v editors git term ssh
	# Tilix settings
	./term/tilix.sh load

secrets:
	./secrets.sh pull

test:
	./test.sh
