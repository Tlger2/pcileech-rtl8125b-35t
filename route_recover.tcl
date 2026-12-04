# route_recover.tcl
# Resume from pcie_top_wrapper_physopt.dcp, apply the missing user_reset_out
# false path (was blocked by an 'if' guard in the XDC during the original
# impl run — constraint was NEVER applied), then route and write bitstream.
#
# Run from: C:\Users\jaxso\pcileech-rtl8125b-35t\
#   vivado -mode batch -source route_recover.tcl

set impl_dir "C:/Users/jaxso/pcileech-rtl8125b-35t/vivado_project/rtl8125b_dma.runs/impl_1"
set physopt_dcp "$impl_dir/pcie_top_wrapper_physopt.dcp"
set bit_file    "$impl_dir/pcie_top_wrapper.bit"

puts "--- route_recover: opening physopt checkpoint ---"
open_checkpoint $physopt_dcp

puts "--- route_recover: applying missing user_reset_out false path ---"
set_false_path -quiet \
    -from [get_cells -quiet -hierarchical -filter {NAME =~ *user_reset_out_reg* && IS_SEQUENTIAL == 1}] \
    -to   [get_cells -quiet -hierarchical -filter {NAME =~ *xpm_fifo_rst_inst*  && IS_SEQUENTIAL == 1}]

puts "--- route_recover: running route_design ---"
route_design

puts "--- route_recover: writing routed checkpoint ---"
write_checkpoint -force "$impl_dir/pcie_top_wrapper_routed.dcp"

puts "--- route_recover: writing timing report ---"
report_timing_summary -file "$impl_dir/timing_routed.rpt"

puts "--- route_recover: writing bitstream ---"
write_bitstream -force -bin_file $bit_file

puts "--- route_recover: DONE --- bitstream at $bit_file ---"
