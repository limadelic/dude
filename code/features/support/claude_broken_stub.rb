module ClaudeBrokenStub
  def broken_claude_stub
    started = File.join(@bin, 'job_started')
    log = File.join(@bin, 'claude.log')
    <<~SH
      #!/bin/sh
      case "$*" in
        "agents --all --json")
          echo '[]' ;;
        *--bg*)
          echo "$*" >> '#{log}'
          if [ -f '#{started}' ]; then '#{File.join(@bin, 'trust.rb')}' "$@" && '#{File.join(@bin, 'bg.sh')}' "$@"; exit $?; fi
          : > '#{started}'; echo 'the job did not start'; exit 1 ;;
        *) echo '[]' ;;
      esac
    SH
  end
end
