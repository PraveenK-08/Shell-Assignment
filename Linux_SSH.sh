#!/bin/bash
set -euo pipefail

REGION="ap-south-2"
KEY_NAME="linuxSSHkey"
SG_NAME="Linux-SG"

export KEY_NAME
export TARGET_REGION="$REGION"
source ./KeyGeneration.sh

VPC_ID=$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=is-default,Values=true" \
  --query "Vpcs[0].VpcId" \
  --output text)

if [[ -z "$VPC_ID" || "$VPC_ID" == "None" ]]; then
    echo "No default VPC found in $REGION."
    exit 1
fi

SG_ID=$(aws ec2 describe-security-groups \
    --region "$REGION" \
    --filters "Name=group-name,Values=$SG_NAME" "Name=vpc-id,Values=$VPC_ID" \
    --query "SecurityGroups[0].GroupId" \
    --output text 2>/dev/null || true)

if [[ -n "$SG_ID" && "$SG_ID" != "None" ]]; then
    echo "Security Group exists (ID: $SG_ID)."
else
    echo "Security Group does NOT exist. Creating..."
    SG_ID=$(aws ec2 create-security-group \
        --region "$REGION" \
        --group-name "$SG_NAME" \
        --description "linux security group" \
        --vpc-id "$VPC_ID" \
        --query 'GroupId' \
        --output text)
    echo "Successfully created Security Group with ID: $SG_ID"

    echo "Adding inbound SSH rule on port 22..."
    aws ec2 authorize-security-group-ingress \
        --region "$REGION" \
        --group-id "$SG_ID" \
        --protocol tcp \
        --port 22 \
        --cidr 0.0.0.0/0 >/dev/null
fi

echo "Launching Amazon Linux 2023 instance in $REGION..."
Instance_ID=$(aws ec2 run-instances \
    --region "$REGION" \
    --image-id resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
    --instance-type t3.micro \
    --key-name "$KEY_NAME" \
    --security-group-ids "$SG_ID" \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=LINUX2023-Server}]' \
    --query 'Instances[0].InstanceId' \
    --output text)

echo "Instance ID: $Instance_ID. Waiting for running state..."
aws ec2 wait instance-running --region "$REGION" --instance-ids "$Instance_ID"

PUBLIC_IP=$(aws ec2 describe-instances \
  --region "$REGION" \
  --instance-ids "$Instance_ID" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)

echo "Connecting to ec2-user@$PUBLIC_IP..."
ssh -o "IdentitiesOnly=yes" -i "$KEY_PATH" "ec2-user@$PUBLIC_IP"