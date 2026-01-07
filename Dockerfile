# ============================
# Stage 1: Build Stage
# ============================
FROM node:20-alpine AS build

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json
COPY package*.json ./

# Install all dependencies including dev (for tsc)
RUN npm ci
RUN npm install typescript --global
# Copy source and tsconfig
COPY tsconfig.json ./
COPY src ./src

# Build TypeScript
RUN npx tsc

# ============================
# Stage 2: Production Stage
# ============================
FROM node:20-alpine

WORKDIR /app

# Copy only production dependencies
COPY package*.json ./
RUN npm ci --omit=dev
# Copy compiled JS from build stage
COPY --from=build /app/dist ./dist

# Expose port
EXPOSE 3000
ENV NODE_ENV=production
ENV PORT=9999
# Run the server
CMD ["node", "dist/index.js"]
