#!/bin/bash

# Plain text and docs
duti -s dev.zed.Zed .txt all
duti -s dev.zed.Zed .md all
duti -s dev.zed.Zed .markdown all
duti -s dev.zed.Zed .log all
duti -s dev.zed.Zed .csv all
duti -s dev.zed.Zed .tsv all

# Data and config
duti -s dev.zed.Zed .json all
duti -s dev.zed.Zed .yaml all
duti -s dev.zed.Zed .yml all
duti -s dev.zed.Zed .xml all

# Shell
duti -s dev.zed.Zed .sh all
duti -s dev.zed.Zed .bash all
duti -s dev.zed.Zed .zsh all

# Code
duti -s dev.zed.Zed .js all
duti -s dev.zed.Zed .ts all
duti -s dev.zed.Zed .css all
duti -s dev.zed.Zed .py all
duti -s dev.zed.Zed .rb all
duti -s dev.zed.Zed .c all
duti -s dev.zed.Zed .h all
duti -s dev.zed.Zed .cpp all
duti -s dev.zed.Zed .java all
duti -s dev.zed.Zed .swift all
duti -s dev.zed.Zed .php all

# Generic fallback for plain text files
duti -s dev.zed.Zed public.plain-text all
