(* =====================================================================
   FoMAV - ATC Operations subnet: run all checks and write the results
   to a file. Calculate the state space and the SCC graph first, then edit
   the file name below and evaluate this whole text box.
   ===================================================================== *)

use (ogpath^"/ASKCTL/ASKCTLloader.sml");

val outfile = "C:/FoMAV_results/ops_results.txt";

val out = TextIO.openOut outfile;
fun say s = (TextIO.output (out, s ^ "\n"); TextIO.flushOut out);
fun ilist l = "[" ^ String.concatWith "," (map Int.toString l) ^ "]";
fun b x = Bool.toString x;

say ("File                         : " ^ outfile);
say ("Nodes                        : " ^ Int.toString (NoOfNodes ()));
say ("Arcs                         : " ^ Int.toString (NoOfArcs ()));
say ("Dead markings                : " ^ ilist (ListDeadMarkings ()));

fun RunwayIncursion n = size (Mark.ATC_Operations'On_Runway 1 n) > 1;
val P4 = INV(NOT(NF("two aircraft on the runway", RunwayIncursion)));
say ("P4 runway separation         : " ^ b (eval_node P4 InitNode));
say ("P4 violating states          : " ^ Int.toString (length (PredAllNodes RunwayIncursion)));

fun UnresolvedOnRunway n =
  List.exists (fn (_,st,_) => st = "CONF")
              (Mark.ATC_Operations'On_Runway 1 n ++ Mark.ATC_Operations'Landed 1 n);
val P5 = INV(NOT(NF("conflicting aircraft cleared without advisory", UnresolvedOnRunway)));
say ("P5 advisory before clearance : " ^ b (eval_node P5 InitNode));

fun AllLanded n = size (Mark.ATC_Operations'Landed 1 n) = 2;
val P6 = INV(POS(NF("all aircraft landed", AllLanded)));
say ("P6 AG EF all landed          : " ^ b (eval_node P6 InitNode));

TextIO.closeOut out;
