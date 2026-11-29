#!/bin/bash
source ./KeyGeneration.sh
REGION=ap-south-2

KEY_FILE="$HOME/.ssh/linuxSSHkey"

if [ ! -f "$KEY_FILE" ]; then
    ssh-keygen -t rsa -b 4096 -f "$KEY_FILE" -N ""
else
    echo "Key already exists at $KEY_FILE; skipping generation."
fi

#Query for VPC-ID
VPC_ID=$(aws ec2 describe-vpcs \
  --filters "Name=is-default,Values=true" \
  --query "Vpcs[0].VpcId" \
  --output text)

SG_NAME=Linux-SG

SG_ID=$(aws ec2 describe-security-groups \
    --filters "Name=group-name,Values=$SG_NAME" "Name=vpc-id,Values=$VPC_ID" \
    --query "SecurityGroups[0].GroupId" \
    --output text 2>/dev/null)

if [[ -n "$SG_ID" && "$SG_ID" != "None" ]]; then
    echo "Security Group exists (ID: $SG_ID)."
else
    echo "Security Group does NOT exist."
    # creating security group
    SG_ID=$(aws ec2 create-security-group \
        --group-name Linux-SG \
        --description "linux security group" \
        --vpc-id "$VPC_ID" \
        --region "$REGION" \
        --query 'GroupId' \
        --output text)

# Verify creation succeeded
if [ -z "$SG_ID" ]; then
    echo "Failed to create security group."
    exit 1
fi

echo "Successfully created Security Group with ID: $SG_ID"
fi



# 2. Add inbound rules (e.g., Allow SSH on port 22 and HTTP on port 80)
echo "Adding inbound rules..."

aws ec2 authorize-security-group-ingress \
    --group-id "$SG_ID" \
    --protocol tcp \
    --port 22 \
    --cidr 0.0.0.0/0 \
    --region "$REGION"

# creating 2023 linux server
Instance_ID=$(aws ec2 run-instances \
    --image-id resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
    --instance-type t3.micro \
    --key-name  linuxSSHkey\
    --security-group-ids "$SG_ID" \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=LINUX2023-Server}]')


PUBLIC_IP=$(aws ec2 describe-instances \
  --instance-ids "$Instance_ID" \
  --region "$REGION" \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)



# Connect to the EC2 instance
ssh -o "IdentitiesOnly=yes" -i "$KEY_PATH" "ec2-user@$PUBLIC_IP


