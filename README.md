# AWS VPC Create/Delete Script

A simple Bash script that creates or deletes an AWS VPC and public subnet using the AWS CLI.

## Prerequisites

- Linux, macOS, or Windows with Bash
- AWS CLI installed
- AWS credentials configured
- Permission to create and delete VPCs and subnets
- AWS region: `ap-south-1`

## Resources

The script uses these default settings:

| Resource | Value |
|---|---|
| VPC CIDR | `10.0.0.0/16` |
| Subnet CIDR | `10.0.1.0/24` |
| Region | `ap-south-1` |
| Availability Zone | `ap-south-1a` |
| VPC Name | `MyVPC` |
| Subnet Name | `MyPublicSubnet` |

## Usage

Make the script executable:

```bash
chmod +x aws_vpc_create.sh
```

Create the VPC and subnet:

```bash
./aws_vpc_create.sh create
```

Delete the VPC and subnet:

```bash
./aws_vpc_create.sh delete
```

Display usage for an invalid or missing argument:

```bash
./aws_vpc_create.sh
```

## AWS Setup

Check whether AWS CLI is installed:

```bash
aws --version
```

Configure AWS credentials:

```bash
aws configure
```

Verify that credentials are working:

```bash
aws sts get-caller-identity
```

## Script behavior

### Create

When `create` is provided, the script:

1. Creates a VPC
2. Creates a subnet inside the VPC
3. Adds `Name` tags to both resources

### Delete

When `delete` is provided, the script:

1. Finds the VPC using the `MyVPC` name tag
2. Finds the subnet using the `MyPublicSubnet` name tag
3. Deletes the subnet
4. Deletes the VPC

## AWS Region

The script uses `ap-south-1` by default. Resources must exist in this region for the delete command to find them.

## Notes

- Running the create command more than once may create duplicate resources.
- The delete command finds resources using their name tags.
- The VPC must not contain dependencies such as Internet Gateways or other resources before it can be deleted.
- The script requires AWS CLI credentials with permission to create and delete EC2 network resources.
- Delete resources after testing to avoid AWS charges.
