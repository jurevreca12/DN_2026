current_dir := ${CURDIR}
ANVIL_HOME ?= $(HOME)/opt/anvil
TARGET := nexys4ddr
TOP := top
SOURCES := ${current_dir}/build/converted/baudgen.v \
           ${current_dir}/build/converted/btnpulse.v \
           ${current_dir}/build/converted/flopenr.v \
           ${current_dir}/build/converted/hellotxctrl.v \
           ${current_dir}/build/converted/msgrom.v \
           ${current_dir}/build/converted/mux2.v \
           ${current_dir}/build/converted/shiftreg.v \
           ${current_dir}/build/converted/top.v \
           ${current_dir}/build/converted/uarttx.v \
           ${current_dir}/build/converted/uarttxctrl.v
XDC := ${current_dir}/Nexys-A7-100T-Master.xdc

include ${current_dir}/common/common.mk
