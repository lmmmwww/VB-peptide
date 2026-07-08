# 1. 载入 PSF 和 DCD 轨迹
mol new complex.psf complex psf
mol addfile complex.dcd type dcd waitfor all

# 2. 选择计算对象（蛋白）
set protein [atomselect top "protein"]

# 3. 打开文件存储结果
set output [open sasa.dat w]

# 4. 获取总帧数
set nframes [molinfo top get numframes]

# 5. 遍历所有帧并计算 SASA
for {set i 0} {$i < $nframes} {incr i} {
    $protein frame $i
    set sasa [measure sasa 1.4 $protein]  ;# 计算 SASA（探针半径 1.4 Å）
    puts $output "$i $sasa"  ;# 保存到文件
}

# 6. 关闭文件
close $output

