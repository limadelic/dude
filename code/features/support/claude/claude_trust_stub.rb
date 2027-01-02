module ClaudeTrustStub
  def trust_stub
    <<~RUBY
      #!#{RbConfig.ruby}
      home = File.realpath(ENV.fetch('HOME'))
      list = File.join(home, '.claude', 'trusted')
      folder = File.realpath(Dir.pwd)
      trusted = File.exist?(list) ? File.read(list).split("\\n") : nil
      all = trusted == ['*']
      ok = folder != home && (all || trusted.nil? || trusted.include?(folder))
      add = ARGV.each_cons(2).to_h['--add-dir']
      if add && !(all || trusted.nil? || trusted.include?(add))
        puts "Added folder not trusted: \#{add}. Leave out its --add-dir or, if you trust it, run claude there once."
        exit 1
      end
      exit 0 if ok
      if $stdin.tty? && $stdout.tty?
        print 'Trust this folder? (y/n) '
        exit($stdin.gets.to_s.strip == 'y' ? 0 : 1)
      end
      if folder == home
        puts 'Workspace not trusted. The home directory is trusted one session at a time — start this from an interactive terminal there, or from a project directory.'
      else
        puts "Workspace not trusted. Run `claude` in \#{folder} once and accept the trust prompt, then retry."
      end
      exit 1
    RUBY
  end
end
