# QEMU `virt` machine.

KIMG_START = 0x80080000
RAM_MB     = 64
CPU_CNT    = 4

# Prefer the patched QEMU (8 UARTs on virt) if it's been built with
# `make qemu`; otherwise use whatever qemu-system-riscv64 is on PATH.
PATCHED_QEMU := $(abspath toolchain/qemu/install/bin/qemu-system-riscv64)
QEMU ?= $(if $(wildcard $(PATCHED_QEMU)),$(PATCHED_QEMU),qemu-system-riscv64)

# OpenSBI firmware. Copy sys/board/qvirt/osbi181q.bin here, or set
# OPENSBI=default to use the copy bundled with QEMU.
OPENSBI ?= firmware/osbi181q.bin

QEMUOPTS  = -machine virt -nographic -m $(RAM_MB)M -smp $(CPU_CNT)
QEMUOPTS += -bios $(OPENSBI)
QEMUOPTS += -global virtio-mmio.force-legacy=false
QEMUOPTS += -serial mon:stdio

# Optional disk image for a virtio-blk device: make qvirt run FSIMG=disk.img
ifneq ($(FSIMG),)
QEMUOPTS += -drive file=$(FSIMG),format=raw,if=none,id=blk0
QEMUOPTS += -device virtio-blk-device,drive=blk0
endif

.PHONY: run debug gdb
run: build
	$(QEMU) $(QEMUOPTS) -kernel $(KERNEL_ELF)

# -S: start paused, -s: gdb server on :1234. Then `make qvirt gdb` in another terminal.
debug: build
	$(QEMU) $(QEMUOPTS) -kernel $(KERNEL_ELF) -S -s

gdb:
	$(GDB) $(KERNEL_ELF) -ex 'target remote :1234'
