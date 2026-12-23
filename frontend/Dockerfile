
FROM nginx:stable-alpine

# Upgrade Alpine packages to patched versions
RUN apk upgrade --no-cache

# Create a non-root user for Nginx
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Prepare Nginx directories for the non-root user
RUN chown -R appuser:appgroup /usr/share/nginx/html \
    && chown -R appuser:appgroup /var/cache/nginx \
    && chown -R appuser:appgroup /var/log/nginx \
    && touch /var/run/nginx.pid \
    && chown appuser:appgroup /var/run/nginx.pid

# Copy frontend files
RUN rm -rf /usr/share/nginx/html/*
COPY index.html style.css script.js /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Run Nginx as non-root
USER appuser

EXPOSE 80
