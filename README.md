# 8-Point Fast Fourier Transform (FFT) in Verilog / SystemVerilog

This repository contains a Verilog / SystemVerilog implementation of an **8-Point Radix-2 Decimation-in-Time (DIT) Fast Fourier Transform (FFT)** module (`fft_8`) along with a comprehensive testbench (`fft_tb`).

---

## 📌 Project Overview

The 8-point FFT converts a time-domain sequence of 8 complex numbers into its frequency-domain representation (Discrete Fourier Transform).

* **Algorithm**: Radix-2 Decimation-In-Time (DIT) 8-Point FFT
* **Data Type**: Double-precision floating-point (`real`) for real and imaginary components
* **Butterfly Stages**: 3 Stages (2-Point, 4-Point, and 8-Point FFT stages)
* **Simulation Tool**: Icarus Verilog (`iverilog`), `vvp`, and GTKWave

---

## 📂 Repository Files

| File | Description |
| :--- | :--- |
| `fft.v` | Core 8-Point FFT module (`fft_8`) and complex multiplication task (`multiply`) |
| `fft_testbench.v` | Testbench (`fft_tb`) applying test inputs `[1, 2, 3, 4, 5, 6, 7, 8]` and generating VCD dump |
| `fft.vcd` | Value Change Dump file generated after simulation for waveform viewing |
| `README.md` | Project documentation and usage guide |

---

## 📐 Mathematical & Architectural Details

### 1. Bit-Reversal Order (Input)
In Radix-2 DIT FFT, the 8 input samples are permuted into bit-reversed order before processing:
* $x[0] \rightarrow \text{Index } 0$ (`inp_real[0]`)
* $x[4] \rightarrow \text{Index } 1$ (`inp_real[4]`)
* $x[2] \rightarrow \text{Index } 2$ (`inp_real[2]`)
* $x[6] \rightarrow \text{Index } 3$ (`inp_real[6]`)
* $x[1] \rightarrow \text{Index } 4$ (`inp_real[1]`)
* $x[5] \rightarrow \text{Index } 5$ (`inp_real[5]`)
* $x[3] \rightarrow \text{Index } 6$ (`inp_real[3]`)
* $x[7] \rightarrow \text{Index } 7$ (`inp_real[7]`)

### 2. Twiddle Factors ($W_8^k = e^{-j \frac{2\pi k}{8}}$)
* $W_8^0 = 1.0 + j0.0$
* $W_8^1 = 0.7071 - j0.7071$
* $W_8^2 = 0.0 - j1.0$
* $W_8^3 = -0.7071 - j0.7071$

---

## 🚀 How to Run with Icarus Verilog (`iverilog`)

### Step 1: Compile the Verilog Source Files
Run `iverilog` with the `-g2012` flag enabled for SystemVerilog support:
```bash
iverilog -g2012 -o fft_sim fft.v fft_testbench.v
```

### Step 2: Run the Simulation
Execute the compiled simulation binary with `vvp`:
```bash
vvp fft_sim
```

---

## 📊 Viewing Waveforms with GTKWave

To view the formatted waveforms with pre-configured input/output signals (Analog Step format):

```bash
# Compile & simulate
iverilog -g2012 -o fft_sim fft.v fft_testbench.v
vvp fft_sim

# Open in GTKWave with pre-configured signal layout
gtkwave fft.vcd fft.gtkw &
```

### 📈 Waveform Screenshot
![GTKWave Waveform Graph](graph.png)

### Why the waveform was flat before & How we fixed it:
1. **Unpacked Real Arrays in Icarus Verilog**: By default, `$dumpvars` in Icarus Verilog does NOT dump unpacked arrays (`real signal[0:7]`). We added scalar mapping signals (`inp_r0..r7`, `out_r0..r7`, `out_i0..i7`) to force `iverilog` to dump all 24 signals into `fft.vcd`.
2. **Time-Varying Test Sequences**: Instead of a single static snapshot at `t=0`, the testbench now applies 5 distinct input patterns over time (Ramp, DC, Impulse, Alternating, and Cosine wave).
3. **Pre-configured GTKWave View (`fft.gtkw`)**: GTKWave will now automatically display all signals formatted as Analog step waveforms.

---

## ✅ Testbench Output & Expected Results

### Input Sequence:
```text
inp = [1, 2, 3, 4, 5, 6, 7, 8]  (Imaginary components = 0)
```

### Simulation Output (`vvp fft_sim`):
```text
--------------
INPUT SEQUENCE 
--------------
[0]: 1.000000 + j0.000000
[1]: 2.000000 + j0.000000
[2]: 3.000000 + j0.000000
[3]: 4.000000 + j0.000000
[4]: 5.000000 + j0.000000
[5]: 6.000000 + j0.000000
[6]: 7.000000 + j0.000000
[7]: 8.000000 + j0.000000
------------
OUTPUT 
------------
X[0]: 36.000000 + j0.000000
X[1]: -4.000000 + j9.656800
X[2]: -4.000000 + j4.000000
X[3]: -4.000000 + j1.656800
X[4]: -4.000000 + j0.000000
X[5]: -4.000000 - j1.656800
X[6]: -4.000000 - j4.000000
X[7]: -4.000000 - j9.656800
------------
```
