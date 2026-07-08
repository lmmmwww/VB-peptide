mol new step3_input.psf
mol addfile wrap.dcd waitfor all
# 选择蛋白质原子组
set sel [atomselect top "protein"]

# 创建CSV文件并写入表头
set output_file [open "rg_results.csv" w]
puts $output_file "Frame,Rg(nm)"

# 获取总帧数
set num_frames [molinfo top get numframes]

# 批量计算所有帧的Rg并写入CSV
for {set i 0} {$i < $num_frames} {incr i} {
    # 设置当前帧并更新坐标
    $sel frame $i
    $sel update

    # 计算Rg（默认单位：Å）
    set rg [measure rgyr $sel]
    
    # 转换为nm（如果模拟单位是Å）
    set rg_nm [expr {$rg / 10.0}]
    
    # 写入CSV文件
    puts $output_file "$i,$rg_nm"
    
    # 终端显示进度（每100帧打印一次）
    if {$i % 100 == 0} {
        puts "Processed frame $i/$num_frames: Rg = $rg_nm nm"
    }
}

# 关闭文件和清理资源
close $output_file
$sel delete
puts "Rg analysis completed. Results saved to: rg_results.csv"
