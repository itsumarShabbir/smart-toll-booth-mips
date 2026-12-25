# Smart Toll Booth & Register Simulator

![MIPS](https://img.shields.io/badge/MIPS-Assembly-0b1120?style=flat-square&logoColor=22d3ee)
![MARS](https://img.shields.io/badge/MARS-4.5-0b1120?style=flat-square&logoColor=22d3ee)
![QtSPIM](https://img.shields.io/badge/QtSPIM-compatible-0b1120?style=flat-square&logoColor=22d3ee)

A menu-driven MIPS assembly program written for the **Computer Organization and Assembly Language (COAL)** course at UMT Lahore. It simulates a toll booth and practices arrays, subroutines, the stack, bitwise operations and sorting at the assembly level.

## Overview

You record vehicles passing through a toll lane. Each toll is calculated by a subroutine and stored in an array of up to 10 records. A status register tracks the lane state with individual bits, and the log can be sorted with bubble sort.

## Technologies used

- MIPS assembly
- MARS 4.5 or QtSPIM (the SPIM-based simulators)
- System calls for console input and output

## Main features

- **Interactive menu** with invalid-choice handling
- **Vehicle toll recording** into a 10-word array in memory
- **Tariff calculation** in the `calc_tariff` subroutine: Bike = 100, Car = 300, Truck = 800
- **Exempt/VIP handling:** exempt vehicles pay 0
- **Bitwise status flags** in `status_flags`:
  - bit 0: lane open (set by default)
  - bit 1: buffer full (set when 10 records are stored)
  - bit 2: last vehicle was exempt
- **Stack frame management:** `record_toll` saves and restores `$ra` and `$s0`-`$s2`
- **Bubble sort** of the toll array in ascending order

## Concepts demonstrated

- Arrays and address arithmetic (`sll`, `add`)
- Subroutines with `jal` / `jr $ra`, and argument/return registers (`$a0`, `$a1`, `$v0`)
- Saving and restoring registers on the stack (`$sp`)
- Bit masking and shifting (`andi`, `ori`, `srl`)
- Conditional branches and loops

## Requirements

**MARS 4.5** (Java required) or **QtSPIM**.

## Run it

**MARS 4.5**
1. File → Open → `toll_booth.asm`
2. Run → Assemble (F3)
3. Run → Go (F5), then use the menu in the Run I/O panel

**QtSPIM**
1. File → Load File → `toll_booth.asm`
2. Run/Continue (F5), then use the menu in the console window

## Example usage

```
=== SMART TOLL BOOTH SIMULATOR ===
1. Record Vehicle Toll
2. View Toll Log
3. Sort Tolls (Ascending)
4. Check Lane Status Flags
5. Exit
Choice (1-5):
```

Recording a Car (type `2`, not exempt), a Truck (`3`), an exempt Bike (`1`, exempt) and a Bike (`1`), then choosing **2** and then **3** and **2** again, shows:

```
--- Recorded Tolls ---
300 800 0 100

Tolls sorted in ascending order!

--- Recorded Tolls ---
0 100 300 800
```

## Notes

- The log holds a maximum of 10 records; the 11th attempt prints "Log full".
- A vehicle type other than 1, 2 or 3 is charged the Car rate (300).

## Project structure

```
smart-toll-booth-mips/
├── toll_booth.asm
└── README.md
```

## Author

**Umar Shabbir**, BS Artificial Intelligence, UMT Lahore
[Portfolio](https://itsumarshabbir.github.io) · [LinkedIn](https://www.linkedin.com/in/umar-shabbir-ai)
