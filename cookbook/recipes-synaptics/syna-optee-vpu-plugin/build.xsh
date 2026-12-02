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

print("building syna-optee-vpu-plugin ...", color=Color.WHITE, bg_color=BgColor.GREEN)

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

# the plugin only needs the optee_client headers (tee_plugin_method.h),
# it is not linked against libteec, tee-supplicant dlopen() it at runtime
_TEEC_EXPORT = f"{_REPO_PATH}/optee_client/libteec"

os.chdir(_PLUGIN_SRC)

# clean any previous build objects
make clean

make all \
    CROSS_COMPILE=aarch64-linux-gnu- \
    CC=aarch64-linux-gnu-gcc \
    @(f"TEEC_EXPORT={_TEEC_EXPORT}")

if not os.path.exists(f"{_PLUGIN_SRC}/{_PLUGIN_UUID}.plugin"):
    Error_Out(
        f"{_PLUGIN_UUID}.plugin was not generated",
        Error.ENOFOUND
    )

print("Building syna-optee-vpu-plugin, OK", color=Color.WHITE, bg_color=BgColor.GREEN)
