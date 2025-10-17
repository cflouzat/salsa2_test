//
//////////////////////////////////////////////////////////////////////////////
//! @file <FILE>
//! @date <COMMITTERDATE>
//! @author Christophe Flouzat   <christophe.flouzat@cea.fr>
//! @copyright company CEA/DRF/IRFU/DEDIP <https://cea.fr>
//! @copyright CERN-OHL-W-2.0+ (c) 2025 CEA-Irfu <https://irfu.cea.fr>
//////////////////////////////////////////////////////////////////////////////
//! @version git-tag <COMMITHASH>, git-branch <BRANCH>
/// history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

`default_nettype none // turn off implicit nets to discover typos in signal names

// =============================================================================
//! @brief high speed serial output of the SALSA chip
module hsso
import com_core_pkg::*;
#(
  parameter bit [3                  -1:0]   C_LINK_ID                  = 3'h0                     //! link number
)
(
// packet words to serialize (pkt_clk_o)
  input   wire                              pkt_clk_i                                           , //! Packettization clock
  input   wire                              pkt_arst_ni                                         , //! Asynchronous reset on Pakettization clock (active low)
  input   wire  [C_PKT_DAT_W        -1:0]   pkt_dat_word_i                                      , //! Data words to serialize out
  input   wire                              pkt_dat_valid_i                                     , //! ==1 for valid data words
  input   wire                              pkt_aux_clk_i                                       , //! Packettization auxiliary clock
  input   wire                              pkt_aux_arst_ni                                     , //! Asynchronous reset on Auxiliary Pakettization clock (active low)
// serial data output (hss_clk_o)
  input   wire                              hss_clk_i                                           , //! High speed serializer clock
  input   wire                              hss_arst_ni                                         , //! Asynchronous reset on High Speed serializer clock (active low)
  output  logic                             hss_dat_o                                           , //! High speed serial digital output
// control
  input   wire                              link_protection_en_i                                , //! Enable scrambling, RS encoding and interleaving when ==1
  input   wire  [2                  -1:0]   link_idle_select_i                                  , //! Select idle word : 00-InvIdle, 01-Idle, 1x - bit aligne pattern
// configuration
  input   wire                              conf_link_is_active_i                               , //! activate link when ==1
  input   wire                              conf_link_is_primary_i                              , //! set as primary link when ==1
  input   wire                              conf_link_scramble_en_i                             , //! enable scrambling
  input   wire                              conf_link_rs_encode_en_i                            , //! enable Reed-Solomon encoding
  input   wire                              conf_link_interleave_en_i                           , //! enable bit interleaving
// status
  output  logic [5                  -1:0]   conf_link_status_o                                  , //! current link state
  output  logic [C_LINK_WORD_COUNT_W-1:0]   conf_link_nb_word_o                                   //! number of words sent
);


endmodule: hsso

// turn implicit nets on again to avoid side effects
`default_nettype wire

