#!/bin/bash
# Copies the RTL to a temporary folder, plants one bug at a time and checks that
# the testbench fails. Usage: make bugs   (your RTL is never touched)
# ONLY="elevator" bash tools/bug_injection.sh   runs only the bugs with that text
cd "$(dirname "$0")/.." || exit 1
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
bug() {   # number | testbench | description | file | original text | broken text
    local p="$W/$1" r; mkdir -p "$p"; cp rtl/*.v "$p/"
    python3 - "$p/$4" "$5" "$6" <<'P' || { echo "PATTERN NOT FOUND: $3" > "$p/res"; return; }
import sys
p, a, b = sys.argv[1:]
s = open(p).read()
if s.count(a) != 1: sys.exit(1)
open(p, "w").write(s.replace(a, b))
P
    iverilog -g2012 -s "$2" -o "$p/t.vvp" "$p"/*.v "tb/$2.v" 2> "$p/cerr" || { echo "DOES NOT COMPILE: $3" > "$p/res"; return; }
    r=$(timeout 300 vvp -n "$p/t.vvp" +stop 2>&1); [ $? = 124 ] && r="ERROR simulation hangs"
    if grep -q "^PASSED" <<< "$r"; then echo "MISSED  $3" > "$p/res"; return; fi
    r=$(grep -m1 "ERROR" <<< "$r")
    if [ -z "$r" ]; then echo "NOT RUN PROPERLY: $3"; else
        printf 'CAUGHT  %-66s | %s\n' "$3" "$(sed 's/^ *ERROR *//; s/N=[0-9]* //; s/t=[0-9]*: *//; s/ (.*//' <<< "$r")"; fi > "$p/res"
}
n=0
b() { [[ "$2" == *"$ONLY"* ]] || return; n=$((n + 1)); bug "$(printf %02d $n)" "$@" & while [ "$(jobs -r | wc -l)" -ge "$(nproc)" ]; do wait -n; done; }
T=traffic_light.v; M=conflict_monitor.v; X=traffic_top.v; V=vending_machine.v; E=elevator_ctrl.v
b tb_traffic "traffic: yellow one tick short"                    $T "MAIN_Y: if (cnt >= T_YELLOW[TW-1:0] - 1'b1)" "MAIN_Y: if (cnt >= T_YELLOW[TW-1:0] - 2'd2)"
b tb_traffic "traffic: no all-red after side yellow"             $T "SIDE_Y: if (cnt >= T_YELLOW[TW-1:0] - 1'b1) next = ALLRED;" "SIDE_Y: if (cnt >= T_YELLOW[TW-1:0] - 1'b1) next = MAIN_G;"
b tb_traffic "traffic: timer not cleared on a state change"      $T "if (next != state)     cnt <= 0;" "if (next == ALLRED)     cnt <= 0;"
b tb_traffic "traffic: emergency cuts the clearing time of pedestrians" $T "if (cnt >= T_CLEAR[TW-1:0] - 1'b1)" "if (cnt >= T_CLEAR[TW-1:0] - 1'b1 || emg_main)"
b tb_traffic "traffic: car on the side road is not remembered"   $T "wire waiting   = side_req || ped_req;" "wire waiting   = car_side || ped_req;"
b tb_traffic "traffic: request cleared when its phase ends"      $T "if (tick && next == WALK)                      ped_req" "if (tick && state == CLEAR)                    ped_req"
b tb_traffic "traffic: no maximum for main green"                $T "(!car_main || main_max)" "(!car_main)"
b tb_traffic "traffic: side road before pedestrians"             $T "last != L_SIDE)  begin next = SIDE_G" "last == L_SIDE)  begin next = SIDE_G"
b tb_traffic "traffic: both emergencies give green to the side road" $T "if      (emg_main)  " "if      (emg_main && !emg_side)  "
b tb_traffic "traffic: flashing out of phase by a missing blink" $T "blink <= !blink;" "blink <= blink ^ (state == FLASH);"
b tb_traffic "traffic: 'last' not updated after the pedestrians" $T "last_n = L_PED;" "last_n = L_MAIN;"
b tb_traffic "monitor: does not look at the pedestrians"         $M "|| (walk_i && (go_m || go_s))" ""
b tb_traffic "monitor: fault not remembered"                     $M "if (!fault && (" "fault <= 1'b0; if ((" 
b tb_traffic "monitor: measures the flashing yellow of the night" $M "(was_go_m && main_q == 3'b010" "(main_q == 3'b010"
b tb_traffic "monitor: tick not delayed like the lamps"          $X ".tick(tick_q)" ".tick(tick)"
b tb_traffic "monitor: fault does not switch off 'walk'"         $X "assign walk_o = w && !fault_o;" "assign walk_o = w;"
b tb_vending "vending: change paid from an empty tube"           $V "(credit >= 5'd4 && tube20 != 0)" "(credit >= 5'd4)"
b tb_vending "vending: change not checked before the sale"       $V "else if (!change_ok)               msg <= M_CHANGE;" ""
b tb_vending "vending: check ignores how many 10s there are"     $V "({1'b0, r[4:1]} < n10 ? {1'b0, r[4:1]} : n10)" "({1'b0, r[4:1]})"
b tb_vending "vending: price compared with > in place of >="     $V "credit >= price;" "credit > price;"
b tb_vending "vending: paid when the motor starts, not at the drop" $V "timer <= 0;
                    state <= IDLE;" "timer <= 0; credit <= (enough && change_ok && stock[item] != 0) ? credit - price : credit;
                    state <= IDLE;"
