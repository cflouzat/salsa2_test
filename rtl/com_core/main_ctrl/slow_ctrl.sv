//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief slow control of the salsa2 chip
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
/// @fn slow_ctrl
/// @brief main control of the salsa2 chip
module slow_ctrl
import main_ctrl_pkg::*;
(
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
output  logic [C_WB_DAT_W     -1:0] conf_analog_wreg_o          [C_CONF_ANALOG_NB_WREG] ,
//input   wire  [C_WB_DAT_W     -1:0] conf_analog_rreg_i          [C_CONF_ANALOG_NB_RREG] ,
output  logic [C_WB_DAT_W     -1:0] conf_com_core_wreg_o        [C_CONF_COM_CORE_NB_WREG]  ,
input   wire  [C_WB_DAT_W     -1:0] conf_com_core_rreg_i        [C_CONF_COM_CORE_NB_RREG]  ,
output  logic [C_WB_DAT_W     -1:0] conf_ioring_wreg_o          [C_CONF_IORING_NB_WREG] ,
output  logic [C_WB_DAT_W     -1:0] conf_user_wreg_o            [C_CONF_USER_NB_WREG]   ,
input   wire  [C_WB_DAT_W     -1:0] conf_user_rreg_i            [C_CONF_USER_NB_RREG]
);

// tmrg default do_not_triplicate

localparam int  C_WB_ADR_W_BYTES  = 2 ;
localparam int  C_WB_DAT_W_BYTES  = 1 ;
localparam int  C_BYTE_W        = 8 ; // 1 byte length is 8 bits

logic               [7                            -1:0] l_i2c_addr                                ;
logic               [7                            -1:0] l_bc_addr                                 ;
logic                                                   l_i2c_activity                            ;
logic                                                   l_i2c_err                                 ;
logic                                                   l_i2c_agnt_scl                            ;
logic                                                   l_i2c_agnt_sda_c2w                        ;
logic                                                   l_i2c_agnt_sda_w2c                        ;
logic                                                   l_i2c_agnt_wb_err                         ;
logic               [C_WB_ADR_W_BYTES*C_BYTE_W    -1:0] l_wb_adr                                  ;
logic               [C_WB_DAT_W_BYTES*C_BYTE_W    -1:0] l_wb_dat_w2c                              ;
logic               [C_WB_DAT_W_BYTES*C_BYTE_W    -1:0] l_wb_dat_c2w                              ;
logic                                                   l_wb_we                                   ;
logic                                                   l_wb_stb                                  ;
logic                                                   l_wb_cyc                                  ;
logic                                                   l_wb_ack                                  ;
logic                                                   l_wb_err                                  ;

assign l_i2c_addr                                 =       { {C_SC_BASE_ADDR[7 -1:3]},{chip_id_i} };
assign l_bc_addr                                  =       {C_SC_BCAST_ADDR[7 -1:0]}               ;
assign l_i2c_agnt_scl                             =       agnt_scl_i                              ;
assign l_i2c_agnt_sda_w2c                         =       agnt_sda_i                              ;
assign   agnt_sda_o                               =     l_i2c_agnt_sda_c2w                        ;
assign   wb_adr_o                                 =     l_wb_adr [C_WB_ADR_W -1:0]                ;
assign   wb_dat_o                                 =     l_wb_dat_w2c                              ;
assign   wb_we_o                                  =     l_wb_we                                   ;
assign   wb_stb_o                                 =     l_wb_stb                                  ;
assign   wb_cyc_o                                 =     l_wb_cyc                                  ;

i2c_slave_wb_master_arstb #(
    .ADRLEN                 ( C_WB_ADR_W_BYTES        ),
    .DATLEN                 ( C_WB_DAT_W_BYTES        )
  )
  inst_i2c_agent (
    .chip_addr_i            ( l_i2c_addr              ),
    .broadcast_addr_i       ( l_bc_addr               ),
    .clock                  (   wb_clk_i              ),
    .arst_n                 (   wb_arst_ni           ),
    .i2c_scl_i              ( l_i2c_agnt_scl          ),
    .i2c_sda_o              ( l_i2c_agnt_sda_c2w      ),
    .i2c_sda_i              ( l_i2c_agnt_sda_w2c      ),
    .wb_adr_o               ( l_wb_adr                ),
    .wb_dat_o               ( l_wb_dat_w2c            ),
    .wb_dat_i               ( l_wb_dat_c2w            ),
    .wb_wen_o               ( l_wb_we                 ),
    .wb_stb_o               ( l_wb_stb                ),
    .wb_cyc_o               ( l_wb_cyc                ),
    .wb_ack_i               ( l_wb_ack                ),
    .enable_o               ( l_i2c_activity          ),
    .err_wb_adr_o           ( l_i2c_agnt_wb_err       )
  );

logic  [C_WB_DAT_W     -1:0] l_conf_main_ctrl_wreg    [C_CONF_MAIN_CTRL_NB_WREG];

