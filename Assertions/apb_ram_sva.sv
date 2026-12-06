// APB3 protocol and RAM address-response assertions.
module apb_ram_sva #(
  parameter int unsigned DEPTH = 32
) (
  input logic        PCLK,
  input logic        PRESETn,
  input logic        PSEL,
  input logic        PENABLE,
  input logic        PWRITE,
  input logic [31:0] PADDR,
  input logic [31:0] PWDATA,
  input logic        PREADY,
  input logic        PSLVERR
);

  logic addr_valid;
  assign addr_valid = (PADDR[1:0] == 2'b00) && (PADDR < (DEPTH * 4));

  ap_penable_requires_psel:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      PENABLE |-> PSEL)
    else $error("APB: PENABLE asserted while PSEL is low");

  ap_setup_followed_by_access:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && !PENABLE) |=> (PSEL && PENABLE))
    else $error("APB: SETUP was not followed by ACCESS");

  ap_setup_controls_stable:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && !PENABLE)
      |=> (PSEL && PENABLE && $stable({PADDR, PWRITE, PWDATA})))
    else $error("APB: Address/control/data changed between SETUP and ACCESS");

  ap_address_control_stable_in_wait:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && PENABLE && !PREADY)
      |=> (PSEL && PENABLE && $stable({PADDR, PWRITE})))
    else $error("APB: Address or direction changed during a wait state");

  ap_write_data_stable_in_wait:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && PENABLE && PWRITE && !PREADY)
      |=> (PSEL && PENABLE && PWRITE && $stable(PWDATA)))
    else $error("APB: PWDATA changed during a write wait state");

  ap_ready_only_in_access:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      PREADY |-> (PSEL && PENABLE))
    else $error("APB: PREADY asserted outside ACCESS");

  ap_error_only_on_completed_access:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      PSLVERR |-> (PSEL && PENABLE && PREADY))
    else $error("APB: PSLVERR asserted before transfer completion");

  ap_valid_address_no_error:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && PENABLE && PREADY && addr_valid) |-> !PSLVERR)
    else $error("APB: Valid RAM address returned PSLVERR");

  ap_invalid_address_error:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && PENABLE && PREADY && !addr_valid) |-> PSLVERR)
    else $error("APB: Invalid RAM address did not return PSLVERR");

  ap_enable_drops_after_completion:
    assert property (@(posedge PCLK) disable iff (!PRESETn)
      (PSEL && PENABLE && PREADY) |=> !PENABLE)
    else $error("APB: PENABLE did not drop after transfer completion");

  ap_responses_inactive_during_reset:
    assert property (@(posedge PCLK)
      !PRESETn |-> (!PREADY && !PSLVERR))
    else $error("APB: PREADY/PSLVERR must be low during reset");

endmodule
