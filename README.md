# Verilog Mini Labs · 基础实验与时序练习

从两个开关开始，最后把计数值接到数码管。课程练习整理为 Verilog-2005，下表六项在 labs.v，补充实验按文件独立运行，可分别指定顶层。原始工程不随仓库分发。

| 来源 | 模块 | 观察要点 |
|---|---|---|
| test1009 | nand2 | a、b 同为 1 时 y 为 0 |
| test1022 | xor2 | 输入不同则 y 为 1 |
| test1023 | half_adder | 复用 xor2，两个 1 相加时 carry 置位，sum 清零 |
| test1210 | shift12 | 低有效异步复位点亮 bit 0，外部 cnt 为 49,999,999 时每个上升沿左旋一位 |
| test1214 | count11 | 同样的复位方式，复位到 0，每个上升沿加一，10 后回 0 |
| test1214 | seven_seg | 低有效，位序 dp g f e d c b a，10–15 熄灭 |

## 看懂空白拍

将 count11.digit 连到 seven_seg.digit。译码不额外占用时钟。

| 上升沿序号 | 复位后 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|
| digit | 0 | 8 | 9 | 10 | 0 |
| seg (hex) | C0 | 80 | 90 | FF | C0 |

按原实验保留 0–10。若使用 1 Hz 时钟，完整周期是 11 秒。流水灯的 cnt 由外部提供，若持续等于目标值，灯会连续移动。

## 自检与维护

Windows 下将 ModelSim 加入 PATH，在 tb_script 运行 sim.bat。查看 vlog.log、vsim.log，成功时返回 0 并输出 Simulation Finished!。可在同目录用 ModelSim 打开 wave.vcd，观察 digit、seg、led。

按确认的范围，只跑四种二输入组合、复位、单轮 12 次旋转和单轮 11 次计数，随计数对比段码。测试直接给出移位条件，未仿真分频等待过程。未绑定板卡、综合或实测。
旧版 ModelSim 10.5b 在中文路径下可能无法打开仿真库。请将整个仓库复制到纯英文路径再运行。

## 补充练习 · 四位逻辑左移

双击 [shift.html](shift.html)，可以单独离线使用。对应 test1030 的四位左移题材。输入和输出都限定为四位，默认左移两位，观察各输出位的来源，以及移出高位和低位补零的区别。

运行 `node test-shift.cjs` 验证全部 16 种输入与 0 到 4 位移位量的组合，同时检查切换最高位和复位。此页为独立 JavaScript 教学模型，未增加 RTL 或改变原六项实验。

## 下降沿检测 · 相邻两拍对比

每个时钟上升沿采样 din。上一拍为 1、本拍为 0 时，dout 拉高一个周期。没有复位，首次采到 0 时上一拍未知，仿真显示 X。输入应与时钟同步。

|采样次序|1|2|3|4|5|6|
|---|---|---|---|---|---|---|
|din|0|1|1|0|0|1|
|dout|X|0|0|1|0|0|

测试台先检查初态，再依次送入 0 到 255 的八位数据，高位在前，跨字节连续采样。共核对 2048 拍，检测到 511 个脉冲。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv fall.v tb_fall.sv
vsim -c -onfinish stop work.tb_fall -do "run -all; quit -f"
```

## 分频闪灯 · 区分翻转间隔和周期

原练习把条件写成 count ≤ 49,999,999。从零开始条件一直成立，计数器反复清零，LED 每拍翻转。修正版只在计数达到 HALF_TICKS − 1 时翻转，低电平异步复位时清零。

50 MHz 时钟下，默认每 50,000,000 拍翻转一次，即亮一秒、灭一秒，完整周期两秒。若要每秒一个完整周期，将 HALF_TICKS 设为 25,000,000。参数须为正整数。

|复位释放后的拍数|0|1|2|3|4|5|6|
|---|---|---|---|---|---|---|---|
|HALF_TICKS = 3 时的计数|0|1|2|0|1|2|0|
|led|0|0|0|1|1|1|0|

仿真分两轮共检查 58 拍，同时验证 1、3、8 三种短间隔和默认值。默认实例预置到 49,999,998 检查翻转边界，未跑完整的五千万拍。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv blink.v tb_blink.sv
vsim -c -onfinish stop work.tb_blink -do "run -all; quit -f"
```

## 一个开关控制 12 路 LED

打开 [fanout.v](fanout.v) 看复制运算符 `{12{sw}}`。同一个输入信号复制到 12 个输出位，不需要时钟。开关为 0 时输出 12'h000，为 1 时输出 12'hFFF。实际亮灭取决于开发板 LED 的有效电平。

