#!/bin/bash

# Auto-setup script for Docker user permissions
# This script detects the current user's UID/GID and creates a .env file
# for docker-compose to use the correct user mapping

set -e

echo "🔧 Setting up Docker environment for user permissions..."

# Get current user info
CURRENT_USER=$(whoami)
CURRENT_UID=$(id -u)
CURRENT_GID=$(id -g)

echo "📋 Detected user: $CURRENT_USER (UID: $CURRENT_UID, GID: $CURRENT_GID)"

# Create .env file with current user's info
cat > .env << EOF
# Auto-generated environment variables for Docker user mapping
# This file is created by setup.sh and should not be edited manually

USER_ID=$CURRENT_UID
GROUP_ID=$CURRENT_GID
USERNAME=$CURRENT_USER
EOF

echo "✅ Created .env file with your user settings"

# Handle existing directories created by Docker
if [ -d "build" ] || [ -d "install" ] || [ -d "log" ]; then
    echo "📁 Found existing directories that may have permission issues..."
    echo ""
    echo "🔄 Recommended: Remove existing directories and let Docker recreate them with correct permissions:"
    echo "   rm -rf build install log"
    echo ""
    echo "💡 Or if you want to keep existing files, fix ownership manually:"
    echo "   sudo chown -R \$USER:\$USER build install log"
    echo ""
    echo "⚠️  Note: We don't automatically fix permissions to avoid requiring sudo access."
fi

echo ""
echo "🚀 Setup complete! You can now run:"
echo "   docker-compose up -d"
echo ""
echo "📝 This setup will work for any user on any machine."