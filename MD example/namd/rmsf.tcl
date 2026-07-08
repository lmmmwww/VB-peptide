# 选择蛋白质主链上的Cα原子
set sel [atomselect top "protein and name CA"]

# 获取参考结构，这里使用第一帧的Cα原子作为参考
set ref [atomselect top "protein and name CA"]

# 获取轨迹的总帧数
set nf [molinfo top get numframes]

# 计算Cα原子的RMSF
set rmsf [measure rmsf $sel]

# 获取每个Cα原子的残基号
set residues [$sel get resid]

# 打开输出CSV文件
set outfile [open "rmsfCA.csv" w]

# 写入CSV文件头
puts $outfile "Residue, RMSF"

# 将残基号和RMSF值输出到CSV文件
for {set i 0} {$i < [llength $rmsf]} {incr i} {
    set res_id [lindex $residues $i]
    set rmsf_val [lindex $rmsf $i]
    # 输出残基号和RMSF值，以逗号分隔
    puts $outfile "$res_id, $rmsf_val"
}

# 关闭文件
close $outfile

puts "RMSF calculation completed! CSV file created."
