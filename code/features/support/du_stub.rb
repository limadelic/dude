module DuStub
  def tag_du
    write_bin('du', du_stub, 0o755)
    write_bin('df', df_stub, 0o755)
  end

  def du_stub
    <<~SH
      #!/bin/sh
      case "$4" in
        '#{@home}/.claude') echo "105824256	$4" ;;
        /private/tmp) echo "284164096	$4" ;;
        *) echo "0	$4" ;;
      esac
    SH
  end
end
