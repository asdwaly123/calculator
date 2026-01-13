# MSS主控程序函数注释说明

## 项目概述
此文档描述了TI 6843毫米波雷达3D人员跟踪项目中MSS（主控子系统）主程序`mss_main.c`的函数注释更新。

## MSS和DSS通信架构

### 双核处理器架构
- **MSS（Master SubSystem）**：ARM R4F处理器，运行此项目的主控程序
  - 负责RF前端控制、ADC缓冲管理
  - 负责配置和管理R4F侧的范围处理（HWA加速）
  - 处理跟踪DPU和UART输出
  - 接收用户CLI命令

- **DSS（Distributed SubSystem）**：TMS320C674x DSP处理器
  - 执行Capon波束形成进行DOA估计（方向和仰角）
  - 执行高级信号处理和目标检测
  - 生成最终的点云和目标列表

### 通信机制
三个关键通信层：
1. **MMWave控制层**：MSS与RF前端通信
2. **DPM（数据处理管理）框架**：MSS-DSS之间的分布式处理通道
3. **IPC（进程间通信）**：通过邮箱和共享内存实现

## 关键函数说明

### 数据路径处理函数

#### `Pcount3DDemo_dataPathOpen()`
- **作用**：打开ADC缓冲驱动，准备接收RF前端的IQ采样数据
- **MSS-DSS通信**：
  - MSS侧打开ADCBUF驱动
  - DSS侧在后续处理中获取此缓冲区的内存地址（SOC_XWR68XX_MSS_ADCBUF_BASE_ADDRESS）

#### `Pcount3DDemo_dataPathConfig()`
- **作用**：根据RF参数配置整个数据处理管道
- **MSS-DSS通信**：
  - 解析RF参数并生成处理配置
  - 通过DPM_ioctl()发送多个IOCTL命令到DSS：
    - `DPC_OBJDET_IOCTL__STATIC_PRE_START_COMMON_CFG`：公共配置
    - `DPC_OBJDETRANGEHWA_IOCTL__STATIC_PRE_START_CFG`：R4F范围处理配置
    - `DPC_OBJDET_IOCTL__STATIC_PRE_START_CFG`：DSS处理配置
  - 配置共享内存（雷达立方体、L3 RAM）供DSS使用

#### `Pcount3DDemo_dataPathStart()`
- **作用**：启动DPM处理管道，使DSS侧开始处理
- **MSS-DSS通信**：
  - 调用DPM_start()启动分布式处理
  - 分配内存缓冲接收点云结果
  - 通过DPMstartSemHandle等待DSS侧启动完成

#### `Pcount3DDemo_dataPathStop()`
- **作用**：停止数据路径处理并释放内存
- **MSS-DSS通信**：调用DPM_stop()停止DSS侧DPM管道

### DPM和DPC交互函数

#### `Pcount3DDemo_DPM_ioctl_blocking()`
- **作用**：向DPM发送阻塞式IOCTL命令，等待DSS处理完成
- **MSS-DSS通信**：
  - 通过DPM框架向DSS发送配置命令
  - 使用信号量等待确认
  - 支持的关键命令：
    - `DPC_OBJDETRANGEHWA_IOCTL__STATIC_PRE_START_COMMON_CFG`
    - `DPC_OBJDET_IOCTL__STATIC_PRE_START_COMMON_CFG`
    - `DPC_OBJDETRANGEHWA_IOCTL__STATIC_PRE_START_CFG`
    - `DPC_OBJDET_IOCTL__STATIC_PRE_START_CFG`
    - `DPC_OBJDET_IOCTL__DYNAMIC_EXECUTE_RESULT_EXPORTED`

#### `Pcount3DDemo_DPC_ObjectDetection_reportFxn()`
- **作用**：处理来自DSS DPC的状态报告
- **MSS-DSS通信**：
  - 接收DPM框架转发的DSS侧报告
  - 关键报告类型：
    - `DPM_Report_IOCTL`：IOCTL完成，提取R4F内存使用信息
    - `DPM_Report_NOTIFY_DPC_RESULT`：处理结果就绪
    - `DPM_Report_DPC_STARTED/DPC_STOPPED`：处理链启动/停止
  - 使用信号量与主任务同步

#### `Pcount3DDemo_handleObjectDetResult()`
- **作用**：处理来自DSS的一帧完整检测结果
- **MSS-DSS通信**：
  - 接收DPM_Buffer中的DPC_ObjectDetection_ExecuteResult
  - 翻译DSS地址到MSS地址空间（跨核通信）
  - 提取点云、SNR、处理统计信息
  - 发送`DPC_OBJDET_IOCTL__DYNAMIC_EXECUTE_RESULT_EXPORTED`确认结果已处理
  - 触发跟踪处理和UART发送

### UART和跟踪任务

#### `MmwDemo_uartTxTask()`
- **作用**：UART数据发送任务，将DSS处理结果发送到主机
- **MSS-DSS通信**：
  - 从handleObjectDetResult()接收的点云数据
  - 格式转换为压缩点云格式
  - 从跟踪DPU获取目标列表和高度信息

