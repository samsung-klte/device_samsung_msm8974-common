# Copyright (C) 2017-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Custom boot/recovery image builder for Samsung MSM8974 (klte):
# - Generates Qualcomm separated dt.img via source-built dtbToolLineage
# - Packs boot.img & recovery.img via AOSP mkbootimg (--dt)
# - Appends Samsung SEANDROIDENFORCE trailer

DTBTOOL := $(HOST_OUT_EXECUTABLES)/dtbToolLineage

ifeq ($(strip $(BOARD_KERNEL_SEPARATED_DT)),true)
INSTALLED_DTIMAGE_TARGET := $(PRODUCT_OUT)/dt.img

possible_dtb_dirs = $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/

ifneq ($(TARGET_PREBUILT_DT),)
$(INSTALLED_DTIMAGE_TARGET): $(TARGET_PREBUILT_DT)
	$(hide) mkdir -p $(dir $@)
	$(hide) cp $< $@
else
define build-dtimage-target
	$(call pretty,"Target dt image: $@")
	$(hide) for dir in $(possible_dtb_dirs); do \
		if [ -d "$$dir" ]; then \
			dtb_dir="$$dir"; \
			break; \
		fi; \
	done; \
	$(DTBTOOL) $(BOARD_DTBTOOL_ARGS) -o $@ -s $(BOARD_KERNEL_PAGESIZE) -p $(KERNEL_OUT)/scripts/dtc/ "$$dtb_dir"
	$(hide) chmod a+r $@
endef

$(INSTALLED_DTIMAGE_TARGET): $(DTBTOOL) $(INSTALLED_KERNEL_TARGET)
	$(build-dtimage-target)
	@echo "Made DT image: $@"
endif

.PHONY: dtimage
dtimage: $(INSTALLED_DTIMAGE_TARGET)

BOOTIMAGE_DT_ARG := --dt $(INSTALLED_DTIMAGE_TARGET)
BOOTIMAGE_DT_DEP := $(INSTALLED_DTIMAGE_TARGET)
endif

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS) $(INSTALLED_KERNEL_TARGET) $(BOOTIMAGE_DT_DEP)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) --kernel $(INSTALLED_KERNEL_TARGET) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) $(BOOTIMAGE_DT_ARG) --output $@
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)
	@echo "Made boot image: $@"

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(BOOTIMAGE_DT_DEP)
	$(call pretty,"Target recovery image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) $(BOOTIMAGE_DT_ARG) --output $@
	$(hide) echo -n "SEANDROIDENFORCE" >> $@
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
	@echo "Made recovery image: $@"
