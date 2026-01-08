# RC4 Cryptographic System

[中文版本 / Chinese](README.cn.md)

## Project Description

This is an FPGA-based RC4 cryptographic system project implemented in Verilog/SystemVerilog. The project implements the complete RC4 stream cipher algorithm on the DE1-SoC development board, including key scheduling, encryption, and decryption functions. The project includes both a basic version and a Bonus version (with parallel key cracking support).

## Team Information

**Two-Person Team Project**:
- **Dennis Wang**
- **Lucas Lyu**

This project was completed as a two-person team collaboration.

## Main Features

### Basic Version
- **Task 1 - S-Array Initialization**: Initializes RC4's S array (0-255)
- **Task 2a - Key Scheduling Algorithm (KSA)**: Permutes S array using the key
- **Task 2b - Pseudo-Random Generation Algorithm (PRGA)**: Generates keystream and encrypts messages
- **Task 3 - Decryption and Display**: Decrypts encrypted messages and displays them on seven-segment displays

### Bonus Version
- **Parallel Key Cracking**: Uses 4 parallel cores to simultaneously search the key space
- **Brute Force Attack**: Automatically tries different key combinations
- **Success/Fail Signals**: Indicates whether the correct key is found
- **Key Display**: Displays the found key on seven-segment displays

## Project Structure

```
rc4_crypto/
├── basic/                           # Basic version
│   ├── lab4_template_de1soc/       # Project files
│   │   ├── DL_fsm_task1.sv         # Task 1: S-array initialization
│   │   ├── DL_fsm_task2_a.sv       # Task 2a: Key scheduling algorithm
│   │   ├── DL_fsm_task2_b.sv       # Task 2b: Pseudo-random generation algorithm
│   │   ├── DL_fsm_task3.sv         # Task 3: Decryption and display
│   │   ├── DL_task1_task2_task3_Integration.sv  # Integration module
│   │   ├── ksa.sv                  # Top-level module
│   │   ├── Encrypted_message_ROM.v  # Encrypted message ROM
│   │   └── Decrypted_message_RAM.v # Decrypted message RAM
│   └── simulation/                 # Simulation files
│       ├── tb_DL_fsm_task1.sv
│       ├── tb_DL_fsm_task2_a.sv
│       ├── tb_DL_fsm_task2_b.sv
│       ├── tb_DL_fsm_task3.sv
│       └── tb_task1_task2_task3_Integration.sv
├── bonus/                          # Bonus version
│   ├── lab4_template_de1soc/      # Project files
│   │   ├── DL_bonus_Integration.sv # Bonus integration module (parallel support)
│   │   ├── ksa_bonus.sv            # Bonus top-level module
│   │   └── ...                     # Other modules
│   └── simulation/                 # Simulation files
└── template/                       # Original template
    └── lab4_template_de1soc/      # Template files
```

## RC4 Algorithm Description

### Algorithm Flow

1. **Initialization Phase (Task 1)**:
   - Initialize S array to [0, 1, 2, ..., 255]

2. **Key Scheduling Phase (Task 2a)**:
   - Permute S array using the key
   - Algorithm: `j = (j + S[i] + K[i mod keylength]) mod 256`
   - Then swap S[i] and S[j]

3. **Pseudo-Random Generation Phase (Task 2b)**:
   - Generate keystream
   - XOR encrypted message with keystream

4. **Decryption Phase (Task 3)**:
   - Read decrypted message
   - Display result on seven-segment displays

## Main Modules

### 1. DL_fsm_task1
S-array initialization finite state machine:
- Initializes S array to [0, 1, 2, ..., 255]
- Manages memory write operations
- Sets completion flag after initialization

### 2. DL_fsm_task2_a
Key Scheduling Algorithm (KSA) finite state machine:
- Reads data from S array
- Calculates new index based on key
- Performs S array element swapping
- Sets completion flag after key scheduling

### 3. DL_fsm_task2_b
Pseudo-Random Generation Algorithm (PRGA) finite state machine:
- Generates keystream
- Reads data from encrypted message ROM
- Performs XOR encryption/decryption operation
- Writes result to decrypted message RAM

### 4. DL_fsm_task3
Decryption and display finite state machine:
- Reads data from decrypted message RAM
- Checks decryption result
- Displays decrypted message on seven-segment displays

### 5. DL_task1_task2_task3_Integration
Integration module connecting all tasks:
- Manages signal passing between tasks
- Coordinates execution order of each FSM
- Handles memory interfaces

### 6. DL_bonus_Integration (Bonus Version)
Integration module supporting parallel key cracking:
- Instantiates multiple cores (default 4)
- Each core responsible for searching different key ranges
- Parallel processing to improve cracking speed
- Outputs success/fail signals and found key

## Hardware Requirements

- **Development Board**: DE1-SoC (Altera/Intel Cyclone V)
- **Tools**: Quartus Prime
- **Simulation Tools**: ModelSim/QuestaSim

## Usage

### Basic Version

1. Open the project file `rc4.qsf` using Quartus Prime (in basic/lab4_template_de1soc/ directory)
2. Compile the project
3. Download to DE1-SoC development board
4. Use buttons and switches to input key
5. Observe seven-segment displays showing decrypted message

### Bonus Version

1. Open the project file `rc4.qsf` using Quartus Prime (in bonus/lab4_template_de1soc/ directory)
2. Compile the project
3. Download to DE1-SoC development board
4. System will automatically try different keys
5. Observe LEDs and seven-segment displays:
   - LEDs indicate success/fail status
   - Seven-segment displays show found key

## Technical Features

### Basic Version
- **State Machine Design**: Uses finite state machines to manage complex algorithm flows
- **Memory Management**: Implements S array, encrypted message ROM, and decrypted message RAM
- **Modular Design**: Each task independently implemented for easy testing and debugging
- **Timing Control**: Properly handles memory read/write timing

### Bonus Version
- **Parallel Processing**: Uses 4 parallel cores to accelerate key search
- **Key Space Search**: Automatically traverses key space
- **Resource Optimization**: Reasonable allocation of FPGA resources
- **Performance Improvement**: Approximately 4x faster cracking speed compared to single-core version

## Project Files Description

### Basic Version Files
- `DL_fsm_task1.sv`: Task 1 state machine implementation
- `DL_fsm_task2_a.sv`: Task 2a state machine implementation (KSA)
- `DL_fsm_task2_b.sv`: Task 2b state machine implementation (PRGA)
- `DL_fsm_task3.sv`: Task 3 state machine implementation
- `DL_task1_task2_task3_Integration.sv`: Top-level module integrating all tasks
- `ksa.sv`: Top-level module connecting FPGA interfaces

### Bonus Version Files
- `DL_bonus_Integration.sv`: Integration module supporting parallel processing
- `ksa_bonus.sv`: Bonus version top-level module
- `ksa_bonus.sv`: Contains instantiation of 4 parallel cores

### Template Files
- Original project template containing basic framework and interface definitions

## Testing and Simulation

The project includes complete testbenches:
- `tb_DL_fsm_task1.sv`: Task 1 testbench
- `tb_DL_fsm_task2_a.sv`: Task 2a testbench
- `tb_DL_fsm_task2_b.sv`: Task 2b testbench
- `tb_DL_fsm_task3.sv`: Task 3 testbench
- `tb_task1_task2_task3_Integration.sv`: Integration testbench

## Authors

- **Dennis Wang**
- **Lucas Lyu**

## License

This project is a course assignment project completed by a two-person team.
