module RugStub
  def tag_rug(names)
    curl = names.include?('@rug:down') ? "#!/bin/sh\nexit 6\n" : curl_stub
    write_bin('curl', curl, 0o755)
    write_bin('gh', "#!/bin/sh\nexit 1\n", 0o755)
  end

  def curl_stub
    <<~SH
      #!/bin/sh
      case "$*" in
        *limadelic/dude/HEAD/CLAUDE.md) printf '# Rules\\n\\n- one rule\\n- two rule\\n\\n## Sub\\n\\n- sub rule\\n' ;;
        *walter/rug/HEAD/CLAUDE.md) printf '# Rules\\n\\n- walter rule\\n' ;;
        *) exit 22 ;;
      esac
    SH
  end
end
