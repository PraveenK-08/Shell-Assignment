#!/bin/bash

KEY_NAME="${KEY_NAME:-linuxSSHkey}"
TARGET_REGION="${TARGET_REGION:-ap-south-2}"
KEY_PATH="$HOME/.ssh/${KEY_NAME}"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [ ! -f "${KEY_PATH}" ]; then
    ssh-keygen -t rsa -b 4096 -m PEM -f "${KEY_PATH}" -N "" -C "${KEY_NAME}"
else
    echo "Local private key already exists at ${KEY_PATH}; skipping generation."
fi

chmod 400 "${KEY_PATH}"

if ! aws ec2 describe-key-pairs --region "${TARGET_REGION}" --key-names "${KEY_NAME}" >/dev/null 2>&1; then
    aws ec2 import-key-pair \
      --region "${TARGET_REGION}" \
      --key-name "${KEY_NAME}" \
      --public-key-material "fileb://${KEY_PATH}.pub" >/dev/null
    echo "Key pair '${KEY_NAME}' imported to ${TARGET_REGION}."
else
    echo "Key pair '${KEY_NAME}' already exists in ${TARGET_REGION}."
fi