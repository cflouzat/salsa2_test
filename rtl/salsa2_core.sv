//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief salsa2 content (without drivers/receivers/pads)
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
/// @fn salsa2_core
/// @brief salsa2 content (without drivers/receivers/pads)
module salsa2_core
import salsa2_pkg::*;
(
// external reset
input   wire                        arst_ni                                             , //! AAsynchronous reset input active low
output  logic                       porst_no                                            , //! Power On Reset Output active low
// hssi unified or conventional interface
input   wire  [C_HSSIO_MODE_W -1:0] hssio_mode_i                                        , //! High speed command mode selection
input   wire                        uni_clk_i                                           , //! Unified cmd/clk input
input   wire                        std_clk_i                                           , //! Standard serial command clock input
input   wire                        std_cmd_i                                           , //! Standard serial command input, synchronous with std_clk_i
// afe
inout   wire                        analog_input_io             [C_NB_CHAN]             , //! Analog inputs from detector
inout   wire                        analog_test_input_io                                , //! Analog test input for frontend
inout   wire                        analog_test_output_io                               , //! Analog test output fo the frontend
inout   wire                        adc_vref1_io                                        , //! Adc voltage reference input 1
inout   wire                        adc_vref2_io                                        , //! Adc voltage reference input 2
inout   wire                        vbandgap_io                                         , //! Bandgap voltage output node
inout   wire                        vprobe_io                                           , //! Temperature/TID probe output
// digital outputs
output  logic                       hss_trigprim_o                                      , //! High speed serial primitive trigger output
output  logic                       hss_dat_o                   [C_NB_DLINK]            , //! High speed serial digital outputs
output  logic                       dsp_hit_o                                           , //! Dsp trigger detection output
// i2c
input   wire                        agnt_scl_i                                          , //! I2C scl input for chip slow control (agent)
input   wire                        agnt_sda_i                                          , //! I2C sda input for chip slow control (agent)
output  logic                       agnt_sda_o                                          , //! I2C sda output for chip slow control (agent)
output  logic                       mgr_scl_o                                           , //! I2C scl output to control external chips (manager)
input   wire                        mgr_sda_i                                           , //! I2C sda input to control external chips (manager)
output  logic                       mgr_sda_o                                           , //! I2C sda output to control external chips (manager)
input   wire  [C_CHIP_ID_W    -1:0] chip_id_i                                           , //! Low bits of chip slowcontrol (I2C agent) address
// Monitor
input   wire                        usr_gpio_d_i                [C_NB_GPIO_D]           , //! Digital (user) GPIO inputs
output  logic                       usr_gpio_d_o                [C_NB_GPIO_D]           , //! Digital (user) GPIO outputs
output  logic                       usr_gpio_d_dir_o            [C_NB_GPIO_D]           , //! Digital (user) GPIO direction (0: input, 1: output)
inout   wire                        usr_gpio_a_io               [C_NB_GPIO_A]           , //! Analog user inputs
inout   wire                        dbg_a_io                    [C_NB_DBG_A]            , //! Debug analog outputs
output  logic                       dbg_d_o                     [C_NB_DBG_D]            , //! Debug digital outputs
output  logic                       dbg_diff_o                  [C_NB_DBG_DIFF]         , //! Debug differential output
inout   wire                        pll_filter_io                                       , //! PLL filter analog node output
output  logic                       pll_lock_o                                          , //! PLL lock digital output
// ioring control
output  logic [C_WB_DAT_W  -1:0]    conf_ioring_wreg_o          [C_CONF_IORING_NB_WREG]   //! Configuration bits for the ioring
);

// adc
logic                         l_adc_clk                                         ; //! adc sampling clock
logic                         l_adc_arst_n                                      ; //! AAsynchronous reset on adc sampling clock (active low)
logic                         l_adc_hs_clk                                      ; //! adc high speed sampling clock
logic   [C_ADC_W        -1:0] l_adc_dat                 [C_NB_CHAN]             ;

