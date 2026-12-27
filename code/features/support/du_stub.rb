module DuStub
  def tag_du
    @measured = File.join(@bin, 'measured')
    File.mkfifo(@measured)
    write_bin('du', du_stub, 0o755)
    write_bin('nice', nice_stub, 0o755)
    write_bin('df', df_stub, 0o755)
  end

  def du_stub
    <<~SH
      #!/bin/sh
      case "$2" in
        '#{@home}/.claude') echo "105824256 $2" ;;
        /private/tmp) echo "284164096 $2" ;;
        *) echo "0 $2" ;;
      esac
    SH
  end

  def nice_stub
    <<~SH
      #!/bin/sh
      shift 2
      "$@"
      echo > '#{@measured}'
    SH
  end

  def wait_disk
    return unless @measured

    Timeout.timeout(20) { File.read(@measured) }
    @measured = nil
  end
end
