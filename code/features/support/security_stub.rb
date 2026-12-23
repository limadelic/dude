module SecurityStub
  def security_stub
    log = File.join(@bin, 'claude.log')
    <<~SH
      #!/bin/sh
      case "$1" in
        unlock-keychain)
          echo "security $1 ${2#\"$HOME\"/}" >> '#{log}'
          ;;
        *) exec /usr/bin/security "$@" ;;
      esac
    SH
  end
end
