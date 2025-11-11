# ==============================
# Stage 1: Build React frontend (Vite)
# ==============================
FROM node:20-alpine AS frontend-build

# Install pnpm globally (optional, if you use pnpm)
RUN npm install -g pnpm

WORKDIR /app/frontend

# Copy only package files first
COPY frontend/package*.json frontend/pnpm-lock.yaml* ./

# Install dependencies
RUN if [ -f pnpm-lock.yaml ]; then pnpm install; else npm install; fi

# Copy all frontend files
COPY frontend/ ./

# Build Vite app
RUN if [ -f pnpm-lock.yaml ]; then pnpm run build; else npm run build; fi

# ==============================
# Stage 2: Node backend
# ==============================
FROM node:20-alpine

WORKDIR /app/backend

# Install pnpm globally (optional)
RUN npm install -g pnpm

# Copy backend dependencies
COPY backend/package*.json backend/pnpm-lock.yaml* ./

RUN if [ -f pnpm-lock.yaml ]; then pnpm install; else npm install; fi

# Copy backend code
COPY backend/ ./backend

# Copy frontend build to backend's public folder
COPY --from=frontend-build /app/frontend/dist ./public

# Expose backend port
EXPOSE 3000

# Start backend
CMD ["node", "server.js"]
