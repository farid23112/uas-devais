import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


async def set_inputs(dut, a_val, b_val, m_val):
    dut.ui_in.value = a_val & 0xFF
    dut.uio_in.value = (m_val << 2) | 0b001  # load_a = 1
    await ClockCycles(dut.clk, 1)

    dut.ui_in.value = b_val & 0xFF
    dut.uio_in.value = (m_val << 2) | 0b010  # load_b = 1
    await ClockCycles(dut.clk, 1)

    dut.uio_in.value = (m_val << 2)          # tahan nilai a dan b
    await ClockCycles(dut.clk, 1)


@cocotb.test()
async def test_project(dut):
    clock = Clock(dut.clk, 10, units="ns")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 1)

    # Format: (a, b, m, expected_s, expected_cout, expected_overflow)
    test_vectors = [
        (5,   3,   0, 8,   0, 0),  # 5 + 3 = 8
        (5,   3,   1, 2,   1, 0),  # 5 - 3 = 2 (no borrow -> cout=1)
        (20,  15,  0, 35,  0, 0),  # 20 + 15 = 35
        (15,  20,  1, 251, 0, 0),  # 15 - 20 = -5 (0xFB, borrow -> cout=0)
        (100, 50,  0, 150, 0, 1),  # 100 + 50 = 150 (signed overflow=1)
        (200, 100, 0, 44,  1, 0),  # 200 + 100 = 300 (cout=1)
    ]

    for a_val, b_val, m_val, exp_s, exp_cout, exp_ovf in test_vectors:
        await set_inputs(dut, a_val, b_val, m_val)
        assert int(dut.uo_out.value) == exp_s
        assert ((int(dut.uio_out.value) >> 6) & 1) == exp_cout
        assert ((int(dut.uio_out.value) >> 7) & 1) == exp_ovf
