module ClaudeRestartStub
  def restart_cases
    log = bin_path('claude.log')
    <<~SH
      "agents --dangerously-skip-permissions"*)
        echo "$*" >> '#{log}'
        ;;
      "--dangerously-skip-permissions -c u have been restarted"*)
        echo "$*" >> '#{log}'
        if [ -n "$YOLO_MARK" ]; then echo "mark $YOLO_MARK" >> '#{log}'; fi
        ;;
    SH
  end

  def bin_path(name)
    File.join(@bin, name)
  end
end
