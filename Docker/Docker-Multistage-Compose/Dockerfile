# Stage 1: The Builder Stage (AS builder)
# Start with a tiny Linux box (alpine) that already has Node.js version 22 installed.
FROM node:22-alpine AS builder

# Create a folder called /app inside the container and cd into it
WORKDIR /app

# Copy package.json and package-lock.json to the working directory
COPY package*.json /app/

# Install npm dependencies
RUN npm install --omit=dev
# RUN npm ci --omit=dev && npm cache clean --force

# Copy the rest of the application code to the working directory 
# (developer's actual code (index.js) into /app.)
COPY index.js ./


# Stage 2: The Production Runtime Stage

# Use an official Node.js image as the base image
FROM node:22-alpine

# Set the working directory in the container
WORKDIR /app

# Copy the downloaded dependencies folder from Stage 1
COPY --from=builder /app/node_modules ./node_modules

# Copy the app files from Stage 1
COPY --from=builder /app/package.json ./
COPY --from=builder /app/index.js ./

# Expose the port on which the Node.js application will run
EXPOSE 8081

# Command to start the Node.js application
CMD ["node", "index.js"]