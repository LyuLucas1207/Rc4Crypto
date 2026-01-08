# RC4 加密系统

## 项目简介

这是一个基于 FPGA 的 RC4 加密/解密系统项目，使用 Verilog/SystemVerilog 实现。该项目可以在 DE1-SoC 开发板上实现 RC4 流密码算法的完整流程，包括密钥调度、加密和解密功能。项目包含基础版本和 Bonus 版本（支持并行密钥破解）。

## 团队信息

**两人团队项目**:
- **Dennis Wang**
- **Lucas Lyu**

本项目由两人团队协作完成。

## 主要功能

### 基础版本
- **Task 1 - S 数组初始化**: 初始化 RC4 的 S 数组（0-255）
- **Task 2a - 密钥调度算法 (KSA)**: 使用密钥对 S 数组进行置换
- **Task 2b - 伪随机生成算法 (PRGA)**: 生成密钥流并加密消息
- **Task 3 - 解密和显示**: 解密加密消息并在七段数码管上显示

### Bonus 版本
- **并行密钥破解**: 使用 4 个并行核心同时搜索密钥空间
- **暴力破解**: 自动尝试不同的密钥组合
- **成功/失败信号**: 指示是否找到正确的密钥
- **密钥显示**: 在七段数码管上显示找到的密钥

## 项目结构

```
rc4_crypto/
├── basic/                           # 基础版本
│   ├── lab4_template_de1soc/       # 项目文件
│   │   ├── DL_fsm_task1.sv         # Task 1: S 数组初始化
│   │   ├── DL_fsm_task2_a.sv       # Task 2a: 密钥调度算法
│   │   ├── DL_fsm_task2_b.sv       # Task 2b: 伪随机生成算法
│   │   ├── DL_fsm_task3.sv         # Task 3: 解密和显示
│   │   ├── DL_task1_task2_task3_Integration.sv  # 集成模块
│   │   ├── ksa.sv                  # 顶层模块
│   │   ├── Encrypted_message_ROM.v  # 加密消息 ROM
│   │   └── Decrypted_message_RAM.v # 解密消息 RAM
│   └── simulation/                 # 仿真文件
│       ├── tb_DL_fsm_task1.sv
│       ├── tb_DL_fsm_task2_a.sv
│       ├── tb_DL_fsm_task2_b.sv
│       ├── tb_DL_fsm_task3.sv
│       └── tb_task1_task2_task3_Integration.sv
├── bonus/                          # Bonus 版本
│   ├── lab4_template_de1soc/      # 项目文件
│   │   ├── DL_bonus_Integration.sv # Bonus 集成模块（支持并行）
│   │   ├── ksa_bonus.sv            # Bonus 顶层模块
│   │   └── ...                     # 其他模块
│   └── simulation/                 # 仿真文件
└── template/                       # 原始模板
    └── lab4_template_de1soc/      # 模板文件
```

## RC4 算法说明

### 算法流程

1. **初始化阶段 (Task 1)**:
   - 将 S 数组初始化为 [0, 1, 2, ..., 255]

2. **密钥调度阶段 (Task 2a)**:
   - 使用密钥对 S 数组进行置换
   - 算法：`j = (j + S[i] + K[i mod keylength]) mod 256`
   - 然后交换 S[i] 和 S[j]

3. **伪随机生成阶段 (Task 2b)**:
   - 生成密钥流
   - 使用密钥流对加密消息进行 XOR 操作

4. **解密阶段 (Task 3)**:
   - 读取解密后的消息
   - 在七段数码管上显示结果

## 主要模块

### 1. DL_fsm_task1
S 数组初始化有限状态机：
- 初始化 S 数组为 [0, 1, 2, ..., 255]
- 管理内存写入操作
- 完成初始化后设置完成标志

### 2. DL_fsm_task2_a
密钥调度算法 (KSA) 有限状态机：
- 读取 S 数组中的数据
- 根据密钥计算新的索引
- 执行 S 数组元素的交换
- 完成密钥调度后设置完成标志

