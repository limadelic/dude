module ClaudeBgStub
  SESSION = '1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d'

  def bg_stub
    <<~SH
      #!/bin/sh
      [ "$HOME" = '#{Dir.home}' ] && exit 1
      line="$*"
      cwd=$(pwd -P)
      label=$(printf %s "$cwd" | tr '/.' '--')
      name=
      while [ $# -gt 0 ]; do
        [ "$1" = --name ] && name=$2
        shift
      done
      jobs="$HOME/.claude/jobs/1a2b3c4d"
      dir="$HOME/.claude/projects/$label"
      mkdir -p "$jobs" "$dir"
      printf '{"name":"%s","sessionId":"%s",' "$name" '#{SESSION}' > "$jobs/state.json"
      printf '"cwd":"%s","state":"working"}\\n' "$cwd" >> "$jobs/state.json"
      : > "$dir/#{SESSION}.jsonl"
      printf '%s\\n' "$line" >> "$HOME/.claude/launches"
      echo "backgrounded · 1a2b3c4d · $name"
    SH
  end
end
