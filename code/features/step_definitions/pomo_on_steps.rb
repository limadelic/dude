require_relative '../support/pomo_on_helpers'

World(PomoOnHelpers)

After do
  ENV.delete('POMO_STATUS_FILE')
  next unless @pomo_dir

  stop_pomo_processes
  remove_pomo_dir
end
