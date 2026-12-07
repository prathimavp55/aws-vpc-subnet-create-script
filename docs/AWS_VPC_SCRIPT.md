# AWS VPC Create/Delete Script Documentation

## 1. Project Overview

This project is a Bash script that uses AWS CLI commands to create or delete a VPC and subnet.

The script accepts one command-line argument:

- `create` — Creates the VPC and subnet
- `delete` — Deletes the VPC and subnet

## 2. Configuration

The following variables are defined at the top of the script:

```bash
VPC_CIDR="10.0.0.0/16"
SUBNET_CIDR="10.0.1.0/24"
REGION="ap-south-1"
VPC_NAME="MyVPC"
SUBNET_NAME="MyPublicSubnet"
Subnet_AZ="ap-south-1a"
```

These values can be changed before running the script.

## 3. AWS CLI Verification

The script first checks whether AWS CLI is installed:

```bash
command -v aws
```

It then verifies AWS configuration by obtaining the caller identity:

```bash
aws sts get-caller-identity
```

If AWS CLI is missing or credentials are unavailable, the script exits.

## 4. Argument Validation

The script requires exactly one argument:

```bash
./aws_vpc_create.sh create
./aws_vpc_create.sh delete
```

The script displays usage information when no argument or more than one argument is supplied.

## 5. Create Process

### Create VPC

```bash
aws ec2 create-vpc --cidr-block "$VPC_CIDR"
```

The VPC ID is obtained using AWS CLI output:

```bash
--query 'Vpc.VpcId' --output text
```

### Create Subnet

```bash
aws ec2 create-subnet \
  --vpc-id "$VPC_ID" \
  --cidr-block "$SUBNET_CIDR" \
  --availability-zone "$Subnet_AZ"
```

### Add Tags

The script adds name tags after resource creation:

- VPC: `Name=MyVPC`
- Subnet: `Name=MyPublicSubnet`

## 6. Delete Process

The script searches for the VPC and subnet using their name tags:

```bash
aws ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=$VPC_NAME"
```

```bash
aws ec2 describe-subnets \
  --filters "Name=tag:Name,Values=$SUBNET_NAME"
```

After finding the resources, it deletes the subnet and then the VPC.

## 7. Validation

Check Bash syntax:

```bash
bash -n aws_vpc_create.sh
```

Create resources:

```bash
./aws_vpc_create.sh create
```

Verify resources:

```bash
aws ec2 describe-vpcs --region ap-south-1
aws ec2 describe-subnets --region ap-south-1
```

Delete resources:

```bash
./aws_vpc_create.sh delete
```

## 8. Limitations

- The script does not check for duplicate VPCs or subnets.
- The delete command depends on the resource name tags.
- Resources in another region are not managed.
- The script does not add an Internet Gateway or route table.
- The script does not configure a security group or network ACL.
- The script is intended as a basic AWS CLI automation example.
