# Solana Development Environment
# Based on the official Solana quick installation guide
# https://docs.solana.com/getting-started/installation

FROM ubuntu:24.04

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Set up environment variables
ENV HOME=/root

# Install prerequisites (Debian/Ubuntu dependencies)
RUN apt-get update && apt-get install -y \
    curl \
    git \
    build-essential \
    pkg-config \
    libudev-dev \
    llvm \
    libclang-dev \
    protobuf-compiler \
    libssl-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Run the official Solana quick installation script
# This installs: Rust, Solana CLI, Anchor CLI, Surfpool CLI, Node.js, and Yarn
RUN curl --proto '=https' --tlsv1.2 -sSfL https://solana-install.solana.workers.dev | bash

# Set up PATH environment variable (update after installation script runs)
ENV PATH="${HOME}/.local/share/solana/install/active_release/bin:${HOME}/.cargo/bin:${HOME}/.avm/bin:${HOME}/.local/share/surfpool/install/active_release/bin:${PATH}"

# Set shell to bash (needed for 'source' command)
SHELL ["/bin/bash", "-c"]

# Source the environment files in bashrc for interactive shells
RUN echo 'source "$HOME/.cargo/env"' >> "$HOME/.bashrc" && \
    echo 'export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"' >> "$HOME/.bashrc" && \
    echo 'export PATH="$HOME/.avm/bin:$PATH"' >> "$HOME/.bashrc" && \
    echo 'export PATH="$HOME/.local/share/surfpool/install/active_release/bin:$PATH"' >> "$HOME/.bashrc"

# Add Rust components (rustfmt and clippy)
RUN source "$HOME/.cargo/env" && rustup component add rustfmt clippy

# Install surfpool from source if not already installed (as described in repo)
RUN if ! command -v surfpool &> /dev/null; then \
        echo "Surfpool not found, installing from source..." && \
        cd /tmp && \
        git clone https://github.com/txtx/surfpool.git && \
        cd surfpool && \
        source "$HOME/.cargo/env" && \
        cargo build --release && \
        mkdir -p "$HOME/.local/share/surfpool/install/active_release/bin" && \
        cp target/release/surfpool "$HOME/.local/share/surfpool/install/active_release/bin/" && \
        chmod +x "$HOME/.local/share/surfpool/install/active_release/bin/surfpool" && \
        cd / && \
        rm -rf /tmp/surfpool && \
        echo "Surfpool installed successfully"; \
    else \
        echo "Surfpool already installed"; \
    fi

# Install nvm (Node Version Manager) if not already installed
RUN if [ ! -d "$HOME/.nvm" ]; then \
        echo "Installing nvm..." && \
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash && \
        export NVM_DIR="$HOME/.nvm" && \
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" && \
        echo 'export NVM_DIR="$HOME/.nvm"' >> "$HOME/.bashrc" && \
        echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> "$HOME/.bashrc" && \
        echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> "$HOME/.bashrc"; \
    else \
        echo "nvm already installed"; \
    fi

# Install Node.js using nvm (install latest LTS if node is not available)
RUN export NVM_DIR="$HOME/.nvm" && \
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" && \
    if ! command -v node &> /dev/null; then \
        echo "Installing Node.js LTS via nvm..." && \
        nvm install --lts && \
        nvm use --lts && \
        nvm alias default node; \
    else \
        echo "Node.js already installed: $(node --version)"; \
    fi && \
    echo 'export NVM_DIR="$HOME/.nvm"' >> "$HOME/.bashrc" && \
    echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> "$HOME/.bashrc" && \
    echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> "$HOME/.bashrc"

# Install yarn if not already installed
RUN export NVM_DIR="$HOME/.nvm" && \
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" && \
    if ! command -v yarn &> /dev/null; then \
        echo "Installing yarn..." && \
        npm install -g yarn; \
    else \
        echo "yarn already installed: $(yarn --version)"; \
    fi

# Set NVM_DIR environment variable
ENV NVM_DIR="$HOME/.nvm"

# Set up Solana configuration for localnet by default
RUN mkdir -p ${HOME}/.config/solana && solana config set --url localhost

# Generate a default keypair (for development purposes only)
RUN solana-keygen new --no-bip39-passphrase --force

# Create workspace directory
WORKDIR /workspace

# Verify installations
RUN export NVM_DIR="$HOME/.nvm" && \
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" && \
    echo "=== Installed Versions ===" && \
    rustc --version && \
    solana --version && \
    anchor --version && \
    surfpool --version && \
    node --version && \
    yarn --version && \
    echo "=========================="

# Default command - start a shell with environment sourced
CMD ["/bin/bash", "-l"]

