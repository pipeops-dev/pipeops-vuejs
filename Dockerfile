# Build Stage
FROM node:20-alpine AS build-stage

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json (if available)
COPY package*.json ./

# Install dependencies securely
RUN npm install

# Copy the rest of the application
COPY . .

# Build the Vue app
RUN npm run build

# Production Stage
# Use unprivileged Nginx image to mitigate root user vulnerabilities
FROM nginxinc/nginx-unprivileged:1.25-alpine AS production-stage

# Copy the build output to replace the default nginx contents.
COPY --from=build-stage /app/dist /usr/share/nginx/html

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 8080 (unprivileged ports must be > 1024)
EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]
