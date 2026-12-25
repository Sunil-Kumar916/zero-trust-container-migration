# Production-ready minimal web server
FROM nginx:alpine

# Copy static website assets to default NGINX web root
COPY ./sites/ /usr/share/nginx/html/

# Set read-only file permissions
RUN chmod -R 755 /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
