module Dude
  class Minion
    module Bash
      class Watcher
        MARK = '__hw=$!'
        SENTENCE = 'time is up for this command, take a smaller one'
        PERL = 'my($n,$s)=@ARGV;setpgrp(0,0);my$t=Time::HiRes::time()+$n;' \
               'while(Time::HiRes::time()<$t){select(undef,undef,undef,0.1);' \
               'exit if getppid()!=$s}exit unless getpgrp($s)==$s;' \
               "print STDERR \"#{SENTENCE}\\n\";" \
               'close STDERR;close STDOUT;kill "TERM",-$s;' \
               'select(undef,undef,undef,0.5);kill "KILL",-$s'
        END_LINE = "__hs=$?; kill $__hw 2>/dev/null || true; " \
                   "wait $__hw 2>/dev/null || true; (exit $__hs)\n"

        def self.wrap(text, secs)
          head = "perl -MTime::HiRes -e '#{PERL}' #{secs} $$ & #{MARK}"
          "#{head}\n#{text.chomp}\n\n#{END_LINE}"
        end
      end
    end
  end
end
