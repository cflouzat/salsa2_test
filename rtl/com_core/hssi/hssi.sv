//////////////////////////////////////////////////////////////////////////////
//! @file <FILE>
//! @date Tue Sep 16 15:25:11 2025 +0200
//! @author Christophe Flouzat   <christophe.flouzat@cea.fr>
//! @copyright company CEA/DRF/IRFU/DEDIP <https://cea.fr>
//! @copyright CERN-OHL-W-2.0+ (c) 2025 CEA-Irfu <https://irfu.cea.fr>
//////////////////////////////////////////////////////////////////////////////
//! @version git-tag b4e5bbee8fccfde6369dfcfa2693d2e039ebd622, git-branch main
/// history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

`default_nettype none // turn off implicit nets to discover typos in signal names

// =============================================================================
//! @brief high speed serial input of the salsa2 chip
module hssi
import com_core_pkg::*;
(
  input   wire                          arst_ni                                             , //! AAsynchronous reset input active low
  // unified or conventional interface
  input   wire  [C_HSSIO_MODE_W -1:0]   hssio_mode_i                                        , //! High speed command mode selection
  input   wire                          uni_clk_i                                           , //! Unified cmd/clk input
  input   wire                          std_clk_i                                           , //! Standard serial command clock input
  input   wire                          std_cmd_i                                           , //! Standard serial command input, synchronous with std_clk
  // adc sampling (adc_clk)
  output  logic                         adc_clk_o                                           , //! adc sampling clock
  output  logic                         adc_arst_no                                         , //! adc sampling clock reset active low
  output  logic                         adc_hs_clk_o                                        , //! adc high speed sampling clock
  // cmd path (cmd_clk)
  output  logic                         cmd_clk_o                                           , //! Synchronous command clock
  output  logic                         cmd_arst_no                                         , //! Asynchronous command reset active low
  output  logic [C_CMD_SYNC_W   -1:0]   cmd_dat_o                                           , //! Synchronous command data
  // packet words to serialize (pkt_clk)
  output  logic                         pkt_clk_o                                           , //! Packettization clock
  output  logic                         pkt_arst_no                                         , //! Packettization reset active low
  output  logic                         pkt_aux_clk_o                                       , //! Packettization auxiliary clock
  output  logic                         pkt_aux_arst_no                                     , //! Packettization auxiliary reset active low
  // serial data outputs (hss_clk)
  output  logic                         hss_clk_o                                           , //! High Speed serializer clock
  output  logic                         hss_arst_no                                         , //! High Speed serializer reset active low
  // analog (PLL)
  inout   wire                          vbandgap_input_io                                   , //! Bandgap voltage input node
  inout   wire                          pll_filter_io                                       , //! PLL filter analog node output
  output  logic                         pll_lock_o                                          , //! PLL lock digital output
  // user (usr_mon_clk)
  output  logic                        usr_mon_clk_o                                       , //! User monitoring clock
  output  logic                         usr_mon_arst_no                                     , //! User monitoring reset active low
  // slow control internal bus (wb_clk)
  output  logic                         wb_clk_o                                            , //! Wishbone bus clock
  output  logic                         wb_arst_no                                          , //! Wishbone bus reset active low
  // control
  input   wire                          proc_clk_en_i                                       , //! Enable Processing clock
  input   wire                          proc_clk_resync_request_i                           , //! Start a Resynchronization procedure
  // configuration
  input   wire  [8              -1:0]   conf_adc_clk_divide_by_i                            , //! division ratio for the adc sampling clock (800/16/N)
  input   wire  [3              -1:0]   conf_mon_clk_divide_by_i                              //! division ratio for the monitor clock (800/64/2^N)
);


endmodule: hssi

// turn implicit nets on again to avoid side effects
`default_nettype wire
