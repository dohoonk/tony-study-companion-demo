#!/bin/bash

# Script to install pgvector for Postgres.app
# Run with: bash install_pgvector.sh

set -e

echo "🔍 Checking Postgres.app installation..."

# Find Postgres.app version
PG_VERSIONS_DIR="/Applications/Postgres.app/Contents/Versions"
if [ ! -d "$PG_VERSIONS_DIR" ]; then
    echo "❌ Postgres.app not found at /Applications/Postgres.app"
    echo "   Please install Postgres.app first or update the path in this script"
    exit 1
fi

PG_VERSION=$(ls -1 "$PG_VERSIONS_DIR" | grep -E "^[0-9]+$" | sort -V | tail -1)
if [ -z "$PG_VERSION" ]; then
    echo "❌ Could not determine Postgres.app version"
    exit 1
fi

echo "✅ Found Postgres.app version: $PG_VERSION"

# Check if pgvector is installed via Homebrew
echo "📦 Installing pgvector via Homebrew..."
if ! brew list pgvector &>/dev/null; then
    brew install pgvector
else
    echo "✅ pgvector already installed via Homebrew"
fi

PGVECTOR_PATH=$(brew --prefix pgvector)
if [ -z "$PGVECTOR_PATH" ]; then
    echo "❌ Could not find pgvector installation"
    exit 1
fi

echo "✅ Found pgvector at: $PGVECTOR_PATH"

# Copy extension files
echo "📋 Copying pgvector files to Postgres.app..."
EXT_DIR="$PG_VERSIONS_DIR/$PG_VERSION/share/postgresql/extension"
LIB_DIR="$PG_VERSIONS_DIR/$PG_VERSION/lib"

# Create directories if they don't exist
sudo mkdir -p "$EXT_DIR"
sudo mkdir -p "$LIB_DIR"

# Copy extension files
if [ -d "$PGVECTOR_PATH/share/postgresql/extension" ]; then
    sudo cp -R "$PGVECTOR_PATH/share/postgresql/extension"/* "$EXT_DIR/"
    echo "✅ Copied extension files"
else
    echo "⚠️  Extension directory not found at expected location"
fi

# Copy library files
if [ -d "$PGVECTOR_PATH/lib/postgresql" ]; then
    sudo cp -R "$PGVECTOR_PATH/lib/postgresql"/* "$LIB_DIR/"
    echo "✅ Copied library files"
else
    echo "⚠️  Library directory not found at expected location"
fi

echo ""
echo "✅ Installation complete!"
echo ""
echo "📝 Next steps:"
echo "   1. Restart Postgres.app"
echo "   2. Run: rails db:migrate"
echo ""
echo "💡 To verify installation, run:"
echo "   psql your_database_name"
echo "   CREATE EXTENSION vector;"
echo "   \\dx"