// output packets
logic                         l_pkt_clk                                         ; //! Packettization clock
logic                         l_pkt_arst_n                                      ; //! AAsynchronous reset on Pakettization clock (active low)
logic   [C_PKT_DAT_W    -1:0] l_pkt_dat_word            [C_NB_DLINK]            ; //! Data words to serialize out
logic                         l_pkt_dat_valid           [C_NB_DLINK]            ; //! ==1 for valid data words
logic   [C_PKT_DAT_W    -1:0] l_pkt_trigprim_word                               ; //! Trigprim words to serialize out
logic                         l_pkt_trigprim_valid                              ; //! ==1 for valid Trigprim data words
// status packet words
logic                         l_pkt_status_avail                                ; //! ==1 when at least 1 full packet is avail for read
logic                         l_pkt_status_rd                                   ; //! Request next data from FIFO in main_ctrl
logic   [C_PKT_DAT_W    -1:0] l_pkt_status_word                                 ; //! main_ctrl packet words
//logic [C_PKT_SDAT_W   -1:0] l_pkt_rdat                                          ;
//logic [C_CMD_SYNC_W+1 -1:0] l_pkt_cmd                                           ;

// synchronous commands
logic                         l_cmd_clk                                         ; //! Synchronous command clock
logic                         l_cmd_arst_n                                      ; //! AAsynchronous reset on command clock (active low)
logic   [32             -1:0] l_cmd_req_bits                                    ; //! Synchronous commands bits request (aka fast commands)
logic   [32             -1:0] l_cmd_ack_bits                                    ; //! Synchronous commands bits acknowledge (aka fast commands)

// wishbone
logic                         l_wb_clk                                         ; //! Wishbone bus clock
logic                         l_wb_arst_n                                      ; //! Wishbone bus reset active low
logic   [C_WB_ADR_W     -1:0] l_wb_adr                                         ; //! Wishbone bus address
logic   [C_WB_DAT_W     -1:0] l_wb_dat_c2w                                     ; //! Wishbone bus data output, i.e. chip to world
logic   [C_WB_DAT_W     -1:0] l_wb_dat_w2c                                     ; //! Wishbone bus data input, i.e. world to chip
logic                         l_wb_we                                          ; //! Wishbone bus write enable when ==1
logic                         l_wb_stb                                         ; //! Wishbone bus strobe (select) when ==1
logic                         l_wb_cyc                                         ; //! Wishbone bus clock cycle select when ==1
logic                         l_wb_ack                                         ; //! Wishbone bus acknowledge feedback input

// monitoring adc
logic                         l_usr_mon_clk                                     ; //! User monitoring clock
logic                         l_usr_mon_arst_n                                  ; //! AAsynchronous reset on User monitoring clock (active low)
logic                         l_usr_mon_en                                      ;
logic   [C_USR_MON_W    -1:0] l_usr_mon_dat                                     ;
logic                         l_usr_mon_dvalid                                  ;
logic                         l_dbg_mon                 [C_NB_DBG_D]            ;

// configuration bits
logic                       l_conf_clk                                          ;
logic                       l_conf_arst_n                                       ;
logic   [C_WB_DAT_W   -1:0] l_conf_analog_wreg          [C_CONF_ANALOG_NB_WREG] ;
//logic   [C_WB_DAT_W   -1:0] l_conf_analog_rreg          [C_CONF_ANALOG_NB_RREG] ;
logic   [C_WB_DAT_W     -1:0]l_conf_user_wreg           [C_CONF_USER_NB_WREG]  ;
logic   [C_WB_DAT_W     -1:0]l_conf_user_rreg           [C_CONF_USER_NB_RREG]  ;

// analog
wire                          l_vbandgap                                        ;

logic                         l_seu_err                 [C_NB_BLOCK-1]         ;
logic   [C_NB_BLOCK     -1:0] l_test_vect_select                               ; // one hot encoded
logic   [C_NB_DBG_D     -1:0] l_test_vect               [C_NB_BLOCK]           ;

salsa2_analog inst_analog_mixed(
  .arst_ni                                  (   arst_ni                             ),
  .porst_no                                 (   porst_no                            ),
  .analog_input_io                          (   analog_input_io                     ),
  .analog_test_input_io                     (   analog_test_input_io                ),
  .analog_test_output_io                    (   analog_test_output_io               ),
  .adc_clk_i                                ( l_adc_clk                             ),
  .adc_hs_clk_i                             ( l_adc_hs_clk                          ),
  .adc_dat_o                                ( l_adc_dat                             ),
  .vbandgap_input_io                        ( l_vbandgap                            ),
  .adc_vref1_io                             (   adc_vref1_io                        ),
  .adc_vref2_io                             (   adc_vref2_io                        ),
  .conf_analog_wreg_i                       ( l_conf_analog_wreg                    )
//.conf_analog_rreg_o                       ( l_conf_analog_rreg                    )
);

