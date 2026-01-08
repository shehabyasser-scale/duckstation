#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEPS_DIR="$PROJECT_ROOT/deps"

cd "$PROJECT_ROOT"

# Build dependencies if not already built
if [ ! -d "$DEPS_DIR/lib/cmake/Qt6" ]; then
    echo "=== Building Dependencies ==="
    echo "This will take 1-2 hours the first time..."
    echo ""
    "$PROJECT_ROOT/scripts/deps/build-dependencies-mac.sh" "$DEPS_DIR"
fi

# Verify deps exist
if [ ! -d "$DEPS_DIR/lib/cmake/Qt6" ]; then
    echo "ERROR: Qt not found in $DEPS_DIR"
    echo "The dependency build may have failed."
    exit 1
fi

echo ""
echo "=== Building DuckStation GUI ==="
mkdir -p build-release
cd build-release

cmake "$PROJECT_ROOT" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON \
  -DCMAKE_PREFIX_PATH="$DEPS_DIR" \
  -DENABLE_OPENGL=OFF

cmake --build . --parallel

echo ""
echo "=== Build Complete ==="
echo "App location: $PROJECT_ROOT/build-release/bin/DuckStation.app"
echo ""
echo "To run:"
echo "  open $PROJECT_ROOT/build-release/bin/DuckStation.app"
