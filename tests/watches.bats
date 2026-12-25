# -*- mode: bash-ts -*-

function setup {
  load "$DIRENVRC"
  export XDG_DATA_HOME="$BATS_TEST_TMPDIR"
  export DIRENV_WATCHES=encoded
  export direnv=mock_direnv
}

# _nix_direnv_watches calls this through $direnv.
# shellcheck disable=SC2329
function mock_direnv {
  case "$*" in
  "watch-print --null")
    if [[ $mode == fail ]]; then
      printf '/partial\0'
      return 1
    fi
    if [[ $mode == success ]]; then
      printf '%s\0' "$XDG_DATA_HOME/direnv/allow/hash" $'/path with %s\n' '/second'
    fi
    ;;
  "show_dump encoded")
    printf '  "path": "%s"\n' "$XDG_DATA_HOME/direnv/allow/hash" '/fallback' '/100%' '/literal-%s\n'
    ;;
  *) return 1 ;;
  esac
}

function watch_print_preserves_literal_paths_and_skips_allow_files { # @test
  local -a watches=()
  local mode=success
  _nix_direnv_watches watches
  [[ ${#watches[@]} == 2 ]]
  [[ ${watches[0]} == $'/path with %s\n' ]]
  [[ ${watches[1]} == /second ]]
}

function empty_watch_print_does_not_fall_back { # @test
  local -a watches=()
  local mode=empty
  _nix_direnv_watches watches
  [[ ${#watches[@]} == 0 ]]
}

function failed_watch_print_falls_back_without_partial_paths { # @test
  local -a watches=()
  local mode=fail
  _nix_direnv_watches watches
  [[ ${#watches[@]} == 3 ]]
  [[ ${watches[0]} == /fallback ]]
  [[ ${watches[1]} == '/100%' ]]
  [[ ${watches[2]} == $'/literal-%s\n' ]]
}