测试依次输入 0、1、0、1、0，每次检查全部 12 位。只对比稳定的二值输入，未模拟开关抖动。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv fanout.v tb_fanout.sv
vsim -c -onfinish stop work.tb_fanout -do "run -all; quit -f"
```

## 12 路循环流水灯 · 两种步进速度

[chase.v](chase.v) 的 chase_pair 让两组灯共用 50 MHz 时钟。单组使用 chase，STEP 为每步等待的正整数拍数。低电平异步复位后 bit 0 为 1，每次只移动一个位置，bit 11 的下一站是 bit 0。

|对照|计数终值|每步|走完 12 步|
|---|---:|---:|---:|
|test1208 的触发条件|24,999,999|0.5 秒|6 秒|
|test1210 的触发条件|49,999,999|1 秒|12 秒|

原 test1208 依赖外部计数。这里给两路分别补齐从零数到终值再清零的计数器。每次到达终值直接移位，若先翻转方波再只取上升沿，步进时间会加倍。

|复位释放后（秒）|0|0.5|1|5.5|6|12|
|---|---|---|---|---|---|---|
|快路高电平位|0|1|2|11|0|0|
|慢路高电平位|0|0|1|5|6|0|

仿真将每步缩为 3 拍和 6 拍，逐拍检查 77 拍，覆盖两圈和一圈、保持及异步复位。另对实际参数预置临近终值的计数，验证两路触发边界。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv chase.v tb_chase.sv
vsim -c -onfinish stop work.tb_chase -do "run -all; quit -f"
```

## 数码管 · 固定 6 与循环计数

test1211 的顶层缺失计数器实例名，段码固定为 82。这里复用 blink.v 和 labs.v 重新搭建教学顶层。FIXED=1 时固定输出低有效段码 82（数字 6），FIXED=0 时在 wave 上升沿更新，依次显示 0 到 9、第 10 态空白、回到 0。位选沿用 FF，上板前需确认位选极性。此例用分频方波作派生时钟，实际工程需约束该时钟或改用同步使能。

|50 MHz 输入下的 HALF|方波频率|首次上升沿|相邻上升沿|
|---|---|---|---|
|25,000（对照 test1217）|1 kHz|0.5 ms|1 ms|
|25,000,000（默认）|1 Hz|0.5 s|1 s|

每 HALF 拍翻转一次。测试在固定模式跑 50,001 拍核对 1 kHz 方波，计数模式用 HALF=3 加速核对段码、空白拍和回绕。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv labs.v blink.v display_demo.v tb_display_demo.sv
vsim -c -onfinish stop work.tb_display_demo -do "run -all; quit -f"
```

## test1218 · 六位数码管动态扫描

[scan6.v](scan6.v) 将六个四位数字打包为 digits，最低四位对应最右侧。复位选中第 0 位。advance 为 1 时每个上升沿换一位，为 0 时保持位选，段码随当前输入组合变化。位选高有效，段码低有效，沿用 labs.v 中的 seven_seg。原练习未指定非法码的新输出，整理版将 A–F 显式熄灭。

|输入 24'h235739 的扫描顺序|秒个|秒十|分个|分十|时个|时十|
|---|---|---|---|---|---|---|
|sel（十六进制）|01|02|04|08|10|20|
|数字|9|3|7|5|3|2|
|seg（十六进制）|90|B0|F8|92|B0|A4|

测试台在六个位置分别遍历 0–F，检查 96 组位选与段码，并验证 96 次换位。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv labs.v scan6.v tb_scan6.sv
vsim -c -onfinish stop work.tb_scan6 -do "run -all; quit -f"
```

## test1219 · 固定显示 23:57:39

[fixed6.v](fixed6.v) 复现两份练习共用的扫描时序。显示内容固定为六个数字 235739，冒号仅用于阅读。50 MHz 主时钟下使用单拍使能，保留原分频方波首次上升沿的相位。

|复位释放后拍数|0|25,000|75,000|125,000|175,000|225,000|275,000|
|---|---|---|---|---|---|---|---|
|选中位|0|1|2|3|4|5|0|
|数字|9|3|7|5|3|2|9|

首次换位在 0.5 ms，之后每 1 ms 换一位。每位每 6 ms 刷新一次，约 166.7 Hz。测试台逐拍计算期望位置并核对段码，共 600,000 拍、12 次换位。波形只记录复位、位选和段码。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv labs.v scan6.v fixed6.v tb_fixed6.sv
vsim -c -onfinish stop work.tb_fixed6 -do "run -all; quit -f"
```

## test1221 · 二进制转三位 BCD 与扫描显示

原练习高三位固定为 123，低三位来自十进制 185。[bcd3.v](bcd3.v) 将输入扩展为 10 位 value。逐位从最高位读入，每次先对大于等于 5 的十进制位加 3，再左移并送入下一位。readout 顶层沿用 scan6 的换位使能，输入建议在一帧内保持稳定。

|value|digits（十六进制）|显示|overflow|
|---|---|---|---|
|7|007|123007|0|
|185|185|123185|0|
|999|999|123999|0|
|1000–1023|FFF|123 后三位熄灭|1|

溢出处理是新增约定。自检用除法和取余独立核对 1024 个输入，再对 185、1000 各扫描一帧。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv labs.v scan6.v bcd3.v tb_bcd3.sv
vsim -c -onfinish stop work.tb_bcd3 -do "run -all; quit -f"
```

## test1224 · 24 小时计时核心

[time24.v](time24.v) 保留练习复位值 11:26:37。tick 为高的每个上升沿推进一秒，其他拍保持。进位在同一拍完成，跨小时不会短暂出现旧小时配新分钟。低电平复位立即生效。

