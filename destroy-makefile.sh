#!/bin/bash
set -e

echo "💥 Destroying all resources..."
make destroy-all
echo "✅ All resources destroyed!"
