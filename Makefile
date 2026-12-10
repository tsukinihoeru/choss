# Rust kernel build driver.
#
#   make qvirt              build kernel ELF for QEMU virt
#   make qvirt run          build + boot in QEMU
#   make qvirt debug        build + boot paused, gdb stub on localhost:1234
#   make opirv              build kernel ELF for the Orange Pi RV
#   make opirv bin          build flat kernel.bin for U-Boot (fatload / loadx, then go)
#   make clean
#   make qemu               build the patched QEMU into toolchain/qemu/install
#
# Add PROFILE=release to any of the above for an optimized build.
#
# Board-specific settings live in mk/<board>.mk; shared Cargo/toolchain
# settings live in mk/common.mk.

BOARDS := qvirt opirv
BOARD  := $(firstword $(filter $(BOARDS),$(MAKECMDGOALS)))
ACTION := $(filter-out $(BOARDS),$(MAKECMDGOALS))

.PHONY: $(BOARDS) clean qemu

ifneq ($(BOARD),)
include mk/common.mk
include mk/$(BOARD).mk

# `make qvirt` alone means `make qvirt build`. With an action (`make qvirt run`)
# the board goal does nothing itself; the action goal does the work.
$(BOARD): $(if $(ACTION),,build)
	@:
else ifneq ($(filter-out clean qemu,$(MAKECMDGOALS)),)
$(error Usage: make <$(BOARDS)> [build|run|debug|bin], make qemu, or make clean)
endif

clean:
	cargo clean
	rm -f kernel.bin

# Not removed by `make clean`: rebuilding QEMU takes minutes.
qemu:
	toolchain/qemu/build.sh