/*
// signals to monitor TODO

salsa2_user inst_user_ctrl (
  .arst_ni                                  ( arst_ni                                 ),
  .conf_clk_i                               ( l_conf_clk                               ),
  .mgr_scl_o                                (   mgr_scl_i                              ),
  .mgr_sda_i                                (   mgr_sda_i                              ),
  .mgr_sda_o                                (   mgr_sda_o                              ),
  .vbandgap_output_io                       ( l_vbandgap                               ),
  .vprobe_io                                (   vprobe_io                              ),
  .usr_gpio_d_o                             (   usr_gpio_d_o                           ),
  .usr_gpio_d_i                             (   usr_gpio_d_i                           ),
  .usr_gpio_d_dir_o                         (   usr_gpio_d_dir_o                       ),
  .usr_gpio_a_io                            (   usr_gpio_a_io                          ),
  .usr_mon_clk_i                            ( l_usr_mon_clk                            ),
  .dbg_a_output_io                          (   dbg_a_io                               ),
  .conf_user_wreg_i                         ( l_conf_user_wreg                         ),
  .conf_user_rreg_o                         ( l_conf_user_rreg                         ),
  .test_vect_o                              ( l_test_vect     [C_CONF_USER_PAGE]       ),
  .seu_err_o                                ( l_seu_err       [C_CONF_USER_PAGE-1]     )
);
*/

com_core inst_com_core (
  .arst_ni                                  (   arst_ni                                ),
// unified or conventional interface
  .hssio_mode_i                             (   hssio_mode_i                           ),
  .uni_clk_i                                (   uni_clk_i                              ),
  .std_clk_i                                (   std_clk_i                              ),
  .std_cmd_i                                (   std_cmd_i                              ),
// adc sampling (adc_clk)
  .adc_clk_o                                ( l_adc_clk                                ),
  .adc_arst_no                              ( l_adc_arst_n                             ),
  .adc_hs_clk_o                             ( l_adc_hs_clk                             ),
// cmd path (cmd_clk)
  .cmd_clk_o                                ( l_cmd_clk                                ),
  .cmd_arst_no                              ( l_cmd_arst_n                             ),
  .cmd_req_bits_o                           ( l_cmd_req_bits                           ),
  .cmd_ack_bits_i                           ( l_cmd_ack_bits                           ),
// packet words to serialize (pkt_clk)
  .pkt_clk_o                                ( l_pkt_clk                                ),
  .pkt_arst_no                              ( l_pkt_arst_n                             ),
  .pkt_dat_word_i                           ( l_pkt_dat_word                           ),
  .pkt_dat_valid_i                          ( l_pkt_dat_valid                          ),
  .pkt_trigprim_word_i                      ( l_pkt_trigprim_word                      ),
  .pkt_trigprim_valid_i                     ( l_pkt_trigprim_valid                     ),
// status packet words (pkt_clk)
  .pkt_status_avail_o                       ( l_pkt_status_avail                       ),
  .pkt_status_rd_i                          ( l_pkt_status_rd                          ),
  .pkt_status_word_o                        ( l_pkt_status_word                        ),
// serial data outputs (hss_clk)
  .hss_dat_o                                (   hss_dat_o                              ),
  .hss_trigprim_o                           (   hss_trigprim_o                         ),
// analog (PLL)
  .vbandgap_input_io                        ( l_vbandgap                               ),
  .pll_filter_io                            (   pll_filter_io                          ),
  .pll_lock_o                               (   pll_lock_o                             ),
// user
  .usr_mon_clk_o                            ( l_usr_mon_clk                            ),
  .usr_mon_arst_no                          ( l_usr_mon_arst_n                         ),
// slow control internal bus (wb_clk_o)
  .wb_clk_o                                 ( l_wb_clk                                 ),
  .wb_arst_no                               ( l_wb_arst_n                              ),
  .wb_adr_o                                 ( l_wb_adr                                 ),
  .wb_dat_i                                 ( l_wb_dat_c2w                             ),
  .wb_dat_o                                 ( l_wb_dat_w2c                             ),
  .wb_we_o                                  ( l_wb_we                                  ),
  .wb_stb_o                                 ( l_wb_stb                                 ),
  .wb_cyc_o                                 ( l_wb_cyc                                 ),
  .wb_ack_i                                 ( l_wb_ack                                 ),
// slow control i2c if (wb_clk_i)
  .agnt_scl_i                               (   agnt_scl_i                             ),
  .agnt_sda_i                               (   agnt_sda_i                             ),
  .agnt_sda_o                               (   agnt_sda_o                             ),
  .chip_id_i                                (   chip_id_i                              ),
// configuration registers
  .conf_analog_wreg_o                       ( l_conf_analog_wreg                       ),
//.conf_analog_rreg_i                       ( l_conf_analog_rreg                       ),
  .conf_ioring_wreg_o                       (   conf_ioring_wreg_o                     ),
  .conf_user_wreg_o                         ( l_conf_user_wreg                         ),
  .conf_user_rreg_i                         ( l_conf_user_rreg                         )
// test
//.test_vect_o                              ( l_test_vect     [C_CONF_COM_CORE_PAGE]   ),
// seu error detection
//.seu_err_o                                ( l_seu_err       [C_CONF_COM_CORE_PAGE-1] )
);

