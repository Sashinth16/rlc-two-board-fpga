# 100MHz Main Clock
set_property -dict { PACKAGE_PIN G4    IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -period 10.000 -name clk [get_ports clk]

#### ADC Clock
#set_property -dict { PACKAGE_PIN H14    IOSTANDARD LVCMOS33 } [get_ports { f_adc }];

#### DAC Clock
set_property -dict { PACKAGE_PIN N10    IOSTANDARD LVCMOS33 } [get_ports { dac_clk }];
#set_property -dict { PACKAGE_PIN N1    IOSTANDARD LVCMOS33 } [get_ports { f_dac }];
#set_property -dict { PACKAGE_PIN M2    IOSTANDARD LVCMOS33 } [get_ports { f_dac3 }];

#####################################################################################
#####################################################################################
################################    MUX1  ############################################
# |          Select      |    Signal   |
# |_________________|_______________|                    |
# |     S1  |     S0  |    Signal   |
# |_________________|_______________|                    |
# |        0        |       0       |   A0   |
# |        0        |       1       |   A1   |
# |        1        |       0       |   A2   |
# |        1        |       1       |   A3   |
# |_________________|_______________|____________________|


################################    MUX1  ############################################
# |          Select      |    Signal   |
# |_________________|_______________|                    |
# |     S3  |     S2  |    Signal   |
# |_________________|_______________|                    |
# |        0        |       0       |   A4   |
# |        0        |       1       |   A5   |
# |        1        |       0       |   A6   |
# |        1        |       1       |   A7   |
# |_________________|_______________|____________________|


#####################################################################################
#####################################################################################
################################    MUX  ############################################
#set_property -dict { PACKAGE_PIN E12   IOSTANDARD LVCMOS33 } [get_ports { S[3] }];
#set_property -dict { PACKAGE_PIN F11   IOSTANDARD LVCMOS33 } [get_ports { S[2] }];
#set_property -dict { PACKAGE_PIN C12   IOSTANDARD LVCMOS33 } [get_ports { S[1] }];
#set_property -dict { PACKAGE_PIN E11   IOSTANDARD LVCMOS33 } [get_ports { S[0] }];



#####################################################################################
#####################################################################################
################################    ADC  ############################################
#### ADC 1 constraints
#set_property -dict { PACKAGE_PIN A13   IOSTANDARD LVCMOS33 } [get_ports { adc_data[9] }];
#set_property -dict { PACKAGE_PIN B13   IOSTANDARD LVCMOS33 } [get_ports { adc_data[8] }];
#set_property -dict { PACKAGE_PIN B14   IOSTANDARD LVCMOS33 } [get_ports { adc_data[7] }];
#set_property -dict { PACKAGE_PIN C14   IOSTANDARD LVCMOS33 } [get_ports { adc_data[6] }];
#set_property -dict { PACKAGE_PIN D13   IOSTANDARD LVCMOS33 } [get_ports { adc_data[5] }];
#set_property -dict { PACKAGE_PIN D14   IOSTANDARD LVCMOS33 } [get_ports { adc_data[4] }];
#set_property -dict { PACKAGE_PIN E13   IOSTANDARD LVCMOS33 } [get_ports { adc_data[3] }];
#set_property -dict { PACKAGE_PIN F14   IOSTANDARD LVCMOS33 } [get_ports { adc_data[2] }];
#set_property -dict { PACKAGE_PIN F13   IOSTANDARD LVCMOS33 } [get_ports { adc_data[1] }];
#set_property -dict { PACKAGE_PIN G14   IOSTANDARD LVCMOS33 } [get_ports { adc_data[0] }];

### ADC 2 constraints
#set_property -dict { PACKAGE_PIN A2  IOSTANDARD LVCMOS33 } [get_ports { adc_data2[9] }];
#set_property -dict { PACKAGE_PIN B3  IOSTANDARD LVCMOS33 } [get_ports { adc_data2[8] }];
#set_property -dict { PACKAGE_PIN A3  IOSTANDARD LVCMOS33 } [get_ports { adc_data2[7] }];
#set_property -dict { PACKAGE_PIN A4   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[6] }];
#set_property -dict { PACKAGE_PIN B5   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[5] }];
#set_property -dict { PACKAGE_PIN A5   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[4] }];
#set_property -dict { PACKAGE_PIN B6   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[3] }];
#set_property -dict { PACKAGE_PIN B10   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[2] }];
#set_property -dict { PACKAGE_PIN A10   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[1] }];
#set_property -dict { PACKAGE_PIN A12   IOSTANDARD LVCMOS33 } [get_ports { adc_data2[0] }];

####################################################################################
####################################################################################
###############################    DAC  ############################################
### DAC 1 constraints
set_property -dict { PACKAGE_PIN H13 IOSTANDARD LVCMOS33 } [get_ports { Vo[11] }];
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } [get_ports { Vo[10] }];
set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 } [get_ports { Vo[9] }];
set_property -dict { PACKAGE_PIN L14 IOSTANDARD LVCMOS33 } [get_ports { Vo[8] }];
set_property -dict { PACKAGE_PIN L13 IOSTANDARD LVCMOS33 } [get_ports { Vo[7] }];
set_property -dict { PACKAGE_PIN M14 IOSTANDARD LVCMOS33 } [get_ports { Vo[6] }];
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 } [get_ports { Vo[5] }];
set_property -dict { PACKAGE_PIN N14 IOSTANDARD LVCMOS33 } [get_ports { Vo[4] }];
set_property -dict { PACKAGE_PIN P13 IOSTANDARD LVCMOS33 } [get_ports { Vo[3] }];
set_property -dict { PACKAGE_PIN P12 IOSTANDARD LVCMOS33 } [get_ports { Vo[2] }];
set_property -dict { PACKAGE_PIN N11 IOSTANDARD LVCMOS33 } [get_ports { Vo[1] }];
set_property -dict { PACKAGE_PIN P11 IOSTANDARD LVCMOS33 } [get_ports { Vo[0] }];

