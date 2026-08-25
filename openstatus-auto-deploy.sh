#!/usr/bin/env sh

#Prerequisites
#Docker and Docker Compose installed
#Git installed
#The Tinybird CLI (tb) — required for the analytics setup in Part 2


set -eu pipefail

main() {
    STATE_DIR=".openstatus"
    CONFIG_FILE="$STATE_DIR/config.env"
    SECRETS_FILE="$STATE_DIR/secrets.env"
    STATE_FILE="$STATE_DIR/state"

    # Create persistent state directory
    mkdir -p "$STATE_DIR"
    chmod 700 "$STATE_DIR"

    # Create state files
    touch "$CONFIG_FILE" "$SECRETS_FILE" "$STATE_FILE"
    chmod 600 "$CONFIG_FILE" "$SECRETS_FILE"

    # Load existing configuration
    . "$CONFIG_FILE"
    . "$SECRETS_FILE"

    save_config() {
        key="$1"
        value="$2"

        # Escape single quotes for safe shell parsing
        escaped_value=$(printf '%s' "$value" | sed "s/'/'\\\\''/g")

        if grep -q "^${key}=" "$CONFIG_FILE"; then
            sed -i "s|^${key}=.*|${key}='$escaped_value'|" "$CONFIG_FILE"
        else
            printf "%s='%s'\n" "$key" "$escaped_value" >> "$CONFIG_FILE"
        fi
    }

    # Test configuration persistence
    if [ -z "${DOMAIN:-}" ]; then
        printf "Enter your domain: "
        read -r DOMAIN

        save_config DOMAIN "$DOMAIN"
    fi

    printf '\n'
    printf 'Domain: %s\n' "$DOMAIN"




if [ -z "${INSTALL_MODE:-}" ]; then
	echo "What would you like to install?"
	echo "1) OpenStatus"
	echo "2) OpenStatus Private Location Probe"
	echo "3) Both"

	printf "Select [1-3]: "
	read -r choice
	
	case "$choice" in

		1)
			INSTALL_MODE="core"
			;;

		2)
			INSTALL_MODE="probe"
			;;
		3)
			INSTALL_MODE="both"
			;;
		*)
			echo "Invalid choice."
			exit 1
			;;
			
	esac

	save_config INSTALL_MODE "$INSTALL_MODE"
fi

echo "Installation mode: $INSTALL_MODE"

}





main "$@"
	#check git

	# echo "Welcome to the OpenStatus installer."
	# echo "Please enter your sudo password now:"
	# sudo -k
	# sudo -v
	# echo "Thanks! We'll take it from here :)"
	#
	# echo "Updating system..."
	# sudo apt-get -y update && sudo apt-get -y upgrade
	#
	# echo "Checking dependencies..."
	#
	#
	# if ! command -v git >/dev/null 2>&1; then
	# 	echo "Git is not installed. Installing Git..."
	# 	apt-get install git			
	# 	return 1
	# fi
	#
	# if ! command -v docker >/dev/null 2>&1; then
	# 	echo "Docker is not installed"
	# 	return 1
	# fi
	#
	# if ! docker compose version >/dev/null 2>&1; then
	# 	echo "Docker Compose plugin is not installed"
	# 	return 1
	# fi
	# check_dependencies
	#
	# echo "Starting OpenStatus setup..."


