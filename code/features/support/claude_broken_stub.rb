module ClaudeBrokenStub
  def broken_claude_stub
    started = File.join(@bin, 'job_started')
    log = File.join(@bin, 'claude.log')
    <<~SH
      #!/bin/sh
      case "$*" in
        "agents --all --json")
          if [ -f '#{started}' ]; then echo 'claude agents text'; else echo '[]'; fi ;;
        *--bg*) echo "$*" >> '#{log}'; : > '#{started}'; echo 'the job did not start'; exit 1 ;;
        *) echo '[]' ;;
      esac
    SH
  end
end
