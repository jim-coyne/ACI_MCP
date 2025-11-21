#!/bin/bash

# Simple Test Verification Script
echo "🧪 ACI MCP Server - Quick Verification"
echo "======================================"

# Check if files exist
echo "📁 Checking project structure..."

if [ ! -f "build/src/index.js" ]; then
    echo "❌ Main server file not found"
    exit 1
fi

if [ ! -f "build/src/services/aciApi.js" ]; then
    echo "❌ ACI API service not found"
    exit 1
fi

if [ ! -f "build/test/mock-server.js" ]; then
    echo "❌ Mock server not found"
    exit 1
fi

echo "✅ All main files present"

# Test mock server startup
echo ""
echo "🚀 Testing mock server startup..."

# Start mock server in background
node build/test/mock-server.js &
MOCK_PID=$!

# Give it time to start
sleep 3

# Test if server is responding
if curl -s http://localhost:8443/api/node/class/fvTenant.json > /dev/null 2>&1; then
    echo "✅ Mock server is responding"
else
    echo "❌ Mock server not responding"
    kill $MOCK_PID 2>/dev/null || true
    exit 1
fi

# Test authentication
echo ""
echo "🔐 Testing authentication..."

AUTH_RESPONSE=$(curl -s -X POST http://localhost:8443/api/aaaLogin.json \
    -H "Content-Type: application/json" \
    -d '{"aaaUser":{"attributes":{"name":"admin","pwd":"admin"}}}')

if echo "$AUTH_RESPONSE" | grep -q "token"; then
    echo "✅ Authentication working"
else
    echo "❌ Authentication failed"
    echo "Response: $AUTH_RESPONSE"
    kill $MOCK_PID 2>/dev/null || true
    exit 1
fi

# Clean up
kill $MOCK_PID 2>/dev/null || true
wait $MOCK_PID 2>/dev/null || true

echo ""
echo "🎉 All basic tests passed!"
echo ""
echo "📋 Available Testing Options:"
echo "  1. Unit Tests:        npm test (when Jest is configured)"
echo "  2. Integration Test:  node build/test/integration.test.js --mock"
echo "  3. Manual Testing:    node build/test/manual-test.js --mock"
echo "  4. Mock Server Only:  node build/test/mock-server.js"
echo "  5. Real APIC Test:    Set ACI_* env vars and run without --mock"
echo ""
echo "✨ ACI MCP Server is ready for use!"