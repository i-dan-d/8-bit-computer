`ifndef TIMING_CFG_VH
`define TIMING_CFG_VH
`ifdef TIMING_MAX
  `define LS173_TIMING_OVERRIDES \
    .T_PLH(25), .T_PHL(30), \
    .T_CP_Q_PLH(25), .T_CP_Q_PHL(30), \
    .T_CLR_Q_PHL(35), .T_PZH(23), .T_PZL(27), \
    .T_PHZ(20), .T_PLZ(17)


  `define LS245_TIMING_OVERRIDES \
    .T_PLH(12), .T_PHL(12), \
    .T_PLZ(25), .T_PZH(40), .T_PHZ(28), .T_PZL(40)
`elsif TIMING_TYP
  `define LS173_TIMING_OVERRIDES \
    .T_PLH(17), .T_PHL(22), \
    .T_CP_Q_PLH(17), .T_CP_Q_PHL(22), \
    .T_CLR_Q_PHL(26), .T_PZH(15), .T_PZL(18), \
    .T_PHZ(11), .T_PLZ(11)

  `define LS245_TIMING_OVERRIDES \
    .T_PLH(8), .T_PHL(8), \
    .T_PLZ(15), .T_PZH(25), .T_PHZ(15), .T_PZL(27)
`else                      // mặc định: zero-delay
  `define LS173_TIMING_OVERRIDES \
    .T_PLH(0), .T_PHL(0), \
    .T_CP_Q_PLH(0), .T_CP_Q_PHL(0), \
    .T_CLR_Q_PHL(0), .T_PZH(0), .T_PZL(0), \
    .T_PHZ(0), .T_PLZ(0)
    
  `define LS245_TIMING_OVERRIDES \
    .T_PLH(0), .T_PHL(0), \
    .T_PLZ(0), .T_PZH(0), .T_PHZ(0), .T_PZL(0)
`endif
`endif