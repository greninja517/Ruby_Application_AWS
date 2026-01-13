#!/bin/bash
set -xe

HOME=/home/ec2-user

# Update packages and install dependencies
sudo dnf update -y
sudo dnf install -y docker

# Install docker-compose manually (since docker-compose package is deprecated on newer Amazon Linux)
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Verify installations
docker --version
docker-compose --version

# Start and enable Docker service
sudo systemctl enable docker
sudo systemctl start docker

# Add ec2-user to docker group (so they can run docker without sudo)
sudo usermod -aG docker ec2-user

# Wait for S3 to be ready and copy docker-compose file
aws s3 cp s3://<your-s3-bucket-name>/docker-compose.yaml $HOME/docker-compose.yml

# login to ECR
aws ecr get-login-password --region <your-ecr-region> | sudo docker login --username AWS --password-stdin <your-account-id>.dkr.ecr.<your-ecr-region>.amazonaws.com

# Run the application using docker-compose
cd $HOME
sudo -u ec2-user docker-compose up -d
