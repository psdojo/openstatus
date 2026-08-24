#!/usr/bin/env bash

#Prerequisites

#Docker and Docker Compose installed
#Git installed
#The Tinybird CLI (tb) — required for the analytics setup in Part 2


set -euo pipefail

main() {

	#check git

	echo "Welcome to the OpenStatus installer."
	echo "Please enter your sudo password now:"
	sudo -k
	sudo -v
	echo "Thanks! We'll take it from here :)"

	echo "Updating system..."
	sudo apt-get -y update && sudo apt-get -y upgrade
	
	echo "Checking dependencies..."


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
	check_dependencies

	echo "Starting OpenStatus setup..."
}

main "@#"
