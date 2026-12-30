module GemModes
  OFFLINE_ERR = "ERROR:  While executing gem ... " \
                "(Gem::RemoteFetcher::FetchError)\n" \
                "    Errno::ECONNREFUSED: Failed to open TCP connection to " \
                "127.0.0.1:9 for \"127.0.0.1\" port 9) " \
                "(https://rubygems.org/specs.4.8.gz) " \
                "(Gem::RemoteFetcher::FetchError)\n" \
                "\t/opt/homebrew/Cellar/ruby/4.0.5/lib/ruby/4.0.0/rubygems/" \
                "remote_fetcher.rb:269:in 'Gem::RemoteFetcher#fetch_path'\n"

  GEM_MODES = {
    'newer' => {
      out: "Updating installed gems\nUpdating duder\n" \
           "Gems updated: concurrent-ruby cronex duder " \
           "elint thor tzinfo unicode\n",
      err: '', status: 0, list: "duder (0.2.6)\n",
      after: "duder (0.2.7, 0.2.6)\n"
    },
    'newest' => {
      out: "Updating installed gems\nNothing to update\n" \
           "Gems already up-to-date: duder\n",
      err: '', status: 0, list: "duder (0.2.7, 0.2.6)\n",
      after: "duder (0.2.7, 0.2.6)\n"
    },
    'offline' => {
      out: '', status: 1, list: "duder (0.2.6)\n", err: OFFLINE_ERR,
      after: "duder (0.2.6)\n"
    }
  }.freeze

  def gem_as(mode)
    write_bin('gem', gem_stub(GEM_MODES.fetch(mode)), 0o755)
  end

  def gem_stub(mode)
    <<~RB
      #!/usr/bin/env ruby
      marker = File.join(__dir__, 'updated')
      if ARGV.first == 'update'
        File.write(marker, '')
        print #{mode[:out].inspect}
        $stderr.print #{mode[:err].inspect}
        exit #{mode[:status]}
      end
      print File.exist?(marker) ? #{mode[:after].inspect} : #{mode[:list].inspect}
    RB
  end
end
