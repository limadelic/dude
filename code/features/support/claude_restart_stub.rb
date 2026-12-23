module ClaudeRestartStub
  def restart_cases
    log = bin_path('claude.log')
    <<~SH
      "agents --dangerously-skip-permissions"*)
        echo "$*" >> '#{log}'
        [ -f '#{bin_path('leave_restart')}' ] && mv '#{bin_path('leave_restart')}' '#{bin_path('left_restart')}' && : > restart
        [ -f '#{bin_path('add_mark')}' ] && echo 'export YOLO_MARK=from-first-run' >> "$HOME/.zshrc"
        ;;
      "--dangerously-skip-permissions -c u have been restarted"*)
        echo "$*" >> '#{log}'
        [ -n "$YOLO_MARK" ] && echo "mark $YOLO_MARK" >> '#{log}'
        ;;
    SH
  end

  def bin_path(name)
    File.join(@bin, name)
  end
end
