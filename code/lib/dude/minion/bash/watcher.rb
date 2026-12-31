module Dude
  class Minion
    module Bash
      class Watcher
        MARK = '(perl -MTime::HiRes'
        SENTENCE = 'time is up for this command, take a smaller one'
        PERL = 'my($n,$s)=@ARGV;setpgrp(0,0);my$t=Time::HiRes::time()+$n;' \
               'while(Time::HiRes::time()<$t){select(undef,undef,undef,0.05);' \
               'exit unless kill(0,$s)}exit unless getpgrp($s)==$s;' \
               "print STDERR \"#{SENTENCE}\\n\";" \
               'close STDERR;close STDOUT;kill "TERM",-$s;' \
               'select(undef,undef,undef,0.5);kill "KILL",-$s'

        def self.wrap(text, secs)
          "(perl -MTime::HiRes -e '#{PERL}' #{secs} $$ &)\n#{text}"
        end
      end
    end
  end
end