#### `MmwDemo_trackerDPUTask()`
- **作用**：在MSS R4F上运行跟踪DPU
- **MSS-DSS通信**：
  - 接收DSS返回的点云数据（gMmwMssMCB.pointCloudFromDSP）
  - 进行多目标跟踪处理
  - 输出不发回DSS，仅在UART发送

### mmWave控制函数

#### `Pcount3DDemo_mmWaveCtrlTask()`
- **作用**：mmWave控制执行任务
- **通信**：与RF前端通信，不直接与DSS通信

#### `Pcount3DDemo_mmWaveCtrlStop()`
- **作用**：停止RF前端chirp生成
- **效果**：最终导致DPM停止事件触发，DSS侧停止

#### `Pcount3DDemo_eventCallbackFxn()`
- **作用**：处理RF前端异步事件
- **关键事件**：
  - `RL_RF_AE_FRAME_END_SB`：触发dataPathStop()

### 配置和启动函数

#### `Pcount3DDemo_openSensor()`
- **作用**：一次性传感器初始化
- **操作**：打开mmWave、初始化数据路径驱动

#### `Pcount3DDemo_bpmConfig()`
- **作用**：配置二相位调制（MIMO方案）
- **通信**：通过MMWave API到RF前端，配置信息传递给DSS

#### `Pcount3DDemo_configSensor()`
- **作用**：配置传感器和处理链
- **调用链**：BPM配置 → MMWave配置 → 数据路径配置 → 跟踪配置

#### `Pcount3DDemo_startSensor()`
- **作用**：启动数据采集和处理
- **调用链**：dataPathStart() → MMWave_start()

#### `Pcount3DDemo_stopSensor()`
- **作用**：停止传感器
- **调用链**：mmWaveCtrlStop() → 等待DPM停止完成

### 初始化任务

#### `Pcount3DDemo_initTask()`
- **作用**：系统初始化任务，是关键的MSS-DSS初始化点
- **重要操作**：
  1. 初始化UART、GPIO、EDMA、HWA驱动
  2. 初始化mmWave控制并同步
  3. 初始化DPM框架
  4. **DPM_synch()**：等待DSS侧DPM准备就绪（关键MSS-DSS同步点）
  5. 创建其他BIOS任务

#### `Pcount3DDemo_platformInit()`
- **作用**：平台硬件初始化（UART、GPIO、时钟等）

## MSS-DSS通信流程

### 初始化阶段
```
MSS main()
  ↓
MSS Pcount3DDemo_initTask()
  ├→ MMWave_init() (初始化mmWave控制)
  ├→ MMWave_sync() (与RF同步)
  ├→ DPM_init() (初始化DPM)
  └→ DPM_synch() (等待DSS DPM就绪) ★ 关键MSS-DSS同步点
```

### 配置阶段
```
Pcount3DDemo_configSensor()
  ├→ Pcount3DDemo_bpmConfig() (BPM配置)
  ├→ MMWave_config() (RF配置)
  └→ Pcount3DDemo_dataPathConfig() (数据路径配置)
       ├→ DPM_ioctl(...COMMON_CFG) → DSS
       ├→ DPM_ioctl(...PRE_START_CFG) → R4F/DSS (per subframe)
       └→ 等待Pcount3DDemo_DPC_ObjectDetection_reportFxn()的信号

```

### 运行阶段
```
Pcount3DDemo_startSensor()
  ├→ Pcount3DDemo_dataPathStart() (启动DPM)
  └→ MMWave_start() (启动RF)
  
运行循环：
RF产生chirp
  ↓
ADC采样
  ↓
R4F HWA处理（范围FFT、CFAR）
  ↓
DPM框架转发结果到DSS
  ↓
DSS处理（Capon、DOA、检测）★ DSS处理
  ↓
DPM回调Pcount3DDemo_DPC_ObjectDetection_reportFxn()
  ↓
MSS处理结果（Pcount3DDemo_handleObjectDetResult())
  ├→ 跟踪处理
  └→ UART输出
```

## 关键数据结构和地址转换

### 共享内存
- **ADC缓冲**：SOC_XWR68XX_MSS_ADCBUF_BASE_ADDRESS
- **雷达立方体**：通过DPC_ObjectDetectionRangeHWA_PreStartCfg传递
- **L3 RAM**：通过DPC_ObjectDetection_PreStartCfg的shareMemCfg传递

### 地址转换
- `SOC_translateAddress(addr, SOC_TranslateAddr_Dir_FROM_OTHER_CPU)`：DSS → MSS
- `SOC_translateAddress(addr, SOC_TranslateAddr_Dir_TO_OTHER_CPU)`：MSS → DSS

## 重要的信号量

- `DPMstartSemHandle`：DPM启动完成
- `DPMstopSemHandle`：DPM停止完成
- `DPMioctlSemHandle`：IOCTL处理完成
- `uartTxSemHandle`：UART发送触发
- `trackerDPUSemHandle`：跟踪处理触发（如启用）

## 总结

这个项目中MSS和DSS的通信主要通过：
1. **DPM框架**处理分布式数据处理
2. **共享内存**传输大数据（点云、处理结果）
3. **IPC/邮箱**进行控制命令和状态报告
4. **信号量**实现任务同步

MSS主要负责数据流协调和外设管理，而DSS负责计算密集的信号处理工作。

