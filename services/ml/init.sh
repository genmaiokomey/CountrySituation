#!/bin/bash

LOGFILE="init_log.txt"

# 引数からPythonバージョンを取得
if [ -z "$1" ]; then
    echo "Error: No Python version specified."
    echo "[ERROR] No Python version specified." >> "$LOGFILE"
    exit 1
else
    PYTHON_VERSION=$1
fi

echo "Setup started at $(date)" > "$LOGFILE"
echo "Setup started at $(date)"

# pyenv がインストールされているか確認
if ! command -v pyenv &> /dev/null; then
    echo "Error: pyenv is not installed. Please install pyenv manually."
    echo "[ERROR] pyenv is not installed." >> "$LOGFILE"
    exit 1
fi

# 指定された Python バージョンがインストールされているか確認
if ! pyenv versions | grep -q "$PYTHON_VERSION"; then
    echo "Installing Python $PYTHON_VERSION using pyenv..."
    echo "Installing Python $PYTHON_VERSION using pyenv..." >> "$LOGFILE"
    pyenv install "$PYTHON_VERSION"
    if [ $? -ne 0 ]; then
        echo "Error: Failed to install Python $PYTHON_VERSION."
        echo "[ERROR] Failed to install Python $PYTHON_VERSION." >> "$LOGFILE"
        exit 1
    fi
    echo "[SUCCESS] Python $PYTHON_VERSION installed successfully." >> "$LOGFILE"
fi

# Pythonパス設定
PYTHON_PATH="$HOME/.pyenv/versions/$PYTHON_VERSION/bin/python"
if [ ! -x "$PYTHON_PATH" ]; then
    echo "Error: Specified Python version $PYTHON_VERSION not found."
    echo "[ERROR] Specified Python version $PYTHON_VERSION not found." >> "$LOGFILE"
    exit 1
fi

# 仮想環境作成
if [ -d "venv" ]; then
    echo "Removing existing virtual environment..."
    rm -rf venv
fi
echo "Creating virtual environment using Python $PYTHON_VERSION..."
"$PYTHON_PATH" -m venv venv
if [ $? -ne 0 ]; then
    echo "Error: Virtual environment creation failed."
    echo "[ERROR] Virtual environment creation failed." >> "$LOGFILE"
    exit 1
fi

# `activate` コマンドを `.bashrc` / `.zshrc` に追加
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
else
    SHELL_RC="$HOME/.bashrc"
fi

if ! grep -q 'alias activate=' "$SHELL_RC"; then
    echo "alias activate='. venv/bin/activate'" >> "$SHELL_RC"
    echo "Added 'activate' alias to $SHELL_RC"
fi

# 設定を即時反映
source "$SHELL_RC"

echo "Setup completed at $(date)." >> "$LOGFILE"
echo "Setup completed at $(date)."

echo "You can now activate the virtual environment with: activate"
