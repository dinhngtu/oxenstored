let () =
  (* Supply the standalone default before Xenstored parses the command line. *)
  if Array.length Sys.argv < 2 || Sys.argv.(1) <> "--no-domain-init" then
    let args = Array.sub Sys.argv 1 (Array.length Sys.argv - 1) in
    Unix.execv Sys.executable_name
      (Array.append [|Sys.argv.(0); "--no-domain-init"|] args)

let () =
  let main_loop, _store, _cons, _domains = Xenstored.main () in
  let exception Stop in
  let quit = ref false in
  let stop _ =
    (* A signal just before polling must also interrupt the current iteration. *)
    if not !quit then (
      quit := true ;
      raise Stop
    )
  in
  ( try
      Sys.set_signal Sys.sigterm (Sys.Signal_handle stop) ;
      Sys.set_signal Sys.sigint (Sys.Signal_handle stop) ;
      Printf.printf "READY %s\n%!" Define.xs_daemon_socket ;
      while not !quit do
        main_loop ()
      done
    with Stop -> ()
  ) ;
  Stdext.Unixext.unlink_safe Define.xs_daemon_socket ;
  Stdext.Unixext.unlink_safe (Paths.xen_run_dir ^ "/xenstored.pid")
