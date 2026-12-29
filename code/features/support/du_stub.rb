module DuStub
  def tag_du
    write_bin('du', du_stub, 0o755)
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
end
