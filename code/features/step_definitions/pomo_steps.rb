require_relative '../../lib/dude/status_line/format'
require_relative '../../lib/cuke/pomo'
World(Cuke::Pomo)

After do
  if defined?(@pomo_file) && @pomo_file
    File.unlink(@pomo_file.path) if File.exist?(@pomo_file.path)
  end
  ENV.delete('POMO_STATUS_FILE')
end
