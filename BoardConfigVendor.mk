#
# SPDX-FileCopyrightText: 2026 Silly_p48m
# SPDX-License-Identifier: Apache-2.0
#

VENDOR_PATH := vendor/infinix/X6885

# Guarded so builds succeed both with extracted images in vendor/infinix/X6885/images/
# and when building system/system_ext/product only for external super repacking.
ifneq ($(wildcard $(VENDOR_PATH)/images/vendor_a.img),)
BOARD_PREBUILT_VENDORIMAGE := $(VENDOR_PATH)/images/vendor_a.img
endif
ifneq ($(wildcard $(VENDOR_PATH)/images/odm_a.img),)
BOARD_PREBUILT_ODMIMAGE := $(VENDOR_PATH)/images/odm_a.img
endif
ifneq ($(wildcard $(VENDOR_PATH)/images/vendor_dlkm_a.img),)
BOARD_PREBUILT_VENDOR_DLKMIMAGE := $(VENDOR_PATH)/images/vendor_dlkm_a.img
endif
ifneq ($(wildcard $(VENDOR_PATH)/images/odm_dlkm_a.img),)
BOARD_PREBUILT_ODM_DLKMIMAGE := $(VENDOR_PATH)/images/odm_dlkm_a.img
endif
ifneq ($(wildcard $(VENDOR_PATH)/images/system_dlkm_a.img),)
BOARD_PREBUILT_SYSTEM_DLKMIMAGE := $(VENDOR_PATH)/images/system_dlkm_a.img
endif
