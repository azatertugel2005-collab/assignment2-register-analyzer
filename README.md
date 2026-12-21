# Assignment 2: Register and Memory Operations Analyzer

**Repository:** [assignment2-register-analyzer](https://github.com/azatertugel2005-collab/assignment2-register-analyzer)  
**Source File:** `src/register_analyzer.asm`  
**Architecture:** x86-64 (NASM syntax, SASM IDE)

---

## A. Project Overview

This project is an x86-64 assembly program developed in **NASM** and tested in the **SASM** debugger. The purpose of the **Register and Memory Operations Analyzer** is to demonstrate low-level CPU mechanics by inspecting register behavior, memory addressing, processor flags, and bitwise operations during step-by-step execution.

**Implemented functionality:**

- General-purpose register assignments across 64-bit, 32-bit, 16-bit, and 8-bit sizes.  
- Experiment showing how modifying sub-registers affects their parent 64-bit register.  
- Register, immediate, direct, register-indirect, based-indexed, and displacement + indexed memory addressing modes.  
- Arithmetic experiments isolating the Zero (`ZF`), Carry (`CF`), Sign (`SF`), and Overflow (`OF`) flags.  
- 8-bit bitwise operations (`AND`, `OR`, `XOR`, `NOT`) with results stored in memory.

---

## B. Register Organization

### General-Purpose Registers and Size Relationships

In x86-64, general-purpose registers such as `RAX`, `RBX`, `RCX`, and `RDX` are 64 bits wide, and smaller legacy registers map directly to their lower bits:

- **64-bit:** `RAX`, `RBX`, `RCX`, `RDX`  
- **32-bit (lower half):** `EAX`, `EBX`, `ECX`, `EDX`  
- **16-bit (lowest word):** `AX`, `BX`, `CX`, `DX`  
- **8-bit (low/high bytes of 16-bit):** `AL`/`AH`, `BL`/`BH`, `CL`/`CH`, `DL`/`DH`

**Register Modification Experiment (`RAX`):**

1. Initial load: `RAX = 0x123456789ABCDEF0`  
2. Modify `AL = 0x55`: only the lowest 8 bits change (`RAX = 0x123456789ABCDE55`).  
3. Modify `AX = 0x1122`: only the lowest 16 bits change (`RAX = 0x123456789ABC1122`).  
4. Modify `EAX = 0xAABBCCDD`: **the upper 32 bits are automatically cleared to zero** (`RAX = 0x00000000AABBCCDD`).

> **Why writing to `EAX` clears the upper 32 bits of `RAX`:**  
> In x86-64, writing to a 32-bit register automatically fills the upper 32 bits of the 64-bit register with zeros. This is a rule of the architecture: the CPU treats the result as a fresh 64-bit value and does not need to keep or read the old upper half, which makes execution simpler and faster. Writing to 8-bit or 16-bit registers (`AL`, `AX`) leaves the upper bits untouched so older 16-bit/8-bit code still works.

### Special-Purpose and Segment Registers

| Register | Type | Purpose |
| :---- | :---- | :---- |
| `RIP` | Special-purpose | **Instruction Pointer** — holds the memory address of the next instruction to execute. Advances automatically after each instruction. |
| `RFLAGS` | Special-purpose | **Processor Flags** — stores status, control, and system flags (such as `ZF`, `CF`, `SF`, `OF`) updated by CPU operations. |
| `RSP` | Special-purpose | **Stack Pointer** — points to the top of the current call stack. |
| `RBP` | Special-purpose | **Base Pointer** — marks the base of the current stack frame for local variables and debugging. |
| `CS` | Segment | **Code Segment** — defines the segment containing executable instructions. |
| `DS` | Segment | **Data Segment** — points to the segment containing program data. |
| `SS` | Segment | **Stack Segment** — points to the segment used for the stack. |
| `ES` | Segment | **Extra Segment** — an additional data segment register used by certain string/memory instructions. |

*Note: In 64-bit mode, segment registers are managed by the OS in a flat memory model and are not modified in this program.*

### Screenshots (SASM Debugger)

- Variables loaded (`RAX = 100`, then `AL = 0x3A` and `DX = 0x1234`):

  ![RAX = 100](docs/screenshots/01_initial_rax_100.png)

  ![Loaded registers](docs/screenshots/02_loaded_registers.png)

- Before modifying `AL` (`RAX = 0x123456789ABCDEF0`):

  ![RAX Initial](docs/screenshots/03_rax_full.png)

- After `mov al, 0x55`:

  ![RAX after AL](docs/screenshots/04_rax_after_al.png)

- After `mov ax, 0x1122`:

  ![RAX after AX](docs/screenshots/05_rax_after_ax.png)

- After `mov eax, 0xAABBCCDD`:

  ![RAX after EAX](docs/screenshots/06_rax_after_eax.png)

### RIP and RSP During Execution

| Moment | RIP | RSP |
| :---- | :---- | :---- |
| Before `mov al, 0x55` | `0x401512` | `0x60fe68` |
| After `mov al, 0x55` | `0x401514` | `0x60fe68` |

![RIP before](docs/screenshots/18_rip_before.png)

![RIP after](docs/screenshots/19_rip_after.png)

`RIP` increased by **2 bytes** (from `0x401512` to `0x401514`) because the instruction `mov al, 0x55` is encoded in 2 bytes in memory (1 byte for the opcode and 1 byte for the immediate value `0x55`). After executing it, `RIP` automatically moves to the address of the next instruction.

`RSP` did not change (`0x60fe68`) because `mov al, 0x55` only updates a register and does not touch the stack. `RSP` only changes when stack instructions like `push`, `pop`, `call`, or `ret` are executed (or when `RSP` is modified directly).

---

## C. Addressing Modes

### Register vs. Immediate Addressing

- **Register addressing:** both operands are CPU registers (e.g., `mov rax, rbx`, where `RBX` is the source and `RAX` is the destination).  
- **Immediate addressing:** the source operand is a constant encoded directly inside the instruction (e.g., `mov rcx, 100` and `mov rdx, 0x1234`).

### Memory Addressing Modes

In x86-64, effective memory addresses are calculated using the formula:

$$\text{Effective Address} = \text{Base} + (\text{Index} \times \text{Scale}) + \text{Displacement}$$

Since the `numbers` array (`10, 20, 30, 40, 50`) consists of 64-bit integers (`dq`), each element occupies **8 bytes**, so the scale factor is `8`.

| Mode | Instruction | Calculation | Result | Stored In |
| :---- | :---- | :---- | :---- | :---- |
| **Direct** | `mov rax, [numbers]` | Address of label `numbers` | `10` | `res_direct` |
| **Register Indirect** | `lea rbx, [numbers]`<br>`mov rax, [rbx]` | Address held in `RBX` | `10` | `res_indirect` |
| **Based-Indexed** | `mov rcx, 2`<br>`mov rax, [rbx + rcx*8]` | `RBX + 2*8` = `RBX + 16` | `30` | `res_based_idx` |
| **Displacement** | `mov rax, [rbx + 8]` | `RBX + 8` (`numbers[1]`) | `20` | `res_disp_1` |
| **Displacement** | `mov rax, [rbx + 16]` | `RBX + 16` (`numbers[2]`) | `30` | `res_disp_2` |
| **Base + Index + Displacement** | `mov rcx, 3`<br>`mov rax, [rbx + rcx*8 + 8]` | `RBX + 3*8 + 8` = `RBX + 32` (`numbers[4]`) | `50` | `res_disp_4` |

### Screenshots (Memory Inspection)

![Array in memory](docs/screenshots/20_memory_numbers.png)

![Memory Addressing](docs/screenshots/16_memory_addressing.png)

---

## D. Processor Flags

Arithmetic instructions update the `RFLAGS` register to reflect the outcome of the operation:

- **ZF (Zero Flag):** Set to `1` if the result is `0`.  
- **CF (Carry Flag):** Set to `1` if an unsigned operation produces a carry out or a borrow.  
- **SF (Sign Flag):** Copies the most significant bit (MSB) of the result (`1` for negative in two's complement).  
- **OF (Overflow Flag):** Set to `1` if a signed operation exceeds the representable range for the operand size.

### Flag Analysis Table

| Operation | Result (Hex) | ZF | CF | SF | OF | Explanation |
| :---- | :---- | :---: | :---: | :---: | :---: | :---- |
| `25 - 25` (64-bit) | `0x0` | `1` | `0` | `0` | `0` | Exact zero result sets `ZF=1`; no borrow, sign, or overflow. |
| `3 - 5` (16-bit) | `0xFFFE` | `0` | `1` | `1` | `0` | Unsigned borrow sets `CF=1`. MSB (bit 15) is `1`, so `SF=1`. Signed result is `-2` (valid), so `OF=0`. |
| `127 + 1` (8-bit) | `0x80` | `0` | `0` | `1` | `1` | Max signed 8-bit value (`+127`) wraps to `-128` (`0x80`), setting `OF=1` and `SF=1`. |

> **Signed Overflow (`OF`) vs. Unsigned Carry (`CF`):**  
> `CF` is used for **unsigned** arithmetic (detects carry/borrow outside $[0, 2^{n}-1]$). `OF` is used for **signed** two's complement arithmetic (detects when the result wraps across the sign boundary, e.g., positive + positive = negative).

*Note: Before `sub rax, 25`, the program runs `test rsp, rsp` to clear `ZF` to `0` so the screenshot proves that `sub` itself sets `ZF=1`. Also, after `127 + 1`, `AX` shows `0xFF80` because `0xFF` remains in `AH` from the previous 16-bit subtraction; the 8-bit result in `AL` is `0x80`.*

### Screenshots (`RFLAGS` in SASM)

- Before `25 - 25` (`ZF = 0`):

  ![Flags before](docs/screenshots/07_flags_before_sub.png)

- After `25 - 25`:

  ![Flags ZF](docs/screenshots/08_flags_zf.png)

  ![Result](docs/screenshots/08b_result_zero.png)

- After `3 - 5`:

  ![Flags CF SF](docs/screenshots/09_flags_cf_sf.png)

  ![Result](docs/screenshots/09b_result_fffe.png)

- After `127 + 1`:

  ![Flags OF](docs/screenshots/10_flags_of.png)

  ![Result](docs/screenshots/10b_result_80.png)

---

## E. Bitwise Operations

Using 8-bit operands `bit_a = 0x3C` (`0011 1100`) and `bit_b = 0x0F` (`0000 1111`) in register `AL`:

| Operation | Operand A (Hex / Bin) | Operand B (Hex / Bin) | Result (Hex / Bin) | Behavior |
| :---- | :---- | :---- | :---- | :---- |
| **AND** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x0C` (`0000 1100`) | Keeps bit `1` only where **both** operands have `1` (bits 2 and 3). |
| **OR** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x3F` (`0011 1111`) | Sets bit `1` where **either** operand has `1` (bits 0–5). |
| **XOR** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x33` (`0011 0011`) | Sets bit `1` where corresponding bits **differ** (bits 0, 1, 4, 5). |
| **NOT** | `0x3C` (`0011 1100`) | — | `0xC3` (`1100 0011`) | Inverts every bit (`0` → `1`, `1` → `0`). |

> **Why `NOT` does not modify processor flags:**  
> Unlike `AND`, `OR`, and `XOR`, the `NOT` instruction performs a pure one's complement bit inversion without performing an arithmetic/logical test, so by x86 architecture specification it leaves `RFLAGS` unchanged.

### Screenshots (Bitwise Results)

- `AND` (`0x0C`):

  ![Bitwise AND](docs/screenshots/11_and_result.png)

- `OR` (`0x3F`):

  ![Bitwise OR](docs/screenshots/12_or_result.png)

- `XOR` (`0x33`):

  ![Bitwise XOR](docs/screenshots/13_xor_result.png)

- `NOT`: flags before and after are the same (`eflags = 0x206`):

  ![Before NOT](docs/screenshots/14_not_before.png)

  ![Bitwise NOT](docs/screenshots/15_not_after.png)

- All results stored in memory:

  ![Bitwise results in memory](docs/screenshots/17_memory_bitwise.png)

---

## F. Instructions to Compile and Run

### Requirements

- **IDE:** SASM (SimpleASM)  
- **Assembler:** NASM (x86-64 mode)  
- **OS:** Linux or Windows (64-bit)

### Steps in SASM

1. Open **SASM**.  
2. Go to **Settings → Build** and select **NASM** and **x64**.  
3. Open `src/register_analyzer.asm`.  
4. Press **F9** (Build) to assemble and link the program.  
5. Place breakpoints after the key instructions (remembering that the debugger pauses **before** executing the marked line).  
6. Press **F5** (Debug) and step through the code using **F10** while inspecting the **Registers** and **Memory** windows.

---

## G. Reflection

Working on this assignment gave me a much clearer understanding of how x86-64 registers are structured and how sub-registers interact with their full 64-bit parents—especially the rule that writing to a 32-bit register like `EAX` clears the upper 32 bits of `RAX`. Implementing the memory addressing modes also showed how the CPU computes effective addresses from a base, scaled index, and displacement, which makes array traversal very clean and predictable once you account for element size (8 bytes for `dq`).

Inspecting the processor flags in the debugger highlighted why `ZF`, `CF`, `SF`, and `OF` are essential for conditional branching and distinguishing signed overflow from unsigned carry. Similarly, practicing `AND`, `OR`, `XOR`, and `NOT` in 8-bit registers made bit masking and inversion intuitive. One challenge I encountered was placing breakpoints accurately in the debugger and making sure earlier instructions did not leave stale flag values (such as `ZF` staying `1` from `xor rdx, rdx` before `sub rax, 25`). Another difficulty was that `eflags` was not immediately visible in the SASM Registers window, so I had to inspect the flag values separately while stepping through the program.