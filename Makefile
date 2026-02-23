SRC = src/computer.v src/cpu.v
TEST_SRC = $(SRC) src/test.v
BIN_DIR = bin
BIN = $(BIN_DIR)/run
OUTPUT_DIR = out
WAVES = $(OUTPUT_DIR)/test.vcd

all: test

prepare:
	@mkdir -p $(BIN_DIR)
	@mkdir -p $(OUTPUT_DIR)

build: prepare
	iverilog $(SRC) -o $(BIN)

build_test: prepare
	iverilog $(TEST_SRC) -o $(BIN)

just_run:
	./$(BIN)

run: build just_run

test: build_test just_run

waves: test
	gtkwave $(WAVES)

clean:
	rm -rf $(BIN_DIR)
	rm -rf $(OUTPUT_DIR)
