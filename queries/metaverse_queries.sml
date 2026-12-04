(* =====================================================================
   FoMAV - ATC Metaverse: state-space queries for CPN Tools 4.x
   Use with: ATC_v1_original.cpn  (model as published in the preprint)
             ATC_v2_revised.cpn   (revised model, this paper)
   How to run: Enter State Space tool -> Calculate State Space ->
               Calculate SCC Graph -> paste each block into an auxiliary
               text box and evaluate it (Evaluate ML).
   Input k (0..4) is selected by setting the initial marking of BOTH
   places p1 and p2 on page "ATC Metaverse" to 1`("ATC","DATA",k).
   Expected results for every input are listed in results/expected_results.md
   ===================================================================== *)

use (ogpath^"/ASKCTL/ASKCTLloader.sml");

(* ---------- Standard behavioural properties ---------- *)
ListDeadMarkings();      (* v1 and v2: exactly one dead marking per input  *)
ListHomeMarkings();      (* v1 and v2: the dead marking is a home marking   *)
ListDeadTIs();           (* transitions not involved in the selected input  *)
ListLiveTIs();           (* none: the model is terminating (acyclic)        *)

(* ---------- P1  Mutual exclusion (safety, invariant) ----------
   "Initialisation of the virtual environment and refreshing of the
    view are never active at the same time."
   CTL: AG not(initializing <> empty and refreshing_view <> empty)      *)
fun BothActive n =
  (Mark.Virtual_Environment'initializing 1 n <> empty) andalso
  (Mark.Virtual_Environment'refreshing_view 1 n <> empty);

val P1 = INV(NOT(NF("initialisation and refresh active together", BothActive)));
eval_node P1 InitNode;               (* v1 input 0: false ; v2: true      *)
length (PredAllNodes BothActive);    (* v1 input 0: 15 ; otherwise 0      *)
(* A counter-example node for v1:  print(NodeDescriptor (hd (PredAllNodes BothActive))); *)

(* ---------- P2  Precedence (safety) ----------
   "The Cloud Server makes predictions only after the Metaverse Engine
    has loaded the required parameters."
   CTL: not E[ not Loaded U (Predicting and not Loaded) ]                *)
fun Loaded n     = Mark.Metaverse_Engine'loading_parameters 1 n <> empty;
fun Predicting n = Mark.Cloud_Server'making_predictions 1 n <> empty;

val P2 = NOT(EXIST_UNTIL(NOT(NF("parameters loaded", Loaded)),
                         AND(NF("cloud predicts", Predicting),
                             NOT(NF("parameters loaded", Loaded)))));
eval_node P2 InitNode;               (* v1 and v2, all inputs: true       *)

(* ---------- P3  Proper termination (liveness) ----------
   "From every reachable state the session can still be closed."
   CTL: AG EF (terminate_connection <> empty)                            *)
fun Closed n = Mark.ATC_Metaverse'terminate_connection 1 n <> empty;

val P3 = INV(POS(NF("session closed", Closed)));
eval_node P3 InitNode;               (* v1: true for inputs 0-3, FALSE for input 4 ; v2: true *)

(* ---------- Clean termination (message leakage) ----------
   Number of undelivered packets left in the dead marking.               *)
fun Residual n =
    size (Mark.ATC_Metaverse'getting_parameters 1 n)
  + size (Mark.ATC_Metaverse'sending_commands 1 n)
  + size (Mark.ATC_Metaverse'initializing_connection 1 n)
  + size (Mark.ATC_Metaverse'immersifying_response 1 n)
  + size (Mark.Metaverse_Engine'processing_request 1 n);

map Residual (ListDeadMarkings());   (* v1: [19],[19],[25],[19],[21] for inputs 0-4 ; v2: [0] *)