|推进前|推进一秒后|
|---|---|
|11:26:59|11:27:00|
|11:59:59|12:00:00|
|23:59:59|00:00:00|

测试台独立用午夜以来的总秒数取模，核对一整天再多一秒，每次推进前另查一拍保持。用脉冲加速仿真。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv  time24.v tb_time24.sv
vsim -c -onfinish stop work.tb_time24 -do "run -all; quit -f"
```

## test1225 · 六位电子钟顶层

[clock6.v](clock6.v) 把计时、十进制拆位和六位扫描接在一个时钟域。50 MHz 下首次进秒在 0.5 秒，之后每秒一次。首次换位在 0.5 毫秒，之后每毫秒一次。复位显示 112637，从秒个位开始扫描，scan 高有效，scan_n 两位恒为零，seg 低有效。段码跟随当前时间，跨秒的一帧可能包含前后两个时刻的数字。

仿真把秒和换位半周期缩为 7 拍和 1 拍，逐拍验证 30,000 拍，跨过 11:59:59 到 12:00:00。默认参数用预置计数检查首次触发边界，未做板级验证。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv labs.v scan6.v time24.v clock6.v tb_clock6.sv
vsim -c -onfinish stop work.tb_clock6 -do "run -all; quit -f"
```

## test1120 · 秒序号和经过时间

[limit60.v](limit60.v) 保留原练习的 1 到 60 编号，另给出从零开始累计的 elapsed_min、elapsed_sec。实际计时需要每秒一个输入上升沿。

|累计脉冲|练习分、秒输出|经过时间|
|---:|---|---|
|0|00:01|00:00|
|59|00:60|00:59|
|60|01:01|01:00|
|3599|59:60|59:59|
|3600|60:01|60:00|
|3601 及以后|60:00|60:00|

第 3600 拍刚完成进位，下一拍才命中分钟等于 60 的分支。测试逐拍检查到 3610，覆盖停止后的保持。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv  limit60.v tb_limit60.sv
vsim -c -onfinish stop work.tb_limit60 -do "run -all; quit -f"
```

## test1116 · D 触发器的异步清零和同步置位

[dff_controls.v](dff_controls.v) 的两个控制端都是低有效。先看 rst_n，再看时钟，最后判断 set_n。

|rst_n|时钟事件|set_n|Q 的变化|
|---|---|---|---|
|0|任意|任意|立即清零|
|1|无上升沿|任意|保持|
|1|上升沿|0|置 1|
|1|上升沿|1|采样 D|

打开 dff_controls.vcd，先看 10–12 ns 的置位脉冲。它在 15 ns 上升沿之前结束，Q 一直为 0。再看 27–29 ns 的清零脉冲。Q 在 27 ns 从 1 变为 0，29 ns 解除复位时仍为 0，到 35 ns 才重新采到 D=1。这里讨论理想 RTL，实际器件还需满足复位脉宽与释放时序要求。

测试台覆盖两种旧状态和八种输入组合，并检查两个脉冲，共 55 次断言。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv  dff_controls.v tb_dff_controls.sv
vsim -c -onfinish stop work.tb_dff_controls -do "run -all; quit -f"
```

### 离线查看触发器波形

下载并双击 [dff.html](dff.html)。页面内置本次 ModelSim 仿真事件，无需安装软件。拖动时间线查看 0–356 ns，竖线处显示当前电平。先点 10 ns 看置位脉冲，再点 27 ns 和 35 ns 对比清零与重新采样。

运行 `node test-dff.cjs` 检查 357 个时间点和导航逻辑。运行上面的仿真后，还可执行 `node test-dff.cjs dff_controls.vcd`，比对 1 ps 时间精度的 ModelSim 信号记录。

## test1008 · 二选一数据选择器与四选一扩展

[mux_lab.v](mux_lab.v) 按原理图连接一个非门、两个与门和一个或门。选择端 S 决定哪一路可以通过。逻辑式为 `F = (P0 & ~S) | (P1 & S)`。

|P1 P0|S=0 时 F|S=1 时 F|
|---|---|---|
|00|0|0|
|01|1|0|
|10|0|1|
|11|1|1|

在 mux_lab.vcd 中观察 20–40 ns。P1 P0 保持 01，30 ns 时 S 从 0 变成 1，输出随之从 1 变成 0。展开 base 可看两个与门的输出 path0 和 path1。

扩展练习 mux4_tree 用三个二选一模块搭成两级。第一级用 sel[0] 分别在 P0、P1 和 P2、P3 中选择，第二级用 sel[1] 选择低组或高组。比如 sel=10 时，先得到 P0 和 P2，再选 P2。

测试台用向量下标独立计算期望值，覆盖二选一的 8 种和四选一的 64 种二值输入。每组保持 10 ns，检查稳定值，不模拟器件传播延迟。

在仓库目录用 ModelSim 运行（已有 work 库可跳过第一行）。

```sh
vlib work
vlog -sv  mux_lab.v tb_mux_lab.sv
vsim -c -onfinish stop work.tb_mux_lab -do "run -all; quit -f"
```

