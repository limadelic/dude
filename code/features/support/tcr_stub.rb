module TcrStub
  def tag_tcr
    write_bin('rspec', rspec_stub, 0o755)
    write_bin('rubocop', "#!/bin/sh\nexit 0\n", 0o755)
    write_bin('git', git_stub, 0o755)
  end

  def rspec_stub
    <<~SH
      #!/bin/sh
      echo "1 example, 1 failure"
      exit 1
    SH
  end

  def git_stub
    <<~SH
      #!/bin/sh
      echo "git $*"
    SH
  end
end
