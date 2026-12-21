.PHONY: smoke
smoke:
	@test -f README.md && test -f LICENSE && test -f SECURITY.md
	@test -f project.godot && test -d Scenes && test -d Scripts
	@echo 'godot-rpg-template smoke ok'
