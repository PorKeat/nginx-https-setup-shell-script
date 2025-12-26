# Nginx SSL Setup Script

Automates Nginx reverse proxy setup with Let's Encrypt SSL certificates for your Docker containers.

## Prerequisites

- Domain name pointing to your server IP
- Docker container running your application
- Ports 80 and 443 open
- Root/sudo access

## Install Dependencies

```bash
sudo apt-get update
sudo apt-get install -y nginx certbot python3-certbot-nginx curl
```

## Usage

```bash
./setup-nginx-ssl.sh <DOMAIN> <CONTAINER_NAME> <PORT>
```

### Parameters

- **DOMAIN** - Your domain (e.g., `app.example.com`)
- **CONTAINER_NAME** - Docker container name
- **PORT** - Port your app listens on

### Example

```bash
./setup-nginx-ssl.sh app.example.com mywebapp 8080
```

This will:

1. Check if domain is reachable
2. Configure Nginx reverse proxy
3. Obtain SSL certificate from Let's Encrypt
4. Enable HTTPS with auto-redirect
5. Set up automatic certificate renewal

### Multiple Apps

```bash
./setup-nginx-ssl.sh app1.example.com webapp1 3000
./setup-nginx-ssl.sh app2.example.com webapp2 8080
./setup-nginx-ssl.sh api.example.com myapi 5000
```

## Complete Example

```bash
# 1. Start your container
docker run -d -p 8080:8080 --name myapp your-image

# 2. Run the script
./setup-nginx-ssl.sh app.example.com myapp 8080

# 3. Access your site
https://app.example.com
```
