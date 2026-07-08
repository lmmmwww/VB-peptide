# 加载数据
mol new structure.psf
mol addfile trajectory.dcd

# 打开输出文件
set outfile [open hbond_total.csv w]
# 写入CSV文件头
puts $outfile "Frame,Ligand_to_Receptor,Receptor_to_Ligand,Total_HBonds"

# 获取总帧数
set nframes [molinfo top get numframes]

# 遍历每一帧
for {set i 0} {$i < $nframes} {incr i} {
    # 切换到当前帧
    animate goto $i

    # 配体作为供体，受体作为受体
    set ligand_donor [atomselect top "segname PROC and name H"]
    set receptor_acceptor [atomselect top "segname PROA PROB and name O"]
    set hbond_ligand_to_receptor 0

    set donor_coords [$ligand_donor get {index x y z}]
    set acceptor_coords [$receptor_acceptor get {index x y z}]
    foreach donor $donor_coords {
        foreach acceptor $acceptor_coords {
            set dpos [lrange $donor 1 end]
            set apos [lrange $acceptor 1 end]
            set distance [veclength [vecsub $dpos $apos]]
            if {$distance < 3.5} {
                incr hbond_ligand_to_receptor
            }
        }
    }

    # 配体作为受体，受体作为供体
    set receptor_donor [atomselect top "segname PROA PROB and name H"]
    set ligand_acceptor [atomselect top "segname PROC and name O"]
    set hbond_receptor_to_ligand 0

    set donor_coords [$receptor_donor get {index x y z}]
    set acceptor_coords [$ligand_acceptor get {index x y z}]
    foreach donor $donor_coords {
        foreach acceptor $acceptor_coords {
            set dpos [lrange $donor 1 end]
            set apos [lrange $acceptor 1 end]
            set distance [veclength [vecsub $dpos $apos]]
            if {$distance < 3.5} {
                incr hbond_receptor_to_ligand
            }
        }
    }

    # 总氢键数量
    set total_hbond [expr $hbond_ligand_to_receptor + $hbond_receptor_to_ligand]

    # 写入结果到 CSV 文件
    puts $outfile "$i,$hbond_ligand_to_receptor,$hbond_receptor_to_ligand,$total_hbond"

    # 删除选择（释放内存）
    $ligand_donor delete
    $receptor_acceptor delete
    $receptor_donor delete
    $ligand_acceptor delete
}

# 关闭文件和退出
close $outfile
quit
