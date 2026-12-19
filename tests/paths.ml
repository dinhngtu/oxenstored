let run_dir =
  match Sys.getenv_opt "OXENSTORED_RUN_DIR" with
  | Some dir when dir <> "" ->
      dir
  | _ ->
      "/tmp"

let xen_log_dir = run_dir

let xen_config_dir = run_dir

let xen_run_dir = run_dir

let xen_run_stored = run_dir

let libexec = run_dir
