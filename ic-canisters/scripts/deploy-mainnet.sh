#!/bin/bash

# ICP Mainnet Deployment Script
# This script deploys the ICRoots canisters to ICP mainnet

set -e

echo "🚀 Deploying ICRoots to ICP Mainnet"
echo "==================================="

# Check if dfx is available
if ! command -v dfx &> /dev/null; then
    echo "❌ dfx is not installed. Please install dfx first."
    exit 1
fi

# Check if logged in with proper identity
IDENTITY=$(dfx identity whoami)
echo "📝 Using identity: $IDENTITY"

if [ "$IDENTITY" = "anonymous" ]; then
    echo "❌ Please use your mainnet identity:"
    echo "   dfx identity use my_mainnet_identity"
    exit 1
fi

# Set network to mainnet
export DFX_NETWORK=ic

# Check wallet balance
echo "💰 Checking wallet balance..."
dfx wallet balance --network ic || {
    echo "❌ No wallet found or insufficient funds. Please ensure you have:"
    echo "   1. A wallet canister with sufficient ICP"
    echo "   2. Run: dfx ledger account-id"
    echo "   3. Transfer ICP to your account"
    exit 1
}

# Get current principal for logging
PRINCIPAL=$(dfx identity get-principal)
echo "🔑 Deploying with principal: $PRINCIPAL"

# Deploy canisters in order (dependencies first)
echo -e "\n📦 Deploying Event Bus Backend..."
dfx deploy event_bus_backend --network ic --with-cycles 1000000000000

echo -e "\n🤖 Deploying Trust AI Backend..."
dfx deploy trust_ai_backend --network ic --with-cycles 1000000000000

echo -e "\n⭐ Deploying Repute Backend..."
dfx deploy repute_backend --network ic --with-cycles 1000000000000

echo -e "\n💰 Deploying Collateral Backend..."
dfx deploy collateral_backend --network ic --with-cycles 1000000000000

# Get canister IDs for linking
echo -e "\n🔗 Getting canister IDs for linking..."
EVENT_BUS_ID=$(dfx canister id event_bus_backend --network ic)
TRUST_AI_ID=$(dfx canister id trust_ai_backend --network ic)
REPUTE_ID=$(dfx canister id repute_backend --network ic)
COLLATERAL_ID=$(dfx canister id collateral_backend --network ic)

echo "Event Bus: $EVENT_BUS_ID"
echo "Trust AI: $TRUST_AI_ID"
echo "Repute: $REPUTE_ID"
echo "Collateral: $COLLATERAL_ID"

# Redeploy with proper inter-canister links
echo -e "\n🔄 Redeploying with proper inter-canister links..."

echo "Redeploying Repute Backend with links..."
dfx deploy repute_backend --network ic --argument "(opt record {
  event_bus = opt principal \"$EVENT_BUS_ID\"
})" --with-cycles 500000000000

echo "Redeploying Collateral Backend with links..."
dfx deploy collateral_backend --network ic --argument "(opt record {
  event_bus = opt principal \"$EVENT_BUS_ID\"
})" --with-cycles 500000000000

echo "Redeploying Trust AI Backend with links..."
dfx deploy trust_ai_backend --network ic --argument "(opt record {
  event_bus = opt principal \"$EVENT_BUS_ID\"
})" --with-cycles 500000000000

# Deploy Loans Backend last (depends on others)
echo -e "\n🏦 Deploying Loans Backend with full links..."
dfx deploy loans_backend --network ic --argument "(opt record {
  event_bus = opt principal \"$EVENT_BUS_ID\";
  repute = opt principal \"$REPUTE_ID\";
  collateral = opt principal \"$COLLATERAL_ID\";
  trust_ai = opt principal \"$TRUST_AI_ID\"
})" --with-cycles 2000000000000

# Get final canister IDs
LOANS_ID=$(dfx canister id loans_backend --network ic)

echo -e "\n✅ Mainnet Deployment Complete!"
echo "================================="
echo "🚀 Canister URLs:"
echo "Event Bus: https://$EVENT_BUS_ID.ic0.app"
echo "Trust AI: https://$TRUST_AI_ID.ic0.app"
echo "Repute: https://$REPUTE_ID.ic0.app"
echo "Collateral: https://$COLLATERAL_ID.ic0.app"
echo "Loans: https://$LOANS_ID.ic0.app"

echo -e "\n📋 Environment Variables for Frontend:"
echo "export CANISTER_ID_EVENT_BUS_BACKEND=$EVENT_BUS_ID"
echo "export CANISTER_ID_TRUST_AI_BACKEND=$TRUST_AI_ID"
echo "export CANISTER_ID_REPUTE_BACKEND=$REPUTE_ID"
echo "export CANISTER_ID_COLLATERAL_BACKEND=$COLLATERAL_ID"
echo "export CANISTER_ID_LOANS_BACKEND=$LOANS_ID"
echo "export DFX_NETWORK=ic"

echo -e "\n🧪 Run tests on mainnet:"
echo "./scripts/test-mainnet.sh"

echo -e "\n🎉 Ready for production!"