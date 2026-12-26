module GuideOpenerStub
  OPENERS = %w[open xdg-open]

  def write_opener
    OPENERS.each { |name| write_bin(name, opener_stub, 0o755) }
  end

  def opener_stub
    <<~SH
      #!/bin/sh
      echo "$1" > "$HOME/.claude/opened"
      kill -INT $PPID
    SH
  end
end
