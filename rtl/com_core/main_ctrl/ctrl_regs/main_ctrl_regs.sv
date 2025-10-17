//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief main_ctrl configuration registers
/// @date <COMMITTERDATE>
/// @author Christophe Flouzat  <christophe.flouzat@cea.fr>
/// @par company CEA/DRF/IRFU/DEDIP
//////////////////////////////////////////////////////////////////////////////
/// @par SPDX-FileCopyrightText: (c) 2025 CEA-Irfu <https://irfu.cea.fr>
/// @par SPDX-License-Identifier: CERN-OHL-W-2.0+
//////////////////////////////////////////////////////////////////////////////
/// @par git-tag <COMMITHASH>
/// @par git-branch 10-implement-clk_mgr
/// @history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

`default_nettype none // turn off implicit nets to discover typos in signal names

// =============================================================================
/// @fn main_ctrl_regs
/// @brief main_ctrl configuration registers
module main_ctrl_regs
import main_ctrl_pkg::*;
(
// slow control bus (wb_clk_i)
input   wire                        wb_clk_i                                            ,
input   wire                        wb_arst_ni                                         ,
input   wire  [C_WB_ADR_W     -1:0] wb_adr_i                                            ,
input   wire  [C_WB_DAT_W     -1:0] wb_dat_i                                            ,
output  logic [C_WB_DAT_W     -1:0] wb_dat_o                                            ,
input   wire                        wb_we_i                                             ,
input   wire                        wb_stb_i                                            ,
input   wire                        wb_cyc_i                                            ,
output  logic                       wb_ack_o                                            ,
output  logic                       wb_err_o                                            ,
// configuration registers
output logic  [C_WB_DAT_W     -1:0] conf_main_ctrl_wreg_o    [C_CONF_MAIN_CTRL_NB_WREG] ,
// seu error detection (clk_i)
output logic                        seu_err_o
);




endmodule : main_ctrl_regs

// turn implicit nets on again to avoid side effects
`default_nettype wire
