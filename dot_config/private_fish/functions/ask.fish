function ask --wraps='devin -p' --description 'ask devin a question'
  argparse 'h/help' 'm/model=' 'permission-mode=' 'c/continue' 'f/full' 'i/interactive' -- $argv; or return

  if set -q _flag_help
    echo "Usage: ask [OPTIONS] QUESTION...
    Ask Devin a question in read-only Ask mode (no writes or shell commands).

    Options:
      -m, --model MODEL            model to use (default: swe-2-medium)
          --permission-mode MODE   auto | accept-edits | smart | dangerous
      -c, --continue               continue the most recent conversation
      -f, --full                   full agent mode (drops the /ask read-only prefix)
      -i, --interactive            continue the conversation in the interactive UI
      -h, --help                   show this help

    Examples:
      ask \"what is a monad?\"
      ask -m opus \"explain quaternions\"
      ask -c \"and give an example\"
      ask -i                       open the last conversation in the UI
      ask -f --permission-mode dangerous \"fix the failing test\""
    return 0
  end

  set -l flags
  set -q _flag_model; and set -a flags --model $_flag_model
  set -q _flag_permission_mode; and set -a flags --permission-mode $_flag_permission_mode
  set -q _flag_continue; and set -a flags -c

  if set -q _flag_interactive
    set -a flags -c
    if test (count $argv) -gt 0
      devin $flags -- "$argv"
    else
      devin $flags
    end
    return
  end

  set -a flags -p
  set -l context "Answer simply and briefly. Use plain text only — no markdown formatting. Make the answer intuitive to scan: separate sections with blank lines and use indentation to show structure and hierarchy."
  set -l prefix /ask
  set -q _flag_full; and set prefix ""
  devin $flags -- "$prefix $context\n\nQuestion: $argv"
end
