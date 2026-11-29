#!/bin/bash
REGION=us-east-1

#Query for VPC-ID
VPC_ID=$(aws ec2 describe-vpcs \
  --filters "Name=is-default,Values=true" \
  --query "Vpcs[0].VpcId" \
  --output text)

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

