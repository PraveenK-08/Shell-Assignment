#!/bin/bash
set -euo pipefail

KEY_NAME="linuxSSHkey"
AWS_REGION="us-east-1"
KEY_PATH="$HOME/.ssh/${KEY_NAME}"

# 1. Generate a FIPS-compliant 4096-bit RSA key pair (PEM format for OpenSSH compatibility)
ssh-keygen -t rsa -b 4096 -m PEM -f "${KEY_PATH}" -N "" -C "${KEY_NAME}"

# 2. Restrict permissions on the private key
chmod 400 "${KEY_PATH}"

# 3. Import the public key into AWS EC2
aws ec2 import-key-pair \
  --region "${AWS_REGION}" \
  --key-name "${KEY_NAME}" \
  --public-key-material "fileb://${KEY_PATH}.pub"

echo "FIPS-compliant key pair '${KEY_NAME}' generated at ${KEY_PATH} and imported to ${AWS_REGION}."
