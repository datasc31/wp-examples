#!/usr/bin/env bash

set -euo pipefail

FUNCTIONAL_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WP_EXAMPLE_ROOT="$(cd "$FUNCTIONAL_LIB_DIR/.." && pwd)"

source "$WP_EXAMPLE_ROOT/script/common.sh"

functional_init() {
  parse_profile "release"

  # In packaged testcase environments, binaries may already be in PATH
  # and SCRIPT_DIR from common.sh may not have been initialized yet.
  if command -v wparse >/dev/null 2>&1 && command -v wproj >/dev/null 2>&1; then
    echo "Using executables from current PATH"
  else
    init_script_dir
    build_and_setup_path
  fi

  verify_commands wparse wproj
}

functional_require_wpgen() {
  verify_commands wpgen
}

functional_prepare_project() {
  local case_dir="$1"
  local template_name="$2"

  WORK_ROOT="$case_dir/.work"
  PROJECT_DIR="$WORK_ROOT/project"
  WPL_MODELS_DIR="$WP_EXAMPLE_ROOT/benchmark/models/wpl"

  rm -rf "$WORK_ROOT"
  mkdir -p "$WORK_ROOT"
  cp -R "$WP_EXAMPLE_ROOT/benchmark/$template_name" "$PROJECT_DIR"
  rm -rf "$PROJECT_DIR/cases"

  ln -sfn "$WP_EXAMPLE_ROOT/benchmark/models" "$WORK_ROOT/models"
  ln -sfn "$WP_EXAMPLE_ROOT/connectors" "$WORK_ROOT/connectors"
  export WORK_ROOT PROJECT_DIR WPL_MODELS_DIR
}

functional_reset_project() {
  rm -rf "$PROJECT_DIR/.run" "$PROJECT_DIR/tmp" "$PROJECT_DIR/data"
  mkdir -p     "$PROJECT_DIR/data/in_dat"     "$PROJECT_DIR/data/out_dat"     "$PROJECT_DIR/data/logs"     "$PROJECT_DIR/data/rescue"
}

functional_copy_sample() {
  local wpl_dir="$1"
  local output_name="$2"
  cp "$WPL_MODELS_DIR/$wpl_dir/sample.dat" "$PROJECT_DIR/data/in_dat/$output_name"
}

functional_repeat_sample() {
  local wpl_dir="$1"
  local output_name="$2"
  local repeat_cnt="$3"
  : > "$PROJECT_DIR/data/in_dat/$output_name"
  for _ in $(seq 1 "$repeat_cnt"); do
    cat "$WPL_MODELS_DIR/$wpl_dir/sample.dat" >> "$PROJECT_DIR/data/in_dat/$output_name"
  done
}

functional_write_file_source_single() {
  local file_name="$1"
  cat > "$PROJECT_DIR/models/sources/wpsrc.toml" <<EOS
[[sources]]
key = "file_1"
connect = "file_src"
enable = true
tags = ["type:file", "purpose:functional"]
params = { file = "$file_name" }
EOS
}

functional_write_file_source_multi() {
  : > "$PROJECT_DIR/models/sources/wpsrc.toml"
  local idx=1
  for file_name in "$@"; do
    cat >> "$PROJECT_DIR/models/sources/wpsrc.toml" <<EOS
[[sources]]
key = "file_$idx"
connect = "file_src"
enable = true
tags = ["type:file", "purpose:functional", "slot:$idx"]
params = { file = "$file_name" }

EOS
    idx=$((idx + 1))
  done
}

functional_write_tcp_source() {
  local port="$1"
  cat > "$PROJECT_DIR/models/sources/wpsrc.toml" <<EOS
[[sources]]
enable = true
key = "tcp_1"
connect = "tcp_src"
tags = ["type:tcp", "purpose:functional"]
params = { prefer_newline = true, port = $port }
EOS
}

functional_write_business_json() {
  local file_name="$1"
  cat > "$PROJECT_DIR/models/sinks/business.d/all.toml" <<EOS
version = "2.0"

[sink_group]
name = "all"
rule = ["/*"]
parallel = 2

[[sink_group.sinks]]
name = "main"
connect = "file_json_sink"
params = { file = "$file_name" }
EOS
}

functional_write_business_proto() {
  local file_name="$1"
  cat > "$PROJECT_DIR/models/sinks/business.d/all.toml" <<EOS
version = "2.0"

[sink_group]
name = "all"
rule = ["/*"]
parallel = 2

[[sink_group.sinks]]
name = "main"
connect = "file_proto_sink"
params = { file = "$file_name" }
EOS
}

functional_write_business_fanout() {
  cat > "$PROJECT_DIR/models/sinks/business.d/all.toml" <<'EOS'
version = "2.0"

[sink_group]
name = "all"
rule = ["/*"]
parallel = 4

[[sink_group.sinks]]
name = "out_a"
connect = "file_json_sink"
params = { file = "out_A.json" }

[[sink_group.sinks]]
name = "out_b"
connect = "file_json_sink"
params = { file = "out_B.json" }

[[sink_group.sinks]]
name = "out_c"
connect = "file_json_sink"
params = { file = "out_C.json" }

[[sink_group.sinks]]
name = "out_d"
connect = "file_json_sink"
params = { file = "out_D.json" }
EOS
}

functional_write_business_bad_output() {
  local base_path="$1"
  local file_name="$2"
  cat > "$PROJECT_DIR/models/sinks/business.d/all.toml" <<EOS
version = "2.0"

[sink_group]
name = "all"
rule = ["/*"]
parallel = 2

[[sink_group.sinks]]
name = "main"
connect = "file_json_sink"
params = { base = "$base_path", file = "$file_name" }
EOS
}

