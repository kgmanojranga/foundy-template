# Environment Setup Guide

This guide will help you set up Foundry for smart contract development on different operating systems.

## Table of Contents

- [What is Foundry?](#what-is-foundry)
- [Installation](#installation)
  - [Linux and macOS](#linux-and-macos)
  - [Windows (WSL)](#windows-wsl)
  - [Building from Source](#building-from-source)
- [Updating Foundry](#updating-foundry)
- [Verifying Installation](#verifying-installation)
- [Project Setup](#project-setup)
- [Editor Setup](#editor-setup)
- [Troubleshooting](#troubleshooting)

## What is Foundry?

Foundry is a blazing fast, portable, and modular toolkit for Ethereum application development written in Rust. It consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat, and DappTools)
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions, and getting chain data
- **Anvil**: Local Ethereum node, similar to Ganache
- **Chisel**: Fast, utilitarian, and verbose Solidity REPL

## Installation

### Linux and macOS

The easiest way to install Foundry is using `foundryup`, the official Foundry toolchain installer.

```bash
# Download and run foundryup
curl -L https://foundry.paradigm.xyz | bash

# Run foundryup to install the latest versions
foundryup
```

This will install all four components: `forge`, `cast`, `anvil`, and `chisel`.

### Windows (WSL)

For Windows users, we recommend using Windows Subsystem for Linux (WSL).

#### Step 1: Install WSL

```powershell
# Run in PowerShell as Administrator
wsl --install
```

#### Step 2: Restart your computer

#### Step 3: Install Foundry in WSL

```bash
# Open WSL terminal (Ubuntu) and run:
curl -L https://foundry.paradigm.xyz | bash

# Then run:
foundryup
```

#### Alternative: Using WSL2 with a specific distro

```powershell
# List available distros
wsl --list --online

# Install specific distro (e.g., Ubuntu-22.04)
wsl --install -d Ubuntu-22.04
```

### Building from Source

If you prefer to build from source or need a specific version:

```bash
# Clone the repository
git clone https://github.com/foundry-rs/foundry
cd foundry

# Build and install (requires Rust)
cargo install --path ./crates/forge --bins --locked --force
cargo install --path ./crates/cast --bins --locked --force
cargo install --path ./crates/anvil --bins --locked --force
cargo install --path ./crates/chisel --bins --locked --force
```

### Prerequisites for Building from Source

You need Rust installed. If you don't have it:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

## Updating Foundry

Keep Foundry up to date with the latest features and bug fixes:

```bash
# Update all Foundry tools
foundryup

# Update to a specific version
foundryup --version nightly-<commit_hash>

# Update to a specific branch
foundryup --branch <branch_name>
```

## Verifying Installation

Check that everything is installed correctly:

```bash
# Check forge version
forge --version

# Check cast version
cast --version

# Check anvil version
anvil --version

# Check chisel version
chisel --version
```

Expected output should show version numbers:

```
forge 0.2.0 (abc1234 2024-01-15T00:00:00.000000000Z)
cast 0.2.0 (abc1234 2024-01-15T00:00:00.000000000Z)
anvil 0.2.0 (abc1234 2024-01-15T00:00:00.000000000Z)
chisel 0.2.0 (abc1234 2024-01-15T00:00:00.000000000Z)
```

## Project Setup

### Setting up this project

```bash
# Clone or download this repository
git clone <repository-url>
cd foundry-starter

# Install dependencies (forge-std)
forge install

# Build the project
forge build

# Run tests
forge test
```

### Environment Variables

```bash
# Copy the example environment file
cp .env.example .env

# Edit .env with your actual values
# IMPORTANT: Never commit your .env file with real private keys!
nano .env  # or use your preferred editor
```

### Essential Environment Variables

- `PRIVATE_KEY`: Your wallet private key (for deployments)
- `*_RPC_URL`: RPC endpoints for different networks
- `*_API_KEY`: Block explorer API keys for contract verification

## Editor Setup

### VSCode Setup

Install the following extensions for the best development experience:

1. **Solidity** by Juan Blanco
   - Syntax highlighting and IntelliSense for Solidity

```bash
code --install-extension JuanBlanco.solidity
```

2. **Solidity Visual Developer** by tintinweb
   - Enhanced Solidity support and security analysis

```bash
code --install-extension tintinweb.solidity-visual-auditor
```

3. **Even Better TOML** by tamasfe
   - Better support for foundry.toml files

```bash
code --install-extension tamasfe.even-better-toml
```

#### VSCode Settings

Add to your `.vscode/settings.json`:

```json
{
  "solidity.compileUsingRemoteVersion": "v0.8.20",
  "solidity.formatter": "forge",
  "editor.formatOnSave": true,
  "[solidity]": {
    "editor.defaultFormatter": "JuanBlanco.solidity"
  }
}
```

### Vim/Neovim Setup

For Vim users, install these plugins:

- `vim-solidity` for syntax highlighting
- `coc.nvim` with `coc-solidity` for LSP support

### Emacs Setup

Use `solidity-mode` for Emacs:

```elisp
(use-package solidity-mode
  :ensure t)
```

## Troubleshooting

### Command Not Found After Installation

If `forge` or other commands are not found after installation:

```bash
# Add to your shell profile (~/.bashrc, ~/.zshrc, etc.)
export PATH="$HOME/.foundry/bin:$PATH"

# Reload your shell configuration
source ~/.bashrc  # or source ~/.zshrc
```

### Permission Denied Errors

On Linux/macOS, you may need to make the binaries executable:

```bash
chmod +x ~/.foundry/bin/*
```

### WSL Network Issues

If you encounter network issues in WSL:

```bash
# In WSL terminal, check nameserver configuration
cat /etc/resolv.conf

# If needed, update nameserver
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf
```

### Build Failures

If builds fail with dependency issues:

```bash
# Clean cache and rebuild
forge clean
rm -rf lib
forge install
forge build
```

### Solidity Version Mismatches

Ensure your `foundry.toml` specifies the correct Solidity version:

```toml
[profile.default]
solc = "0.8.20"
```

### Still Having Issues?

- Check the [Foundry Book](https://book.getfoundry.sh/)
- Visit [Foundry GitHub Issues](https://github.com/foundry-rs/foundry/issues)
- Join the [Foundry Telegram](https://t.me/foundry_rs)
- Ask on [Ethereum StackExchange](https://ethereum.stackexchange.com/)

## Next Steps

Once your environment is set up:

1. Read the [Commands Guide](./COMMANDS.md) to learn essential Foundry commands
2. Check out the [Testing Guide](./TESTING_GUIDE.md) for testing best practices
3. See the [Deployment Guide](./DEPLOYMENT_GUIDE.md) for deploying contracts
4. Explore the example contracts in `src/`
5. Run the tests in `test/` to see examples in action

## Additional Resources

- [Foundry Book](https://book.getfoundry.sh/) - Official documentation
- [Foundry GitHub](https://github.com/foundry-rs/foundry) - Source code and issues
- [Awesome Foundry](https://github.com/crisgarner/awesome-foundry) - Curated list of resources
- [Foundry Template](https://github.com/foundry-rs/forge-template) - Official starter template