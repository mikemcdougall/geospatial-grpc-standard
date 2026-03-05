#!/bin/bash
set -euo pipefail

# Geospatial gRPC Standard - Buf.build Registry Setup Script
# This script sets up the buf.build registry for the geospatial gRPC standard

echo "Setting up Geospatial gRPC Standard on buf.build registry..."

# Check if buf is installed
if ! command -v buf &> /dev/null; then
    echo "Error: buf is not installed. Please install buf first:"
    echo "  brew install bufbuild/buf/buf"
    exit 1
fi

# Check if logged in to buf.build
if ! buf registry whoami &> /dev/null; then
    echo "Error: Not logged in to buf.build. Please login first:"
    echo "  buf registry login"
    echo "  "
    echo "If you don't have an account, create one at https://buf.build"
    exit 1
fi

# Validate the current proto files
echo "Validating proto files..."
buf lint || {
    echo "Error: Proto files failed linting. Please fix lint errors first."
    exit 1
}

# Check breaking changes (skip on first release)
echo "Checking for breaking changes..."
if buf breaking --against 'buf.build/geospatial/standard:main' 2>/dev/null; then
    echo "✓ No breaking changes detected"
else
    echo "⚠ Breaking changes detected or this is the first release"
fi

# Generate code to validate
echo "Generating code to validate..."
buf generate

# Push to registry with version tag
VERSION=${1:-"v0.1.0"}
echo "Pushing version ${VERSION} to buf.build registry..."

buf push --tag="${VERSION}"

echo "✓ Successfully pushed geospatial-grpc-standard ${VERSION} to buf.build"
echo ""
echo "The standard is now available at:"
echo "  buf.build/geospatial/standard:${VERSION}"
echo ""
echo "Consumers can now use this in their buf.yaml:"
echo "  deps:"
echo "    - buf.build/geospatial/standard:${VERSION}"
echo ""
echo "Next steps:"
echo "1. Update honua-server to use this dependency"
echo "2. Update client SDKs to use this dependency"
echo "3. Create migration guides for existing implementations"