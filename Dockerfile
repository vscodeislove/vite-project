# --- STAGE 1: Build the application ---
FROM oven/bun:1 AS builder

WORKDIR /usr/src/app

# Copy dependency files
COPY package.json ./

# Install dependencies (frozen-lockfile is faster and safer for CI)
RUN bun install

# Copy source code
COPY . .

# Build the app (ensure 'bun run build' creates your production assets)
RUN bun run build


# --- STAGE 2: Run the application (Bun Server) ---
# Use the lightweight Bun image for the final runtime
FROM oven/bun:1-slim AS final

WORKDIR /usr/src/app

# Set the environment to production
ENV NODE_ENV=production
# Explicitly set the PORT env var for Cloud Run (defaults to 8080)
ENV PORT=8080

# 1. Copy public assets/build output
# For Vite/SPA, this is usually 'dist'. For Next.js, it's '.next'.
# Adjust if your build folder is different.
COPY --from=builder /usr/src/app/dist ./dist
# If using Next.js, uncomment the line below and comment out the line above:
# COPY --from=builder /usr/src/app/.next ./.next

# 2. Copy production dependencies and package.json
COPY --from=builder /usr/src/app/node_modules ./node_modules
COPY --from=builder /usr/src/app/package.json ./package.json

# Expose the port Cloud Run expects
EXPOSE 8080

# Start the application
# This runs the 'start' script in your package.json.
# Cloud Run passes the PORT env var, so your app must listen on process.env.PORT.
CMD ["bun", "run", "start"]