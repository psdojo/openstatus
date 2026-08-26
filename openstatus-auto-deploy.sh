#!/usr/bin/env sh

#Prerequisites
#Docker and Docker Compose installed
#Git installed
#The Tinybird CLI (tb) — required for the analytics setup in Part 2

set -eu

main() {
	STATE_DIR=".openstatus"
	OPENSTATUS_DIR="./openstatus"
	CONFIG_FILE="$STATE_DIR/config.env"
	SECRETS_FILE="$STATE_DIR/secrets.env"

	# Create persistent state directory
	mkdir -p "$STATE_DIR"
	chmod 700 "$STATE_DIR"

	# Create state files
	touch "$CONFIG_FILE" "$SECRETS_FILE"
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
			printf "%s='%s'\n" "$key" "$escaped_value" >>"$CONFIG_FILE"
		fi

	}

	save_secret() {

		key="$1"
		value="$2"

		escaped_value=$(printf '%s' "$value" | sed "s/'/'\\\\''/g")

		if grep -q "^${key}=" "$SECRETS_FILE"; then
			sed -i "s|^${key}=.*|${key}='$escaped_value'|" "$SECRETS_FILE"
		else
			printf "%s='%s'\n" "$key" "$escaped_value" >>"$SECRETS_FILE"
		fi

	}

	generate_base_config() {

		if [ -z "${DOMAIN:-}" ]; then
			printf "Domain: "
			read -r DOMAIN
			save_config DOMAIN "$DOMAIN"
		fi

		if [ -z "${SELF_HOST:-}" ]; then
			SELF_HOST="true"
			save_config SELF_HOST "$SELF_HOST"
		fi

		if [ -z "${NEXT_PUBLIC_URL:-}" ]; then
			NEXT_PUBLIC_URL="https://$DOMAIN"
			save_config NEXT_PUBLIC_URL "$NEXT_PUBLIC_URL"
		fi

		if [ -z "${NODE_ENV:-}" ]; then
			NODE_ENV="production"
			save_config NODE_ENV "$NODE_ENV"

		fi
	}

	configure_core() {

		echo
		echo "OpenStatus Core configuration"
		echo

		if [ -z "${RESEND_API_KEY:-}" ]; then
			printf "Resend API key: "
			read -r RESEND_API_KEY
			save_secret RESEND_API_KEY "$RESEND_API_KEY"
		fi
	}

	configure_probe() {

		echo
		echo "OpenStatus Probe configuration"
		echo

		if [ -z "${OPENSTATUS_KEY:-}" ]; then
			printf "OpenStatus key: "
			read -r OPENSTATUS_KEY
			save_secret OPENSTATUS_KEY "$OPENSTATUS_KEY"
		fi

		if [ -z "${OPENSTATUS_INGEST_URL:-}" ]; then
			printf "OpenStatus ingest URL: "
			read -r OPENSTATUS_INGEST_URL
			save_config OPENSTATUS_INGEST_URL "$OPENSTATUS_INGEST_URL"
		fi
	}

	check_prerequisites() {

		if ! command -v git >/dev/null 2>&1; then
			echo "Git is not installed. Installing Git..."
			apt-get install git
			return 1
		fi

		if ! command -v docker >/dev/null 2>&1; then
			echo "Docker is not installed"
			return 1
		fi

		if ! docker compose version >/dev/null 2>&1; then
			echo "Docker Compose plugin is not installed"
			return 1
		fi

		if [ "$INSTALL_MODE" = "core" ] || [ "$INSTALL_MODE" = "both" ]; then
			command -v tb >/dev/null 2>&1 || {
				echo "Tinybird CLI is not installed."
				exit 1
			}
		fi

	}

	check_core() {
		services="
		libsql
		tinybird-local
		workflows
		server
		private-location
		dashboard
		status-page
		"

		for service in $services; do
			status=$(
				docker compose \ 
				-f "$OPENSTATUS_DIR/docker-compose.yaml" \ 
				ps -a --format '{{.Service}}|{{.State}}|{{.Health}}|{{.ExitCode}}' \ 
				"$service"
			)

			case "$status" in
			"$service|running|healthy|"*) ;;
			*)
				return 1
				;;
			esac
		done

		exit_code=$(
			docker compose \ 
			-f "$OPENSTATUS_DIR/docker-compose.yaml" \ 
			ps -a --format '{{.ExitCode}}' \ 
			db-migrate
		)

		[ "$exit_code" = "0"]
		return 0

	}

	if check_core; then
		echo "OpenStatus core is healthy."
	else
		echo "OpenStatus core  requires installation."
	fi

	echo "What would you like to install?"
	echo "1) OpenStatus"
	echo "2) OpenStatus Private Location Probe"
	echo "3) Both"

	printf "Select [1-3]: "
	read -r choice

	case "$choice" in

	1) INSTALL_MODE="core" ;;
	2) INSTALL_MODE="probe" ;;
	3) INSTALL_MODE="both" ;;
	*)
		echo "Invalid choice."
		exit 1
		;;
	esac

	case "$INSTALL_MODE" in

	core)
		generate_base_config
		configure_core
		;;

	probe)
		configure_probe
		;;

	both)
		generate_base_config
		configure_core
		configure_probe
		;;

	esac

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
# check_dependencies
#
# echo "Starting OpenStatus setup..."