salsa2_dsp inst_digital_signal_processing (
  .dsp_clk_i                                ( l_adc_clk                                ),
  .dsp_arst_ni                              ( l_adc_arst_n                             ),
  .dsp_dat_i                                ( l_adc_dat                                ),
  .dsp_hit_o                                (   dsp_hit_o                              ),
  .pkt_clk_i                                ( l_pkt_clk                                ),
  .pkt_arst_ni                              ( l_pkt_arst_n                             ),
  .pkt_dat_word_o                           ( l_pkt_dat_word                           ),
  .pkt_dat_valid_o                          ( l_pkt_dat_valid                          ),
  .pkt_trigprim_word_o                      ( l_pkt_trigprim_word                      ),
  .pkt_trigprim_valid_o                     ( l_pkt_trigprim_valid                     ),
  .pkt_status_avail_i                       ( l_pkt_status_avail                       ),
  .pkt_status_rd_o                          ( l_pkt_status_rd                          ),
  .pkt_status_word_i                        ( l_pkt_status_word                        ),
  .cmd_clk_i                                ( l_cmd_clk                                ),
  .cmd_arst_ni                              ( l_cmd_arst_n                             ),
  .cmd_req_bits_i                           ( l_cmd_req_bits                           ),
  .cmd_ack_bits_o                           ( l_cmd_ack_bits                           ),
  .wb_clk_i                                 ( l_wb_clk                                 ),
  .wb_arst_ni                               ( l_wb_arst_n                              ),
  .wb_adr_i                                 ( l_wb_adr                                 ),
  .wb_dat_i                                 ( l_wb_dat_w2c                             ),
  .wb_dat_o                                 ( l_wb_dat_c2w                             ),
  .wb_we_i                                  ( l_wb_we                                  ),
  .wb_stb_i                                 ( l_wb_stb                                 ),
  .wb_cyc_i                                 ( l_wb_cyc                                 ),
  .wb_ack_o                                 ( l_wb_ack                                 ),
  .test_vect_o                              ( l_test_vect     [C_CONF_DSP_PAGE]        ),
  .seu_err_o                                ( l_seu_err       [C_CONF_DSP_PAGE-1]      )
);

/*
logic   [C_NB_DBG_D     -1:0] l_test_vect_muxout                           ;
always_comb begin : mux_test_vect_output
  case (l_test_vect_select)
    for(int i;i<C_NB_BLOCK;i++) begin
      (1<<i): l_test_vect_muxout = l_test_vect [i] ;
    end
    default: l_test_vect_muxout = '0;
  endcase
end : mux_test_vect_output

for(genvar i=0;i<C_NB_DBG_D;i++) begin : gen_db_dig_output_bits
  assign dbg_d_o   [i] = l_test_vect_muxout [i];
end : gen_db_dig_outputA_bits
*/

endmodule: salsa2_core

// turn implicit nets on again to avoid side effects
`default_nettype wire

