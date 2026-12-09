import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


async def load_operands(dut, a, b):
    dut.ui_in.value = a & 0xFF
    dut.uio_in.value = 0b001  # load_a = 1
    await ClockCycles(dut.clk, 1)

    dut.ui_in.value = b & 0xFF
    dut.uio_in.value = 0b010  # load_b = 1
    await ClockCycles(dut.clk, 1)

    dut.uio_in.value = 0b000
    await ClockCycles(dut.clk, 1)


@cocotb.test()
async def test_project(dut):
    clock = Clock(dut.clk, 100, units="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 1)

    # Uji 1: Addition (25 + 15 = 40)
    await load_operands(dut, 25, 15)
    dut.uio_in.value = 0b000  # sub = 0
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 40
    assert ((int(dut.uio_out.value) >> 6) & 1) == 0  # cout = 0
    assert ((int(dut.uio_out.value) >> 7) & 1) == 0  # overflow = 0

    # Uji 2: Subtraction (50 - 20 = 30, cout = 1)
    await load_operands(dut, 50, 20)
    dut.uio_in.value = 0b100  # sub = 1
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 30
    assert ((int(dut.uio_out.value) >> 6) & 1) == 1  # cout = 1
    assert ((int(dut.uio_out.value) >> 7) & 1) == 0  # overflow = 0

    # Uji 3: Signed Overflow (100 + 50 = 150 > +127)
    await load_operands(dut, 100, 50)
    dut.uio_in.value = 0b000  # sub = 0
    await ClockCycles(dut.clk, 1)
    assert int(dut.uo_out.value) == 150
    assert ((int(dut.uio_out.value) >> 7) & 1) == 1  # overflow = 1
