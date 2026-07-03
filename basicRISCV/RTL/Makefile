# Define project-specific variables
TOP=SOC
PCF_FILE=VSDSquadronFM
BOARD_FREQ=10
CPU_FREQ=12
FPGA_VARIANT=up5k
FPGA_PACKAGE=sg48
VERILOG_FILE= riscv.v

#Uart Var	
PICO_DEVICE=/dev/ttyUSB0   # replace by the terminal used by your device
BAUDS=9600

build:
	yosys  -q -p "synth_ice40 -abc9 -device u -dsp -top $(TOP) -json $(TOP).json" $(VERILOG_FILE)
	nextpnr-ice40 --force --json $(TOP).json --pcf $(PCF_FILE).pcf --asc $(TOP).asc --freq $(BOARD_FREQ) --$(FPGA_VARIANT) --package $(FPGA_PACKAGE) --opt-timing
	icetime -p $(PCF_FILE).pcf -P $(FPGA_PACKAGE) -r $(TOP).timings -d $(FPGA_VARIANT) -t $(TOP).asc
	icepack -s $(TOP).asc $(TOP).bin

flash:
	iceprog $(TOP).bin

clean:
	rm -rf $(TOP).blif $(TOP).asc $(TOP).bin $(TOP).json $(TOP).timings

terminal:
	sudo picocom -b $(BAUDS) $(PICO_DEVICE) --imap lfcrlf,crcrlf --omap delbs,crlf --send-cmd "ascii-xfr -s -l 30 -n"


test_gpio_update:
	make test_gpio.bram.elf
	./firmware_words test_gpio.bram.elf -ram 6144 -max addr 6144 -out test_gpio.hex
	cp test_gpio.hex ../RTL/firmware.hex

test_spi_update:
	make test_spi.bram.elf
	./firmware_words test_spi.bram.elf -ram 6144 -max addr 6144 -out test_spi.hex
	cp test_spi.hex ../RTL/firmware.hex
