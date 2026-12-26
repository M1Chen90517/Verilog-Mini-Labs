# Verilog Mini Labs · 六个基础实验

从两个开关开始，最后把计数值接到数码管。课程练习整理为 Verilog-2005，模块均在 labs.v，可分别指定顶层。原始工程不随仓库分发。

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
