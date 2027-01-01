When(/^> (.+)$/) do |command, *rest|
  run_command(command)
  rows_check(rest.first)
end
