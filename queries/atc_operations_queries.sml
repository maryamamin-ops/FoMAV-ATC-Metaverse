(* =====================================================================
   FoMAV - ATC Operations subnet (Physical World layer refinement)
   Use with: ATC_Operations.cpn
   Initial marking: two aircraft on page "ATC Operations", place Approaching:
       1`("AC1","APP",2)++1`("AC2","APP",2)     and Runway Free: 1`()
   Expected: 60 nodes, 96 arcs (2 aircraft).
   ===================================================================== *)

use (ogpath^"/ASKCTL/ASKCTLloader.sml");

(* ---------- P4  Runway separation (safety, invariant) ----------
   "At most one aircraft occupies the runway at any time."
   CTL: AG (|On_Runway| <= 1)                                            *)
fun RunwayIncursion n = size (Mark.ATC_Operations'On_Runway 1 n) > 1;

val P4 = INV(NOT(NF("two aircraft on the runway", RunwayIncursion)));
eval_node P4 InitNode;                      (* true                         *)
length (PredAllNodes RunwayIncursion);      (* 0                            *)

(* ---------- P5  Conflict resolution before clearance (safety) ----------
   "An aircraft whose conflict was detected is never cleared to land
    before an advisory has been issued for it."
   Tokens carry their status: "CONF" (conflict detected), "ADV"
   (advisory issued) or "RDY" (no conflict).                            *)
fun UnresolvedOnRunway n =
  List.exists (fn (_,st,_) => st = "CONF")
              (Mark.ATC_Operations'On_Runway 1 n ++ Mark.ATC_Operations'Landed 1 n);

val P5 = INV(NOT(NF("conflicting aircraft cleared without advisory", UnresolvedOnRunway)));
eval_node P5 InitNode;                      (* true                         *)

(* ---------- P6  Eventual landing (liveness) ----------
   "From every reachable state, all aircraft can still land."
   CTL: AG EF (|Landed| = 2)                                             *)
fun AllLanded n = size (Mark.ATC_Operations'Landed 1 n) = 2;

val P6 = INV(POS(NF("all aircraft landed", AllLanded)));
eval_node P6 InitNode;                      (* true                         *)

(* ---------- Sensitivity check (mutation) ----------
   Delete place "Runway Free" (and its two arcs), recalculate the state
   space and re-evaluate P4: it must become FALSE (64 nodes, 112 arcs,
   4 violating states). This shows the property is not vacuously true.  *)
