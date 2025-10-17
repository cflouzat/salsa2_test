//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief main_ctrl package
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

package main_ctrl_pkg;

// signal width
parameter int             C_CHIP_ID_W             = 3 ; //! Number of bits for chip id

// slow control
parameter bit   [7  -1:0] C_SC_BASE_ADDR          = 7'h50 ; //! base address of the i2c device
parameter bit   [7  -1:0] C_SC_BCAST_ADDR         = 7'h70 ; //! broadcast address (any salsa chip is listening to this address)

// packet
parameter int             C_PKT_DAT_W             = 32 ; //! number of bits of a packet word (payload)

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

// reset values for main_ctrl registers
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_0 = { {8'h53} }; //! ASCII chip char [0] "S"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_1 = { {8'h61} }; //! ASCII chip char [1] "a"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_2 = { {8'h4c} }; //! ASCII chip char [2] "L"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_3 = { {8'h53} }; //! ASCII chip char [3] "S"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_4 = { {8'h61} }; //! ASCII chip char [4] "a"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_5 = { {8'h33} }; //! ASCII chip char [5] "3"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_6 = { {8'h32} }; //! ASCII chip char [6] "2"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_7 = { {8'h76} }; //! ASCII chip char [7] "v"
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_CHAR_ID_8 = { {8'h30} }; //! ASCII chip char [8] major version
parameter bit   [8  -1:0] C_CONF_RESET_VALUE_I2C_TEST = { {8'h0} }; //! user read write register to test i2c read/write

// internal parameters
parameter int             C_PKT_FIFO_DEPTH          = 64    ; //! packetizing FIFO depth

endpackage : main_ctrl_pkg
