//////////////////////////////////////////////////////////////////////////////
/// @file <FILE>
/// @brief salsa2 package
/// @date <COMMITTERDATE>
/// @author Christophe Flouzat  <christophe.flouzat@cea.fr>
/// @par company CEA/DRF/IRFU/DEDIP
//////////////////////////////////////////////////////////////////////////////
/// @par SPDX-FileCopyrightText: (c) 2024 CEA-Irfu <https://irfu.cea.fr>
/// @par SPDX-License-Identifier: CERN-OHL-W-2.0+
//////////////////////////////////////////////////////////////////////////////
/// @par git-tag <COMMITHASH>
/// @par git-branch main
/// @history <CHANGELOG:--reverse:-1:%an : %ai : %s>
//////////////////////////////////////////////////////////////////////////////

package salsa2_pkg;

// slow control
parameter int             C_CHIP_ID_W             = 3 ; //! Number of bits for chip id
parameter bit   [7  -1:0] C_SC_BASE_ADDR          = 7'h50 ; //! base address of the i2c device
parameter bit   [7  -1:0] C_SC_BCAST_ADDR         = 7'h70 ; //! broadcast address (any salsa chip is listening to this address)

// adc channels
parameter int             C_NB_CHAN               = 32 ; //! Total number of channel inputs
parameter int             C_ADC_W                 = 12 ; //! ADC digital output width

// commands
parameter int             C_HSSIO_MODE_W          = 2 ; //! Number of bits to set communication mode
   parameter bit [2 -1:0] C_HSSIO_MODE_CERN_STD  = 2'd0 ; //! CERN mode using conventional interface
   parameter bit [2 -1:0] C_HSSIO_MODE_CERN_UNI  = 2'd1 ; //! CERN mode using unified interface
   parameter bit [2 -1:0] C_HSSIO_MODE_EIC_STD  = 2'd2 ; //! EIC mode using conventional interface
   parameter bit [2 -1:0] C_HSSIO_MODE_EIC_UNI  = 2'd3 ; //! EIC mode using unified interface

parameter int             C_CMD_SYNC_W            = 5     ; //! width of fast commands
parameter int             C_TRIG_CNT_W            = 26    ; //! trigger count width
parameter int             C_CMD_CLK_CNT_W         = 26    ; //! cmd clock width

// packet
parameter int             C_NB_DLINK              = 4 ; //! Number of high speed digital outputs available on chip
parameter int             C_PKT_DAT_W             = 32 ; //! number of bits of a packet word (payload)
parameter int             C_PKT_SDAT_W            = 40 ; //! number of bits for the serializer

// user
parameter int             C_NB_GPIO_D             = 8 ; //! Number of user digital gpio
parameter int             C_NB_GPIO_A             = 4 ; //! Number of user analog gpio
parameter int             C_USR_MON_W             = 16    ; //! monitoring data width

// wishbone
parameter int             C_WB_ADR_W              = 16 ; //! address width of the slow control wishbone bus
parameter int             C_WB_DAT_W              = 8 ; //! data width of the slow control wishbone bus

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

// test
parameter int             C_NB_BLOCK              = 4     ; //! number of blocks to control
parameter int             C_NB_DBG_D              = 10 ; //! Number of digital debug outputs
parameter int             C_NB_DBG_A              = 2 ; //! Number of analog debug outputs
parameter int             C_NB_DBG_DIFF           = 2 ; //! Number of high speed differential digital debug outputs

// internal parameters

endpackage : salsa2_pkg
