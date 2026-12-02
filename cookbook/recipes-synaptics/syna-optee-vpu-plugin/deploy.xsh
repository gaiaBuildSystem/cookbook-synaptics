#!/usr/bin/env xonsh

# Copyright (c) 2025 MicroHobby
# SPDX-License-Identifier: MIT

# use the xonsh environment to update the OS environment
$UPDATE_OS_ENVIRON = True
# always return if a cmd fails
$XONSH_SUBPROC_CMD_RAISE_ERROR = True


import os
import json
import os.path
from torizon_templates_utils.colors import print,BgColor,Color
from torizon_templates_utils.errors import Error_Out,Error

print("deploy syna-optee-vpu-plugin ...", color=Color.WHITE, bg_color=BgColor.GREEN)

# get the common variables
_ARCH = os.environ.get('ARCH')
_MACHINE = os.environ.get('MACHINE')
_BUILD_PATH = os.environ.get('BUILD_PATH')

# read the meta data
meta = json.loads(os.environ.get('META', '{}'))

# get the actual script path, not the process.cwd
_path = os.path.dirname(os.path.abspath(__file__))

_IMAGE_MNT_BOOT = f"{_BUILD_PATH}/tmp/{_MACHINE}/mnt/boot"
_IMAGE_MNT_ROOT = f"{_BUILD_PATH}/tmp/{_MACHINE}/mnt/root"
os.environ['IMAGE_MNT_BOOT'] = _IMAGE_MNT_BOOT
os.environ['IMAGE_MNT_ROOT'] = _IMAGE_MNT_ROOT
_REPO_PATH = f"{_BUILD_PATH}/tmp/{_MACHINE}/syna-tee-optee"
_PLUGIN_UUID = "1316a183-894d-43fe-9893-bb946ae103f0"
_PLUGIN_SRC = f"{_REPO_PATH}/ta/vpu/plugin"

# the Debian tee-supplicant package (installed by targetDeps) is built with
# CFG_TEE_PLUGIN_LOAD_PATH=/usr/lib/tee-supplicant/plugins/ on bookworm,
# trixie and forky, so the plugin needs to be deployed there
_PLUGIN_DIR = "/usr/lib/tee-supplicant/plugins"

sudo mkdir -p @(f"{_IMAGE_MNT_ROOT}{_PLUGIN_DIR}")
sudo install -m 0644 \
    @(f"{_PLUGIN_SRC}/{_PLUGIN_UUID}.plugin") \
    @(f"{_IMAGE_MNT_ROOT}{_PLUGIN_DIR}/{_PLUGIN_UUID}.plugin")

print("deploy syna-optee-vpu-plugin, OK", color=Color.WHITE, bg_color=BgColor.GREEN)
