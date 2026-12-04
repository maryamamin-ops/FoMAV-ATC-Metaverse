(* =====================================================================
   FoMAV - ATC Metaverse: run ALL checks and write the results to a file.
   Works for ATC_v1_original.cpn and ATC_v2_revised.cpn.

   BEFORE evaluating:
     1. Set p1 and p2 to 1`("ATC","DATA",k)  (k = 0..4).
        Leave p3 UNCHANGED at 1`("PW","SDATA",4).
     2. State Space palette: Enter State Space, Calculate State Space,
        Calculate SCC Graph.
     3. Edit the file name on the line "val outfile = ..." below
        (for example v2_input1_results.txt). The folder must already exist.
   Then evaluate this whole text box (Evaluate ML). The results are written
   to the file. Nothing has to be copied by hand.
   ===================================================================== *)

use (ogpath^"/ASKCTL/ASKCTLloader.sml");

val outfile = "C:/FoMAV_results/v2_input1_results.txt";

val out = TextIO.openOut outfile;
fun say s = (TextIO.output (out, s ^ "\n"); TextIO.flushOut out);
fun ilist l = "[" ^ String.concatWith "," (map Int.toString l) ^ "]";
fun b x = Bool.toString x;

(* ---- which input was used? ---- *)
fun inputIs k =
     (Mark.ATC_Metaverse'p1 1 InitNode = 1`("ATC","DATA",k)) andalso
     (Mark.ATC_Metaverse'p2 1 InitNode = 1`("ATC","DATA",k));
say ("File                         : " ^ outfile);
say ("Input detected (k)           : " ^ ilist (List.filter inputIs [0,1,2,3,4]));
say ("p3 = (PW,SDATA,4) unchanged  : " ^ b (Mark.ATC_Metaverse'p3 1 InitNode = 1`("PW","SDATA",4)));

(* ---- state-space statistics ---- *)
say ("Nodes                        : " ^ Int.toString (NoOfNodes ()));
say ("Arcs                         : " ^ Int.toString (NoOfArcs ()));
say ("Dead markings                : " ^ ilist (ListDeadMarkings ()));
say ("Home markings                : " ^ ilist (ListHomeMarkings ()));

(* ---- P1 mutual exclusion ---- *)
fun BothActive n =
  (Mark.Virtual_Environment'initializing 1 n <> empty) andalso
  (Mark.Virtual_Environment'refreshing_view 1 n <> empty);
val P1 = INV(NOT(NF("initialisation and refresh active together", BothActive)));
say ("P1 mutual exclusion          : " ^ b (eval_node P1 InitNode));
say ("P1 violating states          : " ^ Int.toString (length (PredAllNodes BothActive)));

(* ---- P2 precedence ---- *)
fun Loaded n     = Mark.Metaverse_Engine'loading_parameters 1 n <> empty;
fun Predicting n = Mark.Cloud_Server'making_predictions 1 n <> empty;
val P2 = NOT(EXIST_UNTIL(NOT(NF("parameters loaded", Loaded)),
                         AND(NF("cloud predicts", Predicting),
                             NOT(NF("parameters loaded", Loaded)))));
say ("P2 precedence                : " ^ b (eval_node P2 InitNode));

(* ---- P3 proper termination ---- *)
fun Closed n = Mark.ATC_Metaverse'terminate_connection 1 n <> empty;
val P3 = INV(POS(NF("session closed", Closed)));
say ("P3 AG EF session closed      : " ^ b (eval_node P3 InitNode));

(* ---- clean termination ---- *)
fun Residual n =
    size (Mark.ATC_Metaverse'getting_parameters 1 n)
  + size (Mark.ATC_Metaverse'sending_commands 1 n)
  + size (Mark.ATC_Metaverse'initializing_connection 1 n)
  + size (Mark.ATC_Metaverse'immersifying_response 1 n)
  + size (Mark.Metaverse_Engine'processing_request 1 n);
say ("Undelivered packets (dead)   : " ^ ilist (map Residual (ListDeadMarkings ())));

TextIO.closeOut out;