#### DAC 2 constraints
#set_property -dict { PACKAGE_PIN J11 IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[11] }];
#set_property -dict { PACKAGE_PIN K12   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[10] }];
#set_property -dict { PACKAGE_PIN L12   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[9] }];
#set_property -dict { PACKAGE_PIN M12   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[8] }];
#set_property -dict { PACKAGE_PIN M11 IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[7] }];
#set_property -dict { PACKAGE_PIN K11   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[6] }];
#set_property -dict { PACKAGE_PIN M10   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[5] }];
#set_property -dict { PACKAGE_PIN P5   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[4] }];
#set_property -dict { PACKAGE_PIN P4   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[3] }];
#set_property -dict { PACKAGE_PIN N4   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[2] }];
#set_property -dict { PACKAGE_PIN P3   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[1] }];
#set_property -dict { PACKAGE_PIN P2   IOSTANDARD LVCMOS33 } [get_ports { I_ref_dac[0] }];

#### DAC 3 constraints
#set_property -dict { PACKAGE_PIN J2 IOSTANDARD LVCMOS33 } [get_ports { dac_data3[11] }];
#set_property -dict { PACKAGE_PIN H1 IOSTANDARD LVCMOS33 } [get_ports { dac_data3[10] }];
#set_property -dict { PACKAGE_PIN H2 IOSTANDARD LVCMOS33 } [get_ports { dac_data3[9] }];
#set_property -dict { PACKAGE_PIN F2  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[8] }];
#set_property -dict { PACKAGE_PIN F1  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[7] }];
#set_property -dict { PACKAGE_PIN E2  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[6] }];
#set_property -dict { PACKAGE_PIN G1  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[5] }];
#set_property -dict { PACKAGE_PIN D1  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[4] }];
#set_property -dict { PACKAGE_PIN D2  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[3] }];
#set_property -dict { PACKAGE_PIN C1  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[2] }];
#set_property -dict { PACKAGE_PIN B1  IOSTANDARD LVCMOS33 } [get_ports { dac_data3[1] }];
#set_property -dict { PACKAGE_PIN B2  IOSTANDARD LVCMOS33 } [get_ports { comp_out }];

#####################################################################################
#####################################################################################
################################    Comparator  #######################################
##set_property -dict { PACKAGE_PIN G11 IOSTANDARD LVCMOS33 } [get_ports { comp_in }];
#set_property -dict { PACKAGE_PIN H11   IOSTANDARD LVCMOS33 } [get_ports { comp_in }];
##set_property -dict { PACKAGE_PIN H4   IOSTANDARD LVCMOS33 } [get_ports { comp3 }];


