require_relative '../../lib/dude/status_line/format'
require_relative '../../lib/cuke/pomo'
require_relative '../support/pomo_helpers'

World(Cuke::Pomo)
World(PomoHelpers)

Given('the pomo is paused') do
  setup_pomo('paused', 1500, 0)
end

Then('the "Pomo" bar shows {string} in {word}') do |bar, color_name|
  output = dude('pomo').strip
  expected_color = Dude::StatusLine::Format::COLORS[color_name.to_sym]
  cleaned = Dude::StatusLine::Format.strip(output)
  verify_pomo_bar(bar, cleaned)
  verify_pomo_color(color_name, output, expected_color)
end

After do
  if defined?(@pomo_file) && @pomo_file
    File.unlink(@pomo_file.path) if File.exist?(@pomo_file.path)
  end
  ENV.delete('POMO_STATUS_FILE')
end
