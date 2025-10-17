//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief main control of the salsa2 chip
/// @date <COMMITTERDATE>
/// @author Christophe Flouzat  <christophe.flouzat@cea.fr>
/// @par company CEA/DRF/IRFU/DEDIP
//////////////////////////////////////////////////////////////////////////////
/// @par SPDX-FileCopyrightText: (c) 2024 CEA-Irfu <https://irfu.cea.fr>
/// @par SPDX-License-Identifier: CERN-OHL-W-2.0+
//////////////////////////////////////////////////////////////////////////////
/// @par git-tag <COMMITHASH>
/// @par git-branch 10-implement-clk_mgr
/// @history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////


`default_nettype none // turn off implicit nets to discover typos in signal names

// =============================================================================
/// @fn main_ctrl
/// @brief main control of the salsa2 chip
module main_ctrl
import main_ctrl_pkg::*;
(
// cmd path (cmd_clk)
input   wire                        cmd_clk_i                                           , //! synchronous command clock
input   wire                        cmd_arst_ni                                         , //! Asynchronous reset on command clock (active low)
input   wire  [C_CMD_SYNC_W   -1:0] cmd_dat_i                                           , //! synchronous command data word
output  logic [32             -1:0] cmd_req_bits_o                                      , //! Synchronous commands bits request (aka fast commands)
input   wire  [32             -1:0] cmd_ack_bits_i                                      , //! Synchronous commands bits acknowledge (aka fast commands)
// status packet words (pkt_clk)
input   wire                        pkt_clk_i                                           , //! Packettization clock
input   wire                        pkt_arst_ni                                         , //! Asynchronous reset on Pakettization clock (active low)
output  logic                       pkt_status_avail_o                                  , //! ==1 when at least 1 full packet is avail for read
input   wire                        pkt_status_rd_i                                     , //! Request next data from FIFO in main_ctrl
output  logic [C_PKT_DAT_W    -1:0] pkt_status_word_o                                   , //! status packet words
// slow control internal bus (wb_clk)
input   wire                        wb_clk_i                                            , //! Wishbone bus clock
input   wire                        wb_arst_ni                                         , //! Wishbone bus reset active low
output  logic [C_WB_ADR_W     -1:0] wb_adr_o                                            , //! Wishbone bus address
output  logic [C_WB_DAT_W     -1:0] wb_dat_o                                            , //! Wishbone bus data output
input   wire  [C_WB_DAT_W     -1:0] wb_dat_i                                            , //! Wishbone bus data input
output  logic                       wb_we_o                                             , //! Wishbone bus write enable when ==1
output  logic                       wb_stb_o                                            , //! Wishbone bus strobe (select) when ==1
output  logic                       wb_cyc_o                                            , //! Wishbone bus clock cycle select when ==1
input   wire                        wb_ack_i                                            , //! Wishbone bus acknowledge feedback input
// slow control i2c if (wb_clk)
input   wire                        agnt_scl_i                                          , //! I2C scl line for chip slow control (agent)
input   wire                        agnt_sda_i                                          , //! I2C sda input for chip slow control (agent)
output  logic                       agnt_sda_o                                          , //! I2C sda output for chip slow control (agent)
input   wire  [C_CHIP_ID_W    -1:0] chip_id_i                                           , //! Low bits of chip slowcontrol (I2C agent) address
// configuration registers (wb_clk)
output  logic [C_WB_DAT_W     -1:0] conf_analog_wreg_o          [C_CONF_ANALOG_NB_WREG] , //! Configuration bits of the analog part
//input   wire  [C_WB_DAT_W     -1:0] conf_analog_rreg_i          [C_CONF_ANALOG_NB_RREG] , //! Configuration read bits out of the analog part
output  logic [C_WB_DAT_W     -1:0] conf_com_core_wreg_o        [C_CONF_COM_CORE_NB_WREG]  , //! Configuration bits of the com_core
input   wire  [C_WB_DAT_W     -1:0] conf_com_core_rreg_i        [C_CONF_COM_CORE_NB_RREG]  , //! Configuration read bits out of the com_core
output  logic [C_WB_DAT_W     -1:0] conf_ioring_wreg_o          [C_CONF_IORING_NB_WREG] , //! Configuration bits of the ioring
output  logic [C_WB_DAT_W     -1:0] conf_user_wreg_o            [C_CONF_USER_NB_WREG]   , //! Configuration bits of the user unit
input   wire  [C_WB_DAT_W     -1:0] conf_user_rreg_i            [C_CONF_USER_NB_RREG]     //! Configuration read bits out of the user unit
);

// tmrg default do_not_triplicate

slow_ctrl inst_slow_control (
// slow control internal bus (wb_clk)
  .wb_clk_i                     (   wb_clk_i                                            ),
  .wb_arst_ni                  (   wb_arst_ni                                         ),
  .wb_adr_o                     (   wb_adr_o                                            ),
  .wb_dat_i                     (   wb_dat_i                                            ),
  .wb_dat_o                     (   wb_dat_o                                            ),
  .wb_we_o                      (   wb_we_o                                             ),
  .wb_stb_o                     (   wb_stb_o                                            ),
  .wb_cyc_o                     (   wb_cyc_o                                            ),
  .wb_ack_i                     (   wb_ack_i                                            ),
// slow control i2c if (wb_clk)
  .agnt_scl_i                   (   agnt_scl_i                                          ),
  .agnt_sda_i                   (   agnt_sda_i                                          ),
  .agnt_sda_o                   (   agnt_sda_o                                          ),
  .chip_id_i                    (   chip_id_i                                           ),
// configuration registers (wb_clk)
  .conf_analog_wreg_o           (   conf_analog_wreg_o                                  ),
//.conf_analog_rreg_i           (   conf_analog_rreg_i                                  ),
  .conf_com_core_wreg_o         (   conf_com_core_wreg_o                                ),
  .conf_com_core_rreg_i         (   conf_com_core_rreg_i                                ),
  .conf_ioring_wreg_o           (   conf_ioring_wreg_o                                  ),
  .conf_user_wreg_o             (   conf_user_wreg_o                                    ),
  .conf_user_rreg_i             (   conf_user_rreg_i                                    )
);

endmodule : main_ctrl

// turn implicit nets on again to avoid side effects
`default_nettype wire
