# --- STAGE 1: Build the application ---
# Use the official Bun image as the base for the build stage
FROM oven/bun:1 AS builder

# Set the working directory inside the container
WORKDIR /usr/src/app

# Copy the package manifests and lockfile
COPY package.json bun.lockb ./

# Install project dependencies
# 'bun install' is used instead of 'npm install'
RUN bun install --frozen-lockfile

# Copy the rest of the application source code
COPY . .

# Build the application for production. 
# Vite's default output directory is 'dist'.
# The --bun flag is often used with 'bunx' or 'bun run' to ensure bun's runtime is used
# and to resolve potential path/shebang issues with executables in some environments.
RUN bun run build
# The 'build' script is defined in your package.json, typically as 'vite build'.


# --- STAGE 2: Serve the application ---
# Use a lightweight server (like Nginx) to serve the static files
FROM nginx:alpine AS final

# Set the port the container will listen on
EXPOSE 80

# Copy the built assets from the 'builder' stage into the Nginx public directory
# The default Vite output directory is 'dist'
COPY --from=builder /usr/src/app/dist /usr/share/nginx/html

# Copy a custom Nginx configuration if needed (optional)
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# Command to start Nginx (this is the default command for nginx:alpine)
CMD ["nginx", "-g", "daemon off;"]