#!/bin/bash
KEY_NAME="AWS_LINUX_KEY"
KEY_PATH="$HOME/.ssh/$KEY_NAME"

# Create .ssh directory if it doesn't exist
mkdir -p "$HOME/.ssh"

# Generate Ed25519 key pair without prompts
ssh-keygen -t ed25519 -f "$KEY_PATH" -N "" -C "$KEY_NAME"

# Ensure strict permissions on the private key
chmod 400 "$KEY_PATH"
