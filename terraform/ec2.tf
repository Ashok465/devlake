resource "aws_instance" "devlake" {
  ami                    = "ami-013f91d7f79da8fd1" # verify this is Amazon Linux 2023 in ap-south-2
  instance_type          = "t3.medium"             # 4 GB RAM; t3.small was too slow
  subnet_id              = aws_subnet.public_az1.id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  availability_zone      = "ap-south-2a"

  # Recreate the instance whenever user_data changes, so the new script runs
  user_data_replace_on_change = true

  # Increase root volume - DevLake images are large
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    dnf update -y
    dnf install -y docker
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user

    # Install Docker Compose (v2 binary names are lowercase)
    curl -fSL "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-linux-x86_64" \
      -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose

    mkdir -p /opt/devlake
    cd /opt/devlake

    # Generate encryption secret
    ENCRYPTION_SECRET=$(openssl rand -base64 2000 | tr -dc 'A-Z' | fold -w 128 | head -n 1)

    cat > /opt/devlake/.env <<ENV
    DB_URL=mysql://merico:merico@mysql:3306/lake?charset=utf8mb4&parseTime=True
    PORT=8080
    ENCRYPTION_SECRET=$ENCRYPTION_SECRET
    INITIAL_JOB_TIMEOUT=3600
    ENV
    chmod 600 /opt/devlake/.env

    cat > /opt/devlake/docker-compose.yml <<COMPOSE
    services:
      mysql:
        image: mysql:8
        volumes:
          - mysql-storage:/var/lib/mysql
        restart: always
        ports:
          - "127.0.0.1:3306:3306"
        environment:
          MYSQL_ROOT_PASSWORD: admin
          MYSQL_DATABASE: lake
          MYSQL_USER: merico
          MYSQL_PASSWORD: merico
        command: --character-set-server=utf8mb4 --collation-server=utf8mb4_bin

      devlake:
        image: apache/devlake:latest
        ports:
          - "8080:8080"
        restart: always
        volumes:
          - devlake-log:/app/logs
        env_file:
          - .env
        depends_on:
          - mysql

      config-ui:
        image: apache/devlake-config-ui:latest
        ports:
          - "4000:4000"
        restart: always
        environment:
          DEVLAKE_ENDPOINT: devlake:8080
          USE_EXTERNAL_GRAFANA: "false"
        depends_on:
          - devlake

    volumes:
      mysql-storage:
      devlake-log:
    COMPOSE

    /usr/local/bin/docker-compose up -d
  EOF

  tags = {
    Name = "devlake-ec2"
  }
}