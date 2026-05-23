# ─────────────────────────────────────────────
#  Stage 1: Build
# ─────────────────────────────────────────────
FROM node:16-alpine AS builder

# Set working directory
WORKDIR /usr/src/app

# Copy package files first (layer cache optimization)
# npm install only re-runs when package.json changes
COPY package*.json ./

# Install production dependencies only
RUN npm install --omit=dev

# ─────────────────────────────────────────────
#  Stage 2: Production image
# ─────────────────────────────────────────────
FROM node:16-alpine

# Security: run as non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /usr/src/app

# Copy dependencies from builder stage
COPY --from=builder /usr/src/app/node_modules ./node_modules

# Copy application source
COPY . .

# Set ownership
RUN chown -R appuser:appgroup /usr/src/app

# Switch to non-root user
USER appuser

# Expose application port
EXPOSE 3000

# Set environment
ENV NODE_ENV=production
ENV PORT=3000

# Health check — Docker will automatically restart container if unhealthy
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

# Start the application
CMD ["node", "server.js"]