### 3. DL_fsm_task2_b
伪随机生成算法 (PRGA) 有限状态机：
- 生成密钥流
- 从加密消息 ROM 读取数据
- 执行 XOR 加密/解密操作
- 将结果写入解密消息 RAM

### 4. DL_fsm_task3
解密和显示有限状态机：
- 从解密消息 RAM 读取数据
- 检查解密结果
- 在七段数码管上显示解密后的消息

### 5. DL_task1_task2_task3_Integration
集成模块，连接所有任务：
- 管理任务之间的信号传递
- 协调各个 FSM 的执行顺序
- 处理内存接口

### 6. DL_bonus_Integration (Bonus 版本)
支持并行密钥破解的集成模块：
- 实例化多个核心（默认 4 个）
- 每个核心负责搜索不同的密钥范围
- 并行处理以提高破解速度
- 输出成功/失败信号和找到的密钥

## 硬件要求

- **开发板**: DE1-SoC (Altera/Intel Cyclone V)
- **工具**: Quartus Prime
- **仿真工具**: ModelSim/QuestaSim

## 使用方法

### 基础版本

1. 使用 Quartus Prime 打开项目文件 `rc4.qsf`（在 basic/lab4_template_de1soc/ 目录下）
2. 编译项目
3. 下载到 DE1-SoC 开发板
4. 使用按键和开关输入密钥
5. 观察七段数码管显示解密后的消息

### Bonus 版本

1. 使用 Quartus Prime 打开项目文件 `rc4.qsf`（在 bonus/lab4_template_de1soc/ 目录下）
2. 编译项目
3. 下载到 DE1-SoC 开发板
4. 系统会自动尝试不同的密钥
5. 观察 LED 和七段数码管：
   - LED 指示成功/失败状态
   - 七段数码管显示找到的密钥

## 技术特点

### 基础版本
- **状态机设计**: 使用有限状态机管理复杂的算法流程
- **内存管理**: 实现 S 数组、加密消息 ROM 和解密消息 RAM
- **模块化设计**: 每个任务独立实现，便于测试和调试
- **时序控制**: 正确处理内存读写时序

### Bonus 版本
- **并行处理**: 使用 4 个并行核心加速密钥搜索
- **密钥空间搜索**: 自动遍历密钥空间
- **资源优化**: 合理分配 FPGA 资源
- **性能提升**: 相比单核心版本，破解速度提升约 4 倍

## 项目文件说明

### 基础版本文件
- `DL_fsm_task1.sv`: Task 1 状态机实现
- `DL_fsm_task2_a.sv`: Task 2a 状态机实现（KSA）
- `DL_fsm_task2_b.sv`: Task 2b 状态机实现（PRGA）
- `DL_fsm_task3.sv`: Task 3 状态机实现
- `DL_task1_task2_task3_Integration.sv`: 集成所有任务的顶层模块
- `ksa.sv`: 顶层模块，连接 FPGA 接口

### Bonus 版本文件
- `DL_bonus_Integration.sv`: 支持并行处理的集成模块
- `ksa_bonus.sv`: Bonus 版本的顶层模块
- `ksa_bonus.sv`: 包含 4 个并行核心的实例化

### 模板文件
- 原始项目模板，包含基础框架和接口定义

## 测试和仿真

项目包含完整的测试平台：
- `tb_DL_fsm_task1.sv`: Task 1 测试平台
- `tb_DL_fsm_task2_a.sv`: Task 2a 测试平台
- `tb_DL_fsm_task2_b.sv`: Task 2b 测试平台
- `tb_DL_fsm_task3.sv`: Task 3 测试平台
- `tb_task1_task2_task3_Integration.sv`: 集成测试平台

## 作者

- **Dennis Wang**
- **Lucas Lyu**

## 许可证

本项目为课程作业项目，由两人团队协作完成。
