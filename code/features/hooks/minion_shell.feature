Feature: A minion and its shell in the background

  @roster:stops @hook:bash_background_of_minion @jobs:new_minion
  Scenario: A minion asks for a Bash in the background and is refused
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"no shell in the background for a minion: run it in the foreground, or report"}}
      """

  @roster:stops @hook:foreground_of_minion @jobs:new_minion
  Scenario: A minion asks for a Bash in the foreground
    * > dude minion

  @roster:stops @hook:bypass_foreground_of_minion
  Scenario: A minion in bypass mode gets its Bash wrapped with the time left
    * > dude minion
      """
      {"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":{"command":"perl -MTime::HiRes -e 'my($n,$s)=@ARGV;setpgrp(0,0);my$t=Time::HiRes::time()+$n;while(Time::HiRes::time()<$t){select(undef,undef,undef,0.1);exit if getppid()!=$s}exit unless getpgrp($s)==$s;print STDERR \"time is up for this command, take a smaller one\\n\";close STDERR;close STDOUT;kill \"TERM\",-$s;select(undef,undef,undef,0.5);kill \"KILL\",-$s' 119 $$ & __hw=$!\nls\n\n__hs=$?; kill $__hw 2>/dev/null || true; wait $__hw 2>/dev/null || true; (exit $__hs)\n","run_in_background":false}}}
      """
