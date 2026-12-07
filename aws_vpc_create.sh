#!/bin/bash

##############################
#Create VPC in AWS
# -Create VPC
# -Create public subnet

# Verify if user has AWS installed, user might be using mac, windows or linux.
# Verify if user has AWS CLI installed and configured with appropriate credentials.
# make the script to take 2 command line arguments when it will run, "create" to create vpc and subnet and "delete" to delete vpc and subnet.
################################

# Variables
VPC_CIDR="10.0.0.0/16"
SUBNET_CIDR="10.0.1.0/24"
REGION="ap-south-1"
VPC_NAME="MyVPC"
SUBNET_NAME="MyPublicSubnet"
Subnet_AZ="ap-south-1a"

# Verify if AWS CLI is installed
if ! command -v aws &> /dev/null
then
    echo "AWS CLI could not be found. Please install AWS CLI and configure it with your credentials."
    exit 1
fi 

#Verify if AWS CLI is configured
if ! aws sts get-caller-identity &> /dev/null
then
    echo "AWS CLI is not configured. Please configure it with your credentials."
    exit 1
fi

# Check command line arguments
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 {create|delete}"
    exit 1
fi

# Create VPC and Subnet
if [ "$1" == "create" ]; then
    # Create VPC
    VPC_ID=$(aws ec2 create-vpc --cidr-block $VPC_CIDR --region $REGION --query 'Vpc.VpcId' --output text)
    echo "VPC created with ID: $VPC_ID"

    # Create Subnet
    SUBNET_ID=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block $SUBNET_CIDR --availability-zone $Subnet_AZ --region $REGION --query 'Subnet.SubnetId' --output text)
    echo "Subnet created with ID: $SUBNET_ID"
fi

# Delete VPC and Subnet
if [ "$1" == "delete" ]; then
    # Get VPC ID by name
    VPC_ID=$(aws ec2 describe-vpcs --filters "Name=tag:Name,Values=$VPC_NAME" --query 'Vpcs[0].VpcId' --output text)
    if [ -z "$VPC_ID" ]; then
        echo "VPC with name $VPC_NAME not found."
        exit 1
    fi

    # Get Subnet ID by name
    SUBNET_ID=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=$SUBNET_NAME" --query 'Subnets[0].SubnetId' --output text)
    if [ -z "$SUBNET_ID" ]; then
        echo "Subnet with name $SUBNET_NAME not found."
        exit 1
    fi

    # Delete Subnet
    aws ec2 delete-subnet --subnet-id $SUBNET_ID --region $REGION
    echo "Subnet id $SUBNET_ID subnet deleted."

    # Delete VPC
    aws ec2 delete-vpc --vpc-id $VPC_ID --region $REGION
    echo "VPC id $VPC_ID VPC deleted."
fi

# Add tags to VPC and Subnet
if [ "$1" == "create" ]; then
    aws ec2 create-tags --resources $VPC_ID --tags Key=Name,Value=$VPC_NAME --region $REGION
    aws ec2 create-tags --resources $SUBNET_ID --tags Key=Name,Value=$SUBNET_NAME --region $REGION
    echo "Tags added to VPC and Subnet."
fi  

# invalid command line argument
if [ "$1" != "create" ] && [ "$1" != "delete" ]; then
    echo "Invalid argument. Usage: $0 {create|delete}"
    exit 1
fi      

# end of script
