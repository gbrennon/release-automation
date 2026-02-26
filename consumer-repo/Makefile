.PHONY: test coverage check-coverage clean release release-minor release-major

all: test

# Points to the shared release-automation scripts.
# During development, clone gbrennon/release-automation alongside this repo.
# Once validated, pin to a specific tag or commit ref via a submodule or direct path.
RELEASE_SCRIPTS ?= ../release-automation/scripts

# --- Release targets ---
#
# Bump patch version:  1.2.3 → 1.2.4
# Add RC=1 for a release candidate:  1.2.4-rc1, 1.2.4-rc2, ...
release:
	@$(RELEASE_SCRIPTS)/preflight.sh
	@RC=$(RC) $(RELEASE_SCRIPTS)/release.sh patch

# Bump minor version:  1.2.3 → 1.3.0
release-minor:
	@$(RELEASE_SCRIPTS)/preflight.sh
	@RC=$(RC) $(RELEASE_SCRIPTS)/release.sh minor

# Bump major version:  1.2.3 → 2.0.0
release-major:
	@$(RELEASE_SCRIPTS)/preflight.sh
	@RC=$(RC) $(RELEASE_SCRIPTS)/release.sh major

# --- Dev targets ---

test:
	@echo "Running tests..."
	@echo "No tests configured yet"

coverage:
	@echo "Running coverage..."
	@echo "No coverage configured yet"

check-coverage:
	@echo "Checking coverage..."
	@echo "No coverage check configured yet"

clean:
	@echo "Cleaning up..."
	@echo "Clean complete"
