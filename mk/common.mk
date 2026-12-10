# Shared settings for every board. Included by the top-level Makefile *before*
# mk/$(BOARD).mk, so everything here uses `=` (expanded late) where it depends
# on board variables like KIMG_START.

# ---- Rust / Cargo ----------------------------------------------------------

# Matches the C kernel's -march=rv64imac -mabi=lp64 (no FPU registers used).
TARGET  := riscv64imac-unknown-none-elf
# Package name in Cargo.toml (`cargo init --name kernel`).
CRATE   ?= kernel
PROFILE ?= debug

# Each board gets its own target dir: KIMG_START and RUSTFLAGS differ per board,
# so sharing one dir would force a full rebuild every time you switch boards.
TARGET_DIR = target/$(BOARD)
KERNEL_ELF = $(TARGET_DIR)/$(TARGET)/$(PROFILE)/$(CRATE)

CARGO_FLAGS  = --target $(TARGET) --target-dir $(TARGET_DIR)
CARGO_FLAGS += --features $(BOARD)
CARGO_FLAGS += $(if $(filter release,$(PROFILE)),--release)

# Link with our own linker script at the board's load address. This is the
# Rust equivalent of `-T kernel.ld --defsym KIMG_START=...` in sys/kernel.mk.
# Note: setting RUSTFLAGS in the environment overrides any `rustflags` in
# .cargo/config.toml, so keep link flags here, not there.
RUSTFLAGS  = -C link-arg=-T$(CURDIR)/kernel.ld
RUSTFLAGS += -C link-arg=--defsym=KIMG_START=$(KIMG_START)
RUSTFLAGS += -C force-frame-pointers=yes
export RUSTFLAGS

# Compile-time board constants (the old -DRAM_MB / -DCPU_CNT).
# Read them in Rust with env!("RAM_MB") / option_env!("CPU_CNT").
export RAM_MB
export CPU_CNT

# ---- GNU binutils (objcopy for kernel.bin, gdb for debugging) --------------

PREFIX  ?= $(if $(shell command -v riscv64-unknown-elf-objcopy),riscv64-unknown-elf-,riscv64-elf-)
OBJCOPY  = $(PREFIX)objcopy
OBJDUMP  = $(PREFIX)objdump
GDB      = $(PREFIX)gdb

# ---- Common targets ---------------------------------------------------------

# Always hand off to Cargo; it tracks Rust dependencies better than Make can.
.PHONY: build disasm
build:
	cargo build $(CARGO_FLAGS)

disasm: build
	$(OBJDUMP) -d $(KERNEL_ELF) | less
