.PHONY: install uninstall test help

help:
	@echo "Available commands:"
	@echo "  make install    - Install symlinks to \$$HOME/.local/bin"
	@echo "  make uninstall  - Remove installed symlinks from \$$HOME/.local/bin"
	@echo "  make test       - Check shell scripts syntax"

install:
	@./install.sh

uninstall:
	@./remove.sh

test:
	@echo "Checking bash script syntax..."
	@bash -n install.sh remove.sh git/*.sh ai/*.sh
	@echo "All syntax checks passed."
