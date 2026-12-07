ifeq ($(SVA),1)
override SIM := verilator
VERILOG_SOURCES += $(CURDIR)/sva/checker.sv \
$(CURDIR)/sva/bind.sv
EXTRA_ARGS += --assert --coverage-user
endif