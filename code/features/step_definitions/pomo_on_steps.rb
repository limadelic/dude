require_relative '../support/pomo_on_helpers'

World(PomoOnHelpers)

Given('a pomo status file') do
  ENV['POMO_STATUS_FILE'] = pomo_status
end

Given('the next dude command must return within {int} seconds') do |secs|
  @time_limit = secs
end

Given('a pomo timer was started') do
  run_pomo('dude pomo on')
  raise @err unless @status.success?

  @before_pid = lock_pid
end

Given('a stand-in timer.sh is locked') do
  start_stand_in
  write_lock(@stand_in_pid)
end

Given('the lock holds the pid of a process that has ended') do
  @ended_pid = ended_pid
  write_lock(@ended_pid)
end

Then('the pomo bar shows {string} in red') do |bar|
  run_pomo('dude pomo')
  raise "no bar in:\n#{@out}" unless @out.gsub(/\e\[[\d;]*m/, '').include?(bar)
  raise "no red in:\n#{@out}" unless @out.include?("\e[31m")
end

Then('the lock holds the pid from before') do
  raise "lock #{lock_pid} is not #{@before_pid}" unless lock_pid == @before_pid
end

Then('the lock holds a new pid') do
  raise "lock still holds the ended pid #{@ended_pid}" if lock_pid == @ended_pid
end

After do
  ENV.delete('POMO_STATUS_FILE')
  next unless @pomo_dir

  stop_pomo_processes
  remove_pomo_dir
end