b tb_vending "vending: jam keeps the money"                      $V "jam[item] <= 1'b1;             // full refund" "jam[item] <= 1'b1; credit <= credit - price;"
b tb_vending "vending: jammed motor is used again"               $V "stock[item] == 0 || jam[item]" "stock[item] == 0"
b tb_vending "vending: full tube overflows"                      $V "tube5  == TUBE_CAP[4:0]" "1'b0"
b tb_vending "vending: button wins over cancel"                  $V "if (cancel) state <= PAY;" "if (cancel && !sel_valid) state <= PAY;"
b tb_vending "vending: coin accepted during the payout"          $V "coin_valid && state == IDLE" "coin_valid && (state == IDLE || state == PAY)"
b tb_vending "vending: credit limit off by one coin"             $V "<= MAX_CREDIT[5:0];" "< MAX_CREDIT[5:0];"
b tb_vending "vending: service door open while a customer pays"  $V "assign svc_ready  = state == IDLE && credit == 0;" "assign svc_ready  = state == IDLE;"
b tb_vending "vending: exact-money lamp ignores 15 rupees"       $V "tube5 >= 5'd3" "tube5 >= 5'd2"
b tb_vending "vending: change leaves without the ready signal"   $V "wire       paid  = pay_valid && pay_ready;" "wire       paid  = pay_valid;"
b tb_elevator "elevator: stops for hall calls in the wrong direction" $E "wire h_dir  = up ? h_up : h_dn;" "wire h_dir  = h_up || h_dn;"
b tb_elevator "elevator: turns round with calls ahead"           $E "wire ahead  = up ? above : below;" "wire ahead  = below;"
b tb_elevator "elevator: both hall calls cleared at one stop"    $E "(serve_now && !dir_now) ? here" "(serve_now) ? here"
b tb_elevator "elevator: press lost while the door starts to close" $E "(at_open && !do_close);" "at_open;"
b tb_elevator "elevator: stuck button counts as a new press"     $E "btn_car & ~car_q;" "btn_car;"
b tb_elevator "elevator: tapping holds the door for ever"        $E "press && patient && !fire" "press && !fire"
b tb_elevator "elevator: light barrier ignored while closing"    $E "wire reopen   = obstruct ||" "wire reopen   = (obstruct && state == OPEN) ||"
b tb_elevator "elevator: close button works at once"             $E "(btn_close && timer >= T_CLOSE[5:0])" "btn_close"
b tb_elevator "elevator: overload ignored"                       $E "obstruct || overload ||" "obstruct ||"
b tb_elevator "elevator: door contact does not cut the motor"    $E "state == MOVE && up && door_closed;" "state == MOVE && up;"
b tb_elevator "elevator: leaves before the door is closed"       $E "else if (door_closed) begin
                        timer <= 0; hold" "else begin
                        timer <= 0; hold"
b tb_elevator "elevator: no time limit for the motor"            $E "bad_sns || timer >= T_TRAVEL[5:0]" "bad_sns"
b tb_elevator "elevator: implausible sensors accepted"           $E "!door_closed || bad_sns ||" "!door_closed ||"
b tb_elevator "elevator: fire recall opens the door on the way"  $E "wire start_open = !fire && (" "wire start_open = ("
b tb_elevator "elevator: 'down' accepted on the ground floor"    $E "btn_dn  & ~dn_q  & ~ONE;" "btn_dn  & ~dn_q;"
b tb_elevator "elevator: call behind forgotten at a turn"        $E "else if (behind) begin up <= !up; state <= MOVE; end
                        else                         state <= IDLE;" "else state <= HOME;"
b tb_elevator "elevator: goes the wrong way after homing"        $E "else if (behind) begin up <= !up; state <= MOVE; end
                end" "else if (behind) state <= MOVE;
                end"
wait; cat "$W"/*/res
echo "$(cat "$W"/*/res | grep -c CAUGHT) of $n bugs caught"
