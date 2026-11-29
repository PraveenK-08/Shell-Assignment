#!/bin/bash

KEY_NAME="Linux 2023 key"
KEY_PATH="$HOME/.ssh/$KEY_NAME"
REGION="us-east-1"

# 1. Generate an Ed25519 key pair non-interactively with no passphrase
ssh-keygen -t ed25519 -f "$KEY_PATH" -N "" -C "$KEY_NAME"

# 2. Import the public key into AWS EC2
aws ec2 import-key-pair \
    --key-name "$KEY_NAME" \
    --public-key-material "fileb://${KEY_PATH}.pub" \
    --region "$REGION"

echo "Local key generated at $KEY_PATH and imported to AWS as '$KEY_NAME'"