logic  [C_WB_DAT_W     -1:0] l_main_ctrl_wb_dat_c2w   ;
logic                        l_main_ctrl_wb_ack       ;
logic                        l_main_ctrl_wb_err       ;
logic                        l_main_ctrl_seu_err      ;
main_ctrl_regs inst_main_ctrl_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_main_ctrl_wb_dat_c2w  ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_main_ctrl_wb_ack      ),
    .wb_err_o               ( l_main_ctrl_wb_err      ),
    .seu_err_o              ( l_main_ctrl_seu_err     ),
    .conf_main_ctrl_wreg_o  ( l_conf_main_ctrl_wreg   )
  );

logic  [C_WB_DAT_W     -1:0] l_analog_wb_dat_c2w      ;
logic                        l_analog_wb_ack          ;
logic                        l_analog_wb_err          ;
logic                        l_analog_seu_err         ;
analog_regs inst_analog_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_analog_wb_dat_c2w     ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_analog_wb_ack         ),
    .wb_err_o               ( l_analog_wb_err         ),
    .seu_err_o              ( l_analog_seu_err        ),
    .conf_analog_wreg_o     (   conf_analog_wreg_o    )
  );
/*
logic  [C_WB_DAT_W     -1:0] l_dsp_wb_dat_c2w         ;
logic                        l_dsp_wb_ack             ;
logic                        l_dsp_wb_err             ;
logic                        l_dsp_seu_err            ;
dsp_regs inst_dsp_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_wb_dat_c2w            ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_wb_ack                ),
    .wb_err_o               ( l_dsp_wb_err            ),
    .seu_err_o              ( l_dsp_seu_err           ),
    .conf_dsp_wreg_o        (   conf_dsp_wreg_o       )
  );
*/
logic  [C_WB_DAT_W     -1:0] l_ioring_wb_dat_c2w      ;
logic                        l_ioring_wb_ack          ;
logic                        l_ioring_wb_err          ;
logic                        l_ioring_seu_err         ;
ioring_regs inst_ioring_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_ioring_wb_dat_c2w     ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_ioring_wb_ack         ),
    .wb_err_o               ( l_ioring_wb_err         ),
    .seu_err_o              ( l_ioring_seu_err        ),
    .conf_ioring_wreg_o     (   conf_ioring_wreg_o    )
  );

logic  [C_WB_DAT_W     -1:0] l_com_core_wb_dat_c2w    ;
logic                        l_com_core_wb_ack        ;
logic                        l_com_core_wb_err        ;
logic                        l_com_core_seu_err       ;
com_core_regs inst_com_core_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_com_core_wb_dat_c2w   ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_com_core_wb_ack       ),
    .wb_err_o               ( l_com_core_wb_err       ),
    .seu_err_o              ( l_com_core_seu_err      ),
    .conf_com_core_wreg_o   (   conf_com_core_wreg_o  ),
    .conf_com_core_rreg_i   (   conf_com_core_rreg_i  )
  );

logic  [C_WB_DAT_W     -1:0] l_user_wb_dat_c2w        ;
logic                        l_user_wb_ack            ;
logic                        l_user_wb_err            ;
logic                        l_user_seu_err           ;
user_regs inst_user_regs (
    .wb_clk_i               (   wb_clk_i              ),
    .wb_arst_ni            (   wb_arst_ni           ),
    .wb_adr_i               ( l_wb_adr                ),
    .wb_dat_i               ( l_wb_dat_w2c            ),
    .wb_dat_o               ( l_user_wb_dat_c2w       ),
    .wb_we_i                ( l_wb_we                 ),
    .wb_stb_i               ( l_wb_stb                ),
    .wb_cyc_i               ( l_wb_cyc                ),
    .wb_ack_o               ( l_user_wb_ack           ),
    .wb_err_o               ( l_user_wb_err           ),
    .seu_err_o              ( l_user_seu_err          ),
    .conf_user_wreg_o       (   conf_user_wreg_o      ),
    .conf_user_rreg_i       (   conf_user_rreg_i      )
  );

assign l_wb_dat_c2w         = l_main_ctrl_wb_dat_c2w
                            | l_analog_wb_dat_c2w
                            | l_ioring_wb_dat_c2w
                            | l_com_core_wb_dat_c2w
                            | l_user_wb_dat_c2w
                            ;
assign l_wb_ack             = l_main_ctrl_wb_ack
                            | l_analog_wb_ack
                            | l_ioring_wb_ack
                            | l_com_core_wb_ack
                            | l_user_wb_ack
                            ;
assign l_wb_err             = l_main_ctrl_wb_err
                            | l_analog_wb_err
                            | l_ioring_wb_err
                            | l_com_core_wb_err
                            | l_user_wb_err
                            ;

endmodule : slow_ctrl

// turn implicit nets on again to avoid side effects
`default_nettype wire
