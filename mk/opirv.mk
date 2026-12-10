# Orange Pi RV (StarFive JH7110), booted from U-Boot.
#
# U-Boot's `go 0x400A0000` jumps to raw bytes; it doesn't parse ELF headers. So
# the board needs a flat binary whose first byte is the entry point (the
# linker script must place .text.start first).

KIMG_START = 0x400A0000
RAM_MB     = 2048
# No CPU_CNT: the hart list comes from the board's own config.

.PHONY: bin
bin: build
	$(OBJCOPY) -O binary --set-section-flags .bss=alloc,load,contents \
		$(KERNEL_ELF) kernel.bin
	@echo "kernel.bin ready: fatload/loadx to $(KIMG_START), then go $(KIMG_START)"
