//////////////////////////////////////////////////////////////////////////////
//! @file <FILE>
//! @date Thu Aug 21 16:15:28 2025 +0200
//! @author Christophe Flouzat   <christophe.flouzat@cea.fr>
//! @copyright company CEA/DRF/IRFU/DEDIP <https://cea.fr>
//! @copyright CERN-OHL-W-2.0+ (c) 2025 CEA-Irfu <https://irfu.cea.fr>
//////////////////////////////////////////////////////////////////////////////
//! @version git-tag d692986aa6d4717be9da0d4919d49f4080406656, git-branch main
/// history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

`default_nettype none // turn off implicit nets to discover typos in signal names

// =============================================================================
//! @brief communication core of the salsa2 chip
module com_core
import com_core_pkg::*;
(
  input   wire                          arst_ni                                               , //! AAsynchronous reset input active low
  // unified or conventional interface
  input   wire  [C_HSSIO_MODE_W -1:0]   hssio_mode_i                                          , //! High speed command mode selection
  input   wire                          uni_clk_i                                             , //! Unified cmd/clk input
  input   wire                          std_clk_i                                             , //! Standard serial command clock input
  input   wire                          std_cmd_i                                             , //! Standard serial command input, synchronous with std_clk
  // adc sampling (adc_clk)
  output  logic                         adc_clk_o                                             , //! adc sampling clock
  output  logic                         adc_arst_no                                           , //! Asynchronous reset on adc sampling clock (active low)
  output  logic                         adc_hs_clk_o                                          , //! adc high speed sampling clock
  // cmd path (cmd_clk)
  output  logic                         cmd_clk_o                                             , //! Synchronous command clock
  output  logic                         cmd_arst_no                                           , //! Asynchronous reset on command clock (active low)
  output  logic [32             -1:0]   cmd_req_bits_o                                        , //! Synchronous commands bits request (aka fast commands)
  input   wire  [32             -1:0]   cmd_ack_bits_i                                        , //! Synchronous commands bits acknowledge (aka fast commands)
  // packet words to serialize (pkt_clk)
  output  logic                         pkt_clk_o                                             , //! Packettization clock
  output  logic                         pkt_arst_no                                           , //! Asynchronous reset on Pakettization clock (active low)
  input   wire  [C_PKT_DAT_W    -1:0]   pkt_dat_word_i              [C_NB_DLINK]              , //! Data words to serialize out
  input   wire                          pkt_dat_valid_i             [C_NB_DLINK]              , //! ==1 for valid data words
  input   wire  [C_PKT_DAT_W    -1:0]   pkt_trigprim_word_i                                   , //! Trigprim words to serialize out
  input   wire                          pkt_trigprim_valid_i                                  , //! ==1 for valid data words
  // status packet words (pkt_clk)
  output  logic                         pkt_status_avail_o                                    , //! ==1 when at least 1 full packet is avail for read
  input   wire                          pkt_status_rd_i                                       , //! Request next data from FIFO in main_ctrl
  output  logic [C_PKT_DAT_W    -1:0]   pkt_status_word_o                                     , //! main_ctrl packet words
  // serial data outputs (hss_clk)
  output  logic                         hss_dat_o                   [C_NB_DLINK]              , //! High speed serial digital outputs
  output  logic                         hss_trigprim_o                                        , //! High speed serial primitive trigger output
  // analog (PLL)
  inout   wire                          vbandgap_input_io                                     , //! Bandgap voltage input node
  inout   wire                          pll_filter_io                                         , //! PLL filter analog node output
  output  logic                         pll_lock_o                                            , //! PLL lock digital output
  // user (usr_mon_clk)
  output  logic                         usr_mon_clk_o                                         , //! User monitoring clock
  output  logic                         usr_mon_arst_no                                       , //! aAsynchronous reset on User monitoring clock (active low)
  // slow control internal bus (wb_clk)
  output  logic                         wb_clk_o                                              , //! Wishbone bus clock
  output  logic                         wb_arst_no                                            , //! Wishbone bus reset active low
  output  logic [C_WB_ADR_W     -1:0]   wb_adr_o                                              , //! Wishbone bus address
  output  logic [C_WB_DAT_W     -1:0]   wb_dat_o                                              , //! Wishbone bus data output
  input   wire  [C_WB_DAT_W     -1:0]   wb_dat_i                                              , //! Wishbone bus data input
  output  logic                         wb_we_o                                               , //! Wishbone bus write enable when ==1
  output  logic                         wb_stb_o                                              , //! Wishbone bus strobe (select) when ==1
  output  logic                         wb_cyc_o                                              , //! Wishbone bus clock cycle select when ==1
  input   wire                          wb_ack_i                                              , //! Wishbone bus acknowledge feedback input
  // slow control i2c if (wb_clk)
  input   wire                          agnt_scl_i                                            , //! I2C scl line for chip slow control (agent)
  input   wire                          agnt_sda_i                                            , //! I2C sda input for chip slow control (agent)
  output  logic                         agnt_sda_o                                            , //! I2C sda output for chip slow control (agent)
  input   wire  [C_CHIP_ID_W    -1:0]   chip_id_i                                             , //! Low bits of chip slowcontrol (I2C agent) address
  // configuration registers (wb_clk)
  output logic  [C_WB_DAT_W     -1:0]   conf_analog_wreg_o          [C_CONF_ANALOG_NB_WREG]   , //! Configuration bits of the analog part
//input  wire   [C_WB_DAT_W     -1:0]   conf_analog_rreg_i          [C_CONF_ANALOG_NB_WREG]   , //! Configuration bits of the analog part
  output logic  [C_WB_DAT_W     -1:0]   conf_ioring_wreg_o          [C_CONF_IORING_NB_WREG]   , //! Configuration bits of the ioring
  output logic  [C_WB_DAT_W     -1:0]   conf_user_wreg_o            [C_CONF_USER_NB_WREG]     , //! Configuration bits of the user unit
  input  wire   [C_WB_DAT_W     -1:0]   conf_user_rreg_i            [C_CONF_USER_NB_RREG]       //! Configuration read bits out of the user unit
  // test
//output  logic [C_NB_DBG_D     -1:0]   test_vect_o                                           , //! test vector bits for debug
  // seu error detection
//output  logic                         seu_err_o                                               //! seu error detection for statistics
);

// +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// configuration registers and fields

  logic         [C_WB_DAT_W     -1:0] l_conf_com_core_wreg          [C_CONF_COM_CORE_NB_WREG] ;
  logic         [C_WB_DAT_W     -1:0] l_conf_com_core_rreg          [C_CONF_COM_CORE_NB_RREG] ;

  logic         [8              -1:0] l_conf_adc_clk_divide_by                                ;
  logic         [3              -1:0] l_conf_mon_clk_divide_by                                ;
  logic                               l_proc_clk_en                                           ;
  logic                               l_proc_clk_resync_request                               ;

// +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// high speed serial inputs and clock/reset generation

  // adc sampling (adc_clk)
  logic                               l_adc_clk                                               ; //! adc sampling clock
  logic                               l_adc_arst_n                                            ; //! adc sampling reset active low
  logic                               l_adc_hs_clk                                            ; //! adc high speed sampling clock
  // cmd path (cmd_clk)
  logic                               l_cmd_clk                                               ; //! Synchronous command clock
  logic                               l_cmd_arst_n                                            ; //! Synchronous command reset active low
  logic         [C_CMD_SYNC_W   -1:0] l_cmd_dat                                               ; //! Synchronous command data
  // packet words to serialize (pkt_clk)
  logic                               l_pkt_clk                                               ; //! Packettization clock
  logic                               l_pkt_arst_n                                            ; //! Packettization reset active low
  logic                               l_pkt_aux_clk                                           ; //! Packettization auxiliary clock
  logic                               l_pkt_aux_arst_n                                        ; //! Packettization auxilary reset active low
  // serial data outputs (hss_clk)
  logic                               l_hss_clk                                               ; //! High speed serializer clock
  logic                               l_hss_arst_n                                            ; //! High speed serializer clock reset active low
  // analog (PLL)
  logic                               l_pll_lock                                              ; //! PLL lock digital output
  // user (usr_mon_clk)
  logic                               l_usr_mon_clk                                           ; //! User monitoring clock
  logic                               l_usr_mon_arst_n                                        ; //! User monitoring reset active low
  // slow control internal bus (wb_clk)
  logic                               l_wb_clk                                                ; //! Wishbone bus clock
  logic                               l_wb_arst_n                                             ; //! Wishbone bus reset active low

  hssi inst_hssi(
    .arst_ni                    (       arst_ni                                               ),
  // unified or conventional interface
    .hssio_mode_i               (       hssio_mode_i                                          ),
    .uni_clk_i                  (       uni_clk_i                                             ),
    .std_clk_i                  (       std_clk_i                                             ),
    .std_cmd_i                  (       std_cmd_i                                             ),
  // adc sampling (adc_clk)
    .adc_clk_o                  (     l_adc_clk                                               ),
    .adc_arst_no                (     l_adc_arst_n                                            ),
    .adc_hs_clk_o               (     l_adc_hs_clk                                            ),
  // cmd path (cmd_clk)
    .cmd_clk_o                  (     l_cmd_clk                                               ),
    .cmd_arst_no                (     l_cmd_arst_n                                            ),
    .cmd_dat_o                  (     l_cmd_dat                                               ),
  // packet words to serialize (pkt_clk)
    .pkt_clk_o                  (     l_pkt_clk                                               ),
    .pkt_arst_no                (     l_pkt_arst_n                                            ),
    .pkt_aux_clk_o              (     l_pkt_aux_clk                                           ),
    .pkt_aux_arst_no            (     l_pkt_aux_arst_n                                        ),
  // serial data outputs (hss_clk)
    .hss_clk_o                  (     l_hss_clk                                               ),
    .hss_arst_no                (     l_hss_arst_n                                            ),
  // analog (PLL)
    .vbandgap_input_io          (       vbandgap_input_io                                     ),
    .pll_filter_io              (       pll_filter_io                                         ),
    .pll_lock_o                 (     l_pll_lock                                              ),
  // user (usr_mon_clk)
    .usr_mon_clk_o              (     l_usr_mon_clk                                           ),
    .usr_mon_arst_no            (     l_usr_mon_arst_n                                        ),
  // slow control internal bus (wb_clk)
    .wb_clk_o                   (     l_wb_clk                                                ),
    .wb_arst_no                 (     l_wb_arst_n                                             ),
  // control
    .proc_clk_en_i              (     l_proc_clk_en                                           ),
    .proc_clk_resync_request_i  (     l_proc_clk_resync_request                               ),
  // configuration
    .conf_adc_clk_divide_by_i   (     l_conf_adc_clk_divide_by                                ),
    .conf_mon_clk_divide_by_i   (     l_conf_mon_clk_divide_by                                )
  );

  // adc sampling (adc_clk)
  assign adc_clk_o              =     l_adc_clk                                               ; //! adc sampling clock
  assign adc_arst_no            =     l_adc_arst_n                                            ; //! adc sampling reset active low
  assign adc_hs_clk_o           =     l_adc_hs_clk                                            ; //! adc high speed sampling clock
  // cmd path (cmd_clk)
  assign cmd_clk_o              =     l_cmd_clk                                               ; //! Synchronous command clock
  assign cmd_arst_no            =     l_cmd_arst_n                                            ; //! Synchronous command reset active low
//assign cmd_dat_o              =     l_cmd_dat                                               ; //! Synchronous command data
  // packet words to serialize (pkt_clk)
  assign pkt_clk_o              =     l_pkt_clk                                               ; //! Packettization clock
  assign pkt_arst_no            =     l_pkt_arst_n                                            ; //! Packettization reset active low
  // serial data outputs (hss_clk)
//assign hss_clk_o              =     l_hss_clk                                               ; //! High speed serializer clock
//assign hss_arst_no            =     l_hss_arst_n                                            ; //! High speed serializer clock reset active low
  // analog (PLL)
  assign pll_lock_o             =     l_pll_lock                                              ; //! PLL lock digital output
  // user (usr_mon_clk)
  assign usr_mon_clk_o          =     l_usr_mon_clk                                           ; //! User monitoring clock
  assign usr_mon_arst_no        =     l_usr_mon_arst_n                                        ; //! User monitoring reset active low
  // slow control internal bus (wb_clk)
  assign wb_clk_o               =     l_wb_clk                                                ; //! Wishbone bus clock
  assign wb_arst_no             =     l_wb_arst_n                                             ; //! Wishbone bus reset active low

// +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// chip control

  main_ctrl inst_main_ctrl (
  // cmd path (cmd_clk)
    .cmd_clk_i                  (     l_cmd_clk                                               ),
    .cmd_arst_ni                (     l_cmd_arst_n                                            ),
    .cmd_dat_i                  (     l_cmd_dat                                               ),
    .cmd_req_bits_o             (       cmd_req_bits_o                                        ),
    .cmd_ack_bits_i             (       cmd_ack_bits_i                                        ),
  // status packet words (pkt_clk)
    .pkt_clk_i                  (     l_pkt_clk                                               ),
    .pkt_arst_ni                (     l_pkt_arst_n                                            ),
    .pkt_status_avail_o         (       pkt_status_avail_o                                    ),
    .pkt_status_rd_i            (       pkt_status_rd_i                                       ),
    .pkt_status_word_o          (       pkt_status_word_o                                     ),
  // slow control internal bus (wb_clk)
    .wb_clk_i                   (     l_wb_clk                                                ),
    .wb_arst_ni                 (     l_wb_arst_n                                             ),
    .wb_adr_o                   (       wb_adr_o                                              ),
    .wb_dat_i                   (       wb_dat_i                                              ),
    .wb_dat_o                   (       wb_dat_o                                              ),
    .wb_we_o                    (       wb_we_o                                               ),
    .wb_stb_o                   (       wb_stb_o                                              ),
    .wb_cyc_o                   (       wb_cyc_o                                              ),
    .wb_ack_i                   (       wb_ack_i                                              ),
  // slow control i2c if (wb_clk)
    .agnt_scl_i                 (       agnt_scl_i                                            ),
    .agnt_sda_i                 (       agnt_sda_i                                            ),
    .agnt_sda_o                 (       agnt_sda_o                                            ),
    .chip_id_i                  (       chip_id_i                                             ),
  // configuration registers (wb_clk)
    .conf_analog_wreg_o         (       conf_analog_wreg_o                                    ),
  //.conf_analog_rreg_i         (       conf_analog_rreg_i                                    ),
    .conf_com_core_wreg_o       (     l_conf_com_core_wreg                                    ),
    .conf_com_core_rreg_i       (     l_conf_com_core_rreg                                    ),
    .conf_ioring_wreg_o         (       conf_ioring_wreg_o                                    ),
    .conf_user_wreg_o           (       conf_user_wreg_o                                      ),
    .conf_user_rreg_i           (       conf_user_rreg_i                                      )
  );

// +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// JUST TO PLAY WITH

  assign  l_conf_adc_clk_divide_by  =   8'h01                                                 ;
  assign  l_conf_mon_clk_divide_by  =   3'h1                                                  ;
  assign  l_proc_clk_resync_request =   1'b0                                                  ;
  assign  l_proc_clk_en             =   1'b1                                                  ;
  /*
  logic [16 -1:0] l_tutu;
  always_ff @ (posedge l_wb_clk or negedge l_wb_arst_n) begin
    if(!l_wb_arst_n) begin
      l_tutu <= '0;
    end else begin
      l_tutu <= { {1'b1}, l_tutu [16-1:1] };
    end
  end
  assign  l_proc_clk_en             =   l_tutu [0]                                            ;
  */

// +++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// high speed serial outputs

  for(genvar i=0;i<C_NB_DLINK;i++) begin: gen_dlink
    hsso #(
      .C_LINK_ID                (     i                                                       )
    )
    inst_dlink_hsso(
      .pkt_clk_i                (     l_pkt_clk                                               ),
      .pkt_arst_ni              (     l_pkt_arst_n                                            ),
      .pkt_aux_clk_i            (     l_pkt_aux_clk                                           ),
      .pkt_aux_arst_ni          (     l_pkt_aux_arst_n                                        ),
      .pkt_dat_word_i           (       pkt_dat_word_i              [i]                       ),
      .pkt_dat_valid_i          (       pkt_dat_valid_i             [i]                       ),
      .hss_clk_i                (     l_hss_clk                                               ),
      .hss_arst_ni              (     l_hss_arst_n                                            ),
      .hss_dat_o                (       hss_dat_o                   [i]                       ),
      .link_protection_en_i     (       1'b0                                                  ),
      .link_idle_select_i       (       2'b00                                                 ),
      .conf_link_is_active_i    (       1'b1                                                  ),
      .conf_link_is_primary_i   (       1'b1                                                  ),
      .conf_link_scramble_en_i  (       1'b0                                                  ),
      .conf_link_rs_encode_en_i (       1'b0                                                  ),
      .conf_link_interleave_en_i(       1'b0                                                  ),
      .conf_link_status_o       (                                                             ),
      .conf_link_nb_word_o      (                                                             )
    );
  end: gen_dlink

    hsso #(
      .C_LINK_ID                (       C_NB_DLINK                                            )
    )
    inst_trigprim_hsso(
      .pkt_clk_i                (     l_pkt_clk                                               ),
      .pkt_arst_ni              (     l_pkt_arst_n                                            ),
      .pkt_aux_clk_i            (     l_pkt_aux_clk                                           ),
      .pkt_aux_arst_ni          (     l_pkt_aux_arst_n                                        ),
      .pkt_dat_word_i           (       pkt_trigprim_word_i                                   ),
      .pkt_dat_valid_i          (       pkt_trigprim_valid_i                                  ),
      .hss_clk_i                (     l_hss_clk                                               ),
      .hss_arst_ni              (     l_hss_arst_n                                            ),
      .hss_dat_o                (       hss_trigprim_o                                        ),
      .link_protection_en_i     (       1'b0                                                  ),
      .link_idle_select_i       (       2'b00                                                 ),
      .conf_link_is_active_i    (       1'b1                                                  ),
      .conf_link_is_primary_i   (       1'b1                                                  ),
      .conf_link_scramble_en_i  (       1'b0                                                  ),
      .conf_link_rs_encode_en_i (       1'b0                                                  ),
      .conf_link_interleave_en_i(       1'b0                                                  ),
      .conf_link_status_o       (                                                             ),
      .conf_link_nb_word_o      (                                                             )
    );

endmodule: com_core

// turn implicit nets on again to avoid side effects
`default_nettype wire
