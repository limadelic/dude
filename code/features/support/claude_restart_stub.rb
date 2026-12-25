module ClaudeRestartStub
  def restart_cases
    log = bin_path('claude.log')
    <<~SH
      "agents --dangerously-skip-permissions"*)
        echo "$*" >> '#{log}'
        if [ -f '#{bin_path('claude_fails')}' ]; then exit 1; fi
        if [ -f '#{bin_path('leave_restart')}' ]; then mv '#{bin_path('leave_restart')}' '#{bin_path('left_restart')}'; : > "$DUDE_RESTART"; fi
        if [ -f '#{bin_path('add_mark')}' ]; then echo 'export YOLO_MARK=from-first-run' >> "$HOME/.zshrc"; fi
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