####################################################################################
####################################################################################
###############################    Switches  ##########################################
set_property -dict { PACKAGE_PIN M1   IOSTANDARD LVCMOS33 } [get_ports { closed_loop_switch }];  #SW1
#set_property -dict { PACKAGE_PIN L2   IOSTANDARD LVCMOS33 } [get_ports { load_transient_switch }];  #SW2
#set_property -dict { PACKAGE_PIN L1   IOSTANDARD LVCMOS33 } [get_ports { ref_transient_switch }];  #SW3
##set_property -dict { PACKAGE_PIN J1   IOSTANDARD LVCMOS33 } [get_ports { switch6 }];  #SW4
#set_property -dict { PACKAGE_PIN K3   IOSTANDARD LVCMOS33 } [get_ports { switch6 }];  #SW5



### Gate Signal constraints
#Phase-1
#set_property -dict { PACKAGE_PIN D3  IOSTANDARD LVCMOS33 } [get_ports { EN1 }];    #G0
#set_property -dict { PACKAGE_PIN C3  IOSTANDARD LVCMOS33 } [get_ports { FCCM1 }];    #G1
set_property -dict { PACKAGE_PIN J12 IOSTANDARD LVCMOS33 } [get_ports { Q1 }];   #G13    //Phase-1 Gate Pulse

##Phase-2
#set_property -dict { PACKAGE_PIN C4  IOSTANDARD LVCMOS33 } [get_ports { EN2 }];    #G2
#set_property -dict { PACKAGE_PIN D4  IOSTANDARD LVCMOS33 } [get_ports { FCCM2 }];    #G3
#set_property -dict { PACKAGE_PIN J4  IOSTANDARD LVCMOS33 } [get_ports { Q2 }];   #G14   //Phase-2 Gate Pulse

#Phase-3
#set_property -dict { PACKAGE_PIN C5  IOSTANDARD LVCMOS33 } [get_ports { EN1 }];    #G4
#set_property -dict { PACKAGE_PIN E4  IOSTANDARD LVCMOS33 } [get_ports { FCCM1 }];    #G5
#set_property -dict { PACKAGE_PIN L3  IOSTANDARD LVCMOS33 } [get_ports { Q1 }];   #G15   //Phase-3 Gate Pulse

#Phase-4
#set_property -dict { PACKAGE_PIN D12 IOSTANDARD LVCMOS33 } [get_ports { EN2 }];    #G6
#set_property -dict { PACKAGE_PIN F12 IOSTANDARD LVCMOS33 } [get_ports { FCCM2 }];    #G7
#set_property -dict { PACKAGE_PIN K4  IOSTANDARD LVCMOS33 } [get_ports { Q2 }];   #G16   //Phase-4 Gate Pulse

#set_property -dict { PACKAGE_PIN F3  IOSTANDARD LVCMOS33 } [get_ports { G[8] }];    #G8
#set_property -dict { PACKAGE_PIN H3  IOSTANDARD LVCMOS33 } [get_ports { f_window }];    #G9
#set_property -dict { PACKAGE_PIN F4  IOSTANDARD LVCMOS33 } [get_ports { G[10] }];   #G10
#set_property -dict { PACKAGE_PIN H12 IOSTANDARD LVCMOS33 } [get_ports { G[11] }];   #G11
##set_property -dict { PACKAGE_PIN J3  IOSTANDARD LVCMOS33 } [get_ports { G[12] }];   #G12
#set_property -dict { PACKAGE_PIN L5  IOSTANDARD LVCMOS33 } [get_ports { f_tran }];   #G17
#set_property -dict { PACKAGE_PIN P10 IOSTANDARD LVCMOS33 } [get_ports { G[18] }];   #G18
#set_property -dict { PACKAGE_PIN M4  IOSTANDARD LVCMOS33 } [get_ports { DCM_EN }];   #G19
#set_property -dict { PACKAGE_PIN M5  IOSTANDARD LVCMOS33 } [get_ports { G[20] }];   #G20
#set_property -dict { PACKAGE_PIN M3  IOSTANDARD LVCMOS33 } [get_ports { G[21] }];   #G21