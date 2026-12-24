module SecurityStub
  def security_stub
    log = File.join(@bin, 'claude.log')
    <<~SH
      #!/bin/sh
      case "$1" in
        unlock-keychain)
          echo "security $1 ${2#\"$HOME\"/}" >> '#{log}'
          ;;
        *) exit 1 ;;
      esac
    SH
  end
end