functional_write_wpgen_tcp() {
  local port="$1"
  local count="${2:-100}"
  cat > "$PROJECT_DIR/conf/wpgen.toml" <<EOS
version = "1.0"

[generator]
mode = "sample"
count = $count
speed = 0
parallel = 1

[output]
name = "gen_out"
connect = "tcp_sink"
params = { port = $port }

[logging]
level = "warn,ctrl=info"
output = "file"
file_path = "./data/logs/"
EOS
}

functional_batch() {
  local wpl_dir="$1"
  local log_file="${2:-batch.log}"
  (
    cd "$PROJECT_DIR"
    wproj check >/dev/null
    wparse batch --wpl "$WPL_MODELS_DIR/$wpl_dir" --stat 1 -w "${WORKER_CNT:-2}" -p
  ) >"$PROJECT_DIR/$log_file" 2>&1
}

functional_wait_for_pid_file() {
  local pid_file="$PROJECT_DIR/.run/wparse.pid"
  local max_attempts=50
  for _ in $(seq 1 "$max_attempts"); do
    [ -f "$pid_file" ] && return 0
    sleep 0.1
  done
  return 1
}

functional_start_daemon() {
  local wpl_dir="$1"
  local log_file="${2:-daemon.log}"
  (
    cd "$PROJECT_DIR"
    wproj check >/dev/null
    wparse deamon --wpl "$WPL_MODELS_DIR/$wpl_dir" --stat 1 -w "${WORKER_CNT:-2}" -p
  ) >"$PROJECT_DIR/$log_file" 2>&1 &
  FUNCTIONAL_WPARSE_PID=$!
  export FUNCTIONAL_WPARSE_PID
  functional_wait_for_pid_file || true
  sleep 1
}

functional_stop_daemon() {
  local pid_file="$PROJECT_DIR/.run/wparse.pid"
  if [ -f "$pid_file" ]; then
    kill -TERM "$(cat "$pid_file")" 2>/dev/null || true
  elif [ -n "${FUNCTIONAL_WPARSE_PID:-}" ]; then
    kill -TERM "$FUNCTIONAL_WPARSE_PID" 2>/dev/null || true
  fi
  if [ -n "${FUNCTIONAL_WPARSE_PID:-}" ]; then
    wait "$FUNCTIONAL_WPARSE_PID" 2>/dev/null || true
  fi
  unset FUNCTIONAL_WPARSE_PID || true
}

functional_wpgen_tcp() {
  local wpl_dir="$1"
  (
    cd "$PROJECT_DIR"
    wpgen sample -c wpgen.toml -n "${WPGEN_COUNT:-100}" -s 0 --stat 2 --wpl "$WPL_MODELS_DIR/$wpl_dir"
  ) >"$PROJECT_DIR/wpgen.log" 2>&1
}

functional_assert_nonempty() {
  local path="$1"
  [ -s "$path" ] || {
    echo "empty or missing file: $path" >&2
    exit 1
  }
}

functional_assert_glob_nonempty() {
  local pattern="$1"
  local found=0
  local file
  shopt -s nullglob
  for file in $pattern; do
    if [ -s "$file" ]; then
      found=1
      break
    fi
  done
  shopt -u nullglob
  [ "$found" -eq 1 ] || {
    echo "empty or missing glob: $pattern" >&2
    exit 1
  }
}

functional_sum_glob_lines() {
  local pattern="$1"
  local total=0
  local file
  shopt -s nullglob
  for file in $pattern; do
    if [ -f "$file" ]; then
      total=$((total + $(wc -l < "$file")))
    fi
  done
  shopt -u nullglob
  echo "$total"
}

functional_count_glob_records() {
  local pattern="$1"
  local file
  local found=0
  shopt -s nullglob
  for file in $pattern; do
    found=1
    break
  done
  shopt -u nullglob
  if [ "$found" -eq 0 ]; then
    echo 0
    return 0
  fi
  cat $pattern | awk 'END { print NR }'
}

functional_print_title() {
  local case_id="$1"
  local title="$2"
  printf '
========== %s ==========' "$case_id"
  printf '
%s
' "$title"
}

functional_print_section() {
  local title="$1"
  printf '
-- %s --
' "$title"
}

functional_print_kv() {
  local key="$1"
  local value="$2"
  printf '%-18s %s
' "$key" "$value"
}

functional_print_glob_summary() {
  local label="$1"
  local pattern="$2"
  local preview_lines="${3:-2}"
  local files=()
  local file_count=0
  local total_records=0
  local file

  shopt -s nullglob
  files=( $pattern )
  shopt -u nullglob

  file_count=${#files[@]}
  if [ "$file_count" -gt 0 ]; then
    total_records=$(cat $pattern 2>/dev/null | awk 'END { print NR }')
  fi

  functional_print_kv "$label" "$pattern"
  functional_print_kv "matched_files" "$file_count"
  functional_print_kv "records" "$total_records"

  if [ "$file_count" -eq 0 ]; then
    return 0
  fi

  for file in "${files[@]}"; do
    printf '[file] %s
' "$file"
    sed -n "1,${preview_lines}p" "$file" || true
  done
}

functional_print_log_tail() {
  local label="$1"
  local file="$2"
  local lines="${3:-12}"
  functional_print_section "$label"
  if [ -f "$file" ]; then
    tail -n "$lines" "$file" || true
  else
    echo "missing log: $file"
  fi
}

functional_print_pass() {
  local case_id="$1"
  local summary="$2"
  printf '
[%s] PASS %s
' "$case_id" "$summary"
}
