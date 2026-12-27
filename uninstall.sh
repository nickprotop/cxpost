#!/bin/bash
# CXPost Uninstaller
# Removes CXPost binary, optionally config and data
# Copyright (c) Nikolaos Protopapas. All rights reserved.
# Licensed under the MIT License.

INSTALL_DIR="$HOME/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/cxpost"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cxpost"

echo "CXPost Uninstaller"
echo ""

# Remove binary
if [ -f "$INSTALL_DIR/cxpost" ]; then
    rm "$INSTALL_DIR/cxpost"
    echo "✓ Removed $INSTALL_DIR/cxpost"
else
    echo "  Binary not found at $INSTALL_DIR/cxpost"
fi

# Remove uninstaller
if [ -f "$INSTALL_DIR/cxpost-uninstall.sh" ]; then
    rm "$INSTALL_DIR/cxpost-uninstall.sh"
fi

# Ask about config
if [ -d "$CONFIG_DIR" ]; then
    echo ""
    echo "Config directory: $CONFIG_DIR"
    echo "  Contains: config.yaml, credentials"
    read -p "  Remove config? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$CONFIG_DIR"
        echo "  ✓ Removed $CONFIG_DIR"
    else
        echo "  Kept $CONFIG_DIR"
    fi
fi

# Ask about data
if [ -d "$DATA_DIR" ]; then
    echo ""
    echo "Data directory: $DATA_DIR"
    echo "  Contains: mail.db, contacts.db (cached emails)"
    read -p "  Remove data? [y/N] " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$DATA_DIR"
        echo "  ✓ Removed $DATA_DIR"
    else
        echo "  Kept $DATA_DIR"
    fi
fi

# Clean PATH from shell config.
# Other programs share this directory, so the PATH line stays while any of them is still there,
# and only the exact line the installer wrote is removed: never another line that mentions it.
PATH_LINE="export PATH=\"$INSTALL_DIR:\$PATH\""
if [ -z "$(ls -A "$INSTALL_DIR" 2>/dev/null)" ]; then
    for RC in "$HOME/.bashrc" "$HOME/.zshrc"; do
        if [ -f "$RC" ] && grep -qxF "$PATH_LINE" "$RC"; then
            KEPT=$(mktemp) || continue
            grep -vxF "$PATH_LINE" "$RC" > "$KEPT"
            # Exit code 1 only means that no other line is left; 2 is a real error.
            if [ $? -le 1 ]; then
                # Written in place, so a symlinked file and its permissions stay as they are.
                cat "$KEPT" > "$RC"
                echo ""
                echo "✓ Removed PATH entry from $RC"
            fi
            rm -f "$KEPT"
        fi
    done
fi

echo ""
echo "✓ CXPost uninstalled."
