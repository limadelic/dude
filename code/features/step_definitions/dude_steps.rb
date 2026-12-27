When(/^> (.+)$/) do |command, *rest|
  run_command(command)
  rows_check(rest.first) if rest.first || !cd?(command)
end
