#!/bin/bash
# Test ICP Mainnet deployment
set -e

echo "🧪 Testing ICP Mainnet Deployment"
echo "================================="

# Set network
export DFX_NETWORK=ic

# Get current principal for testing
PRINCIPAL=$(dfx identity get-principal)
echo "🔑 Testing with principal: $PRINCIPAL"

# Get canister IDs
echo "📋 Getting canister IDs..."
COLLATERAL_ID=$(dfx canister id collateral_backend --network ic)
EVENT_BUS_ID=$(dfx canister id event_bus_backend --network ic)
LOANS_ID=$(dfx canister id loans_backend --network ic)
REPUTE_ID=$(dfx canister id repute_backend --network ic)
TRUST_AI_ID=$(dfx canister id trust_ai_backend --network ic)

echo "Collateral Backend: $COLLATERAL_ID"
echo "Event Bus Backend: $EVENT_BUS_ID"
echo "Loans Backend: $LOANS_ID"
echo "Repute Backend: $REPUTE_ID"
echo "Trust AI Backend: $TRUST_AI_ID"

# Test basic functionality
echo -e "\n🧪 Running basic tests..."

# Test Event Bus
echo "Testing Event Bus..."
dfx canister call event_bus_backend emit '("Mainnet test")' --network ic

# Test Repute Backend
echo "Testing Repute Backend..."
dfx canister call repute_backend get_level "(principal \"$PRINCIPAL\")" --network ic

# Test Collateral Backend
echo "Testing Collateral Backend..."
dfx canister call collateral_backend get_collateral "(principal \"$PRINCIPAL\")" --network ic

# Test Trust AI Backend
echo "Testing Trust AI Backend..."
dfx canister call trust_ai_backend recommend "(principal \"$PRINCIPAL\", 10000, 5)" --network ic

# Test Loans Backend
echo "Testing Loans Backend..."
dfx canister call loans_backend ping --network ic

echo -e "\n✅ ICP Mainnet deployment test complete!"
echo "🌐 Your canisters are live on the Internet Computer mainnet!"
echo "📱 Frontend URL: https://$LOANS_ID.ic0.app"