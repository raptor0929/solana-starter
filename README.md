# 🚀 Solana Starter

A complete Docker-based development environment for building Solana applications. Get started with Solana development in minutes! ⚡

## 📋 Overview

This project provides a pre-configured Docker container with all the essential tools needed for Solana development, including the Solana CLI, Anchor Framework, Rust toolchain, and more.

## ✨ Features

- 🦀 **Rust Toolchain** - Complete Rust development environment with rustfmt and clippy
- ⛓️ **Solana CLI** - Latest Solana command-line tools pre-installed
- ⚓ **Anchor Framework** - Ready-to-use Anchor development tools
- 🌊 **Surfpool CLI** - Additional Solana utilities
- 📦 **Node.js & Yarn** - JavaScript/TypeScript support for frontend development
- 🔧 **Pre-configured** - Solana localnet setup with default keypair
- 💾 **Persistent Storage** - Volumes for config, cargo registry, and Anchor cache

## 🛠️ What's Included

- Rust (latest stable)
- Solana CLI
- Anchor CLI
- Surfpool CLI
- Node.js (LTS via nvm)
- Yarn
- All necessary build dependencies

## 🚦 Quick Start

1. **Build and start the container:**
   ```bash
   docker-compose up -d
   ```

2. **Access the development environment:**
   ```bash
   docker-compose exec solana-dev bash
   ```

3. **Start building!** 🎉

   The workspace is mounted at `/workspace` and all tools are ready to use.

## 📡 Exposed Ports

- `8899` - Solana test validator RPC
- `8900` - Solana test validator WebSocket
- `9900` - Solana test validator faucet

## 💡 Usage Tips

- Your project files are automatically synced to `/workspace` in the container
- Solana configuration and keypairs persist across container restarts
- Cargo registry is cached for faster builds
- Anchor build cache is preserved for quicker compilation

## 🔍 Verify Installation

Once inside the container, you can verify all tools are installed:

```bash
rustc --version
solana --version
anchor --version
surfpool --version
node --version
yarn --version
```

---

Happy building! 🎨✨
