//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief com_core package
/// @date Thu Aug 21 17:35:25 2025 +0200
/// @author Christophe Flouzat  <christophe.flouzat@cea.fr>
/// @par company CEA/DRF/IRFU/DEDIP
//////////////////////////////////////////////////////////////////////////////
/// @par SPDX-FileCopyrightText: (c) 2024 CEA-Irfu <https://irfu.cea.fr>
/// @par SPDX-License-Identifier: CERN-OHL-W-2.0+
//////////////////////////////////////////////////////////////////////////////
/// @par git-tag 4a99f6d5981f0288638f57fd47074cc8382cca1a
/// @par git-branch main
/// @history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

package com_core_pkg;

// signal width
parameter int             C_HSSIO_MODE_W          = 2 ; //! Number of bits to set communication mode
   parameter bit [2 -1:0] C_HSSIO_MODE_CERN_STD  = 2'd0 ; //! CERN mode using conventional interface
   parameter bit [2 -1:0] C_HSSIO_MODE_CERN_UNI  = 2'd1 ; //! CERN mode using unified interface
   parameter bit [2 -1:0] C_HSSIO_MODE_EIC_STD  = 2'd2 ; //! EIC mode using conventional interface
   parameter bit [2 -1:0] C_HSSIO_MODE_EIC_UNI  = 2'd3 ; //! EIC mode using unified interface

parameter int             C_NB_DLINK              = 4 ; //! Number of high speed digital outputs available on chip
parameter int             C_CHIP_ID_W             = 3 ; //! Number of bits for chip id

// slow control
parameter bit   [7  -1:0] C_SC_BASE_ADDR          = 7'h50 ; //! base address of the i2c device
parameter bit   [7  -1:0] C_SC_BCAST_ADDR         = 7'h70 ; //! broadcast address (any salsa chip is listening to this address)

// packet
parameter int             C_PKT_DAT_W             = 32 ; //! number of bits of a packet word (payload)
parameter int             C_PKT_SDAT_W            = 40 ; //! number of bits for the serializer

// hsso
parameter int             C_LINK_WORD_COUNT_W     = 48 ; //! number of bits for word counter

// commands
parameter int             C_CMD_SYNC_W            = 5     ; //! width of fast commands

// wishbone
parameter int             C_WB_ADR_W              = 16 ; //! address width of the slow control wishbone bus
parameter int             C_WB_DAT_W              = 8 ; //! data width of the slow control wishbone bus

// test
parameter int             C_NB_BLOCK              = 4     ; //! number of blocks to control
parameter int             C_NB_DBG_D              = 10 ; //! Number of digital debug outputs

// config registers
parameter int             C_CONF_MAIN_CTRL_PAGE = 0 ; // Page number for main_ctrl in slow control register map
parameter int             C_CONF_ANALOG_PAGE = 1 ; // Page number for analog in slow control register map
parameter int             C_CONF_DSP_PAGE = 2 ; // Page number for dsp in slow control register map
parameter int             C_CONF_IORING_PAGE = 3 ; // Page number for ioring in slow control register map
parameter int             C_CONF_COM_CORE_PAGE = 4 ; // Page number for com_core in slow control register map
parameter int             C_CONF_USER_PAGE = 5 ; // Page number for user in slow control register map

parameter int             C_CONF_MAIN_CTRL_NB_REG   = 10 ; //! total nb conf regs for the main_ctrl
parameter int             C_CONF_MAIN_CTRL_NB_WREG  = 1 ; //! nb conf writeable regs for main_ctrl

parameter int             C_CONF_IORING_NB_REG   = 16 ; //! total nb conf regs for the ioring
parameter int             C_CONF_IORING_NB_WREG  = 16 ; //! nb conf writeable regs for ioring

parameter int             C_CONF_ANALOG_NB_REG   = 47 ; //! total nb conf regs for the analog
parameter int             C_CONF_ANALOG_NB_WREG  = 47 ; //! nb conf writeable regs for analog

parameter int             C_CONF_USER_NB_REG   = 4 ; //! total nb conf regs for the user
parameter int             C_CONF_USER_NB_WREG  = 1 ; //! nb conf writeable regs for user
parameter int             C_CONF_USER_NB_RREG  = 3 ; //! nb conf readable regs for user

parameter int             C_CONF_COM_CORE_NB_REG   = 14 ; //! total nb conf regs for the com_core
parameter int             C_CONF_COM_CORE_NB_WREG  = 13 ; //! nb conf writeable regs for com_core
parameter int             C_CONF_COM_CORE_NB_RREG  = 1 ; //! nb conf readable regs for com_core

// reset values for com_core registers
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_1 = { {1'b1},{<<1{3'h5}},{<<1{2'h1}},{<<1{2'h1}} }; //! Pll configuration 1
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_2 = { {<<1{4'h1}},{<<1{3'h2}},{1'b1} }; //! Pll configuration 2
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_3 = { {<<1{3'h6}},{1'b0},{1'b1},{1'b0},{1'b1},{1'b1} }; //! Pll configuration 3
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_4 = { {1'h0},{<<1{7'h1}} }; //! Pll configuration 4
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_5 = { {1'b0},{1'b0},{<<1{3'h2}},{1'b1},{<<1{2'h2}} }; //! Pll configuration 5
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_6 = { {1'b0},{1'b1},{<<1{3'h6}},{<<1{3'h2}} }; //! Pll configuration 6
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_PLL_7 = { {<<1{4'h2}},{<<1{2'h2}},{1'b1},{1'b0} }; //! Pll configuration 7
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_LOCK = { {5'h0},{<<1{2'h2}},{1'b1} }; //! lock parameters
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_ADCCLOCK_1 = { {8'hff} }; //! ADC clock configuration 1
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_ADCCLOCK_2 = { {2'h0},{1'b0},{1'b1},{1'b0},{3'h3} }; //! ADC clock configuration 2
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_ADCCLOCK_3 = { {8'h30} }; //! ADC clock configuration 3
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_ADCCLOCK_4 = { {8'ha} }; //! ADC clock configuration 4
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_ADCCLOCK_5 = { {8'h3} }; //! ADC clock configuration 5

// internal parameters

endpackage : com_core_pkg
